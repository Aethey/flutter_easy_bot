import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/error/failures.dart';
import '../../../core/utils/api_secure_storage.dart';
import '../../../domain/entities/message.dart';
import '../../models/message_model.dart';
import 'chat_remote_datasource.dart';

class AdaptiveChatRemoteDatasource implements ChatRemoteDatasource {
  AdaptiveChatRemoteDatasource({
    required Dio dio,
    required AppConfig appConfig,
    required ApiSecureStorage secureStorage,
  })  : _dio = dio,
        _appConfig = appConfig,
        _secureStorage = secureStorage;

  final Dio _dio;
  final AppConfig _appConfig;
  final ApiSecureStorage _secureStorage;
  final Map<String, CancelToken> _cancelTokens = {};

  @override
  Stream<String> streamChatResponse({
    required List<Message> messages,
    required String cancelKey,
  }) {
    final controller = StreamController<String>();
    final cancelToken = CancelToken();
    _cancelTokens[cancelKey] = cancelToken;

    _fetchStream(
      messages: messages,
      cancelToken: cancelToken,
      controller: controller,
    ).whenComplete(() {
      _cancelTokens.remove(cancelKey);
    });

    return controller.stream;
  }

  Future<void> _fetchStream({
    required List<Message> messages,
    required CancelToken cancelToken,
    required StreamController<String> controller,
  }) async {
    try {
      final active = await _resolveActive();
      switch (active.provider) {
        case LlmProvider.gemini:
          await _streamGemini(
            messages: messages,
            active: active,
            cancelToken: cancelToken,
            controller: controller,
          );
          break;
        case LlmProvider.deepseek:
        case LlmProvider.openai:
          await _streamOpenAiCompatible(
            messages: messages,
            active: active,
            cancelToken: cancelToken,
            controller: controller,
          );
          break;
      }
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        controller.addError(const CancelledFailure());
      } else {
        controller.addError(
          ApiFailure(
            e.message ?? 'Network error',
            statusCode: e.response?.statusCode,
          ),
        );
      }
      if (!controller.isClosed) {
        await controller.close();
      }
    } catch (e) {
      controller.addError(NetworkFailure(e.toString()));
      if (!controller.isClosed) {
        await controller.close();
      }
    }
  }

  Future<void> _streamOpenAiCompatible({
    required List<Message> messages,
    required _ActiveApiConfig active,
    required CancelToken cancelToken,
    required StreamController<String> controller,
  }) async {
    final response = await _dio.post<ResponseBody>(
      '${active.baseUrl}${AppConstants.chatCompletionsEndpoint}',
      data: {
        'model': active.model,
        'messages': messages
            .map((m) => MessageModel.fromEntity(m).toApiFormat())
            .toList(),
        'stream': true,
        'max_tokens': 4096,
      },
      options: Options(
        responseType: ResponseType.stream,
        headers: {
          'Authorization': 'Bearer ${active.apiKey}',
          'Content-Type': 'application/json',
        },
      ),
      cancelToken: cancelToken,
    );

    final stream = response.data!.stream;
    var pending = '';

    await for (final chunk in stream) {
      if (cancelToken.isCancelled) break;

      pending += utf8.decode(chunk);
      final lines = pending.split('\n');
      pending = lines.removeLast();

      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || !trimmed.startsWith('data:')) continue;

        final data = trimmed.substring(5).trimLeft();
        if (data == '[DONE]') {
          if (!controller.isClosed) {
            await controller.close();
          }
          return;
        }

        try {
          final json = jsonDecode(data) as Map<String, dynamic>;
          final choices = json['choices'] as List<dynamic>?;
          if (choices == null || choices.isEmpty) continue;

          final delta = choices[0]['delta'] as Map<String, dynamic>?;
          final content = delta?['content'] as String?;
          if (content != null && content.isNotEmpty) {
            controller.add(content);
          }
        } catch (_) {
          // Ignore malformed lines.
        }
      }
    }

    if (!controller.isClosed) {
      await controller.close();
    }
  }

  Future<void> _streamGemini({
    required List<Message> messages,
    required _ActiveApiConfig active,
    required CancelToken cancelToken,
    required StreamController<String> controller,
  }) async {
    final response = await _dio.post<ResponseBody>(
      '${AppConstants.geminiBaseUrl}/v1beta/models/${active.model}:streamGenerateContent',
      queryParameters: {
        'alt': 'sse',
        'key': active.apiKey,
      },
      data: {
        'contents': _toGeminiContents(messages),
      },
      options: Options(
        responseType: ResponseType.stream,
        headers: {'Content-Type': 'application/json'},
      ),
      cancelToken: cancelToken,
    );

    final stream = response.data!.stream;
    var pending = '';
    var lastFullText = '';

    await for (final chunk in stream) {
      if (cancelToken.isCancelled) break;

      pending += utf8.decode(chunk);
      final lines = pending.split('\n');
      pending = lines.removeLast();

      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || !trimmed.startsWith('data:')) continue;

        final data = trimmed.substring(5).trimLeft();
        try {
          final json = jsonDecode(data) as Map<String, dynamic>;
          final text = _extractCandidateText(json);
          if (text.isEmpty) continue;

          if (text.startsWith(lastFullText)) {
            final delta = text.substring(lastFullText.length);
            if (delta.isNotEmpty) {
              controller.add(delta);
            }
            lastFullText = text;
          } else {
            controller.add(text);
            lastFullText += text;
          }
        } catch (_) {
          // Ignore malformed lines.
        }
      }
    }

    if (!controller.isClosed) {
      await controller.close();
    }
  }

  @override
  Future<String> generateTitle(List<Message> messages) async {
    try {
      final active = await _resolveActive();

      return switch (active.provider) {
        LlmProvider.gemini => _generateGeminiTitle(
            messages: messages,
            active: active,
          ),
        LlmProvider.deepseek || LlmProvider.openai =>
          _generateOpenAiCompatibleTitle(
            messages: messages,
            active: active,
          ),
      };
    } catch (_) {
      return 'New chat';
    }
  }

  Future<String> _generateOpenAiCompatibleTitle({
    required List<Message> messages,
    required _ActiveApiConfig active,
  }) async {
    final preview = messages
        .take(4)
        .map((m) => MessageModel.fromEntity(m).toApiFormat())
        .toList();

    preview.add({
      'role': 'user',
      'content':
          'Generate a concise title (max 6 words, no quotes, no punctuation at end) for this conversation.',
    });

    final response = await _dio.post<Map<String, dynamic>>(
      '${active.baseUrl}${AppConstants.chatCompletionsEndpoint}',
      data: {
        'model': active.model,
        'messages': preview,
        'max_tokens': 20,
        'stream': false,
      },
      options: Options(
        headers: {
          'Authorization': 'Bearer ${active.apiKey}',
          'Content-Type': 'application/json',
        },
      ),
    );

    final choices = response.data?['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) return 'New chat';

    final message = choices[0]['message'] as Map<String, dynamic>?;
    final content = message?['content'] as String?;
    return content?.trim() ?? 'New chat';
  }

  Future<String> _generateGeminiTitle({
    required List<Message> messages,
    required _ActiveApiConfig active,
  }) async {
    final preview = messages.take(4).toList();
    preview.add(
      Message(
        id: 'title-hint',
        role: MessageRole.user,
        content:
            'Generate a concise title (max 6 words, no quotes, no punctuation at end) for this conversation.',
        timestamp: DateTime.now(),
      ),
    );

    final response = await _dio.post<Map<String, dynamic>>(
      '${AppConstants.geminiBaseUrl}/v1beta/models/${active.model}:generateContent',
      queryParameters: {'key': active.apiKey},
      data: {'contents': _toGeminiContents(preview)},
      options: Options(
        headers: {'Content-Type': 'application/json'},
      ),
    );

    final text = _extractCandidateText(response.data ?? const {});
    return text.isEmpty ? 'New chat' : text.trim();
  }

  Future<_ActiveApiConfig> _resolveActive() async {
    final provider = await _secureStorage.readProvider() ?? _appConfig.provider;
    final apiKey = (await _secureStorage.readApiKey(provider))?.trim() ?? '';
    if (apiKey.isEmpty) {
      throw const ApiFailure('API key is not configured');
    }

    final model = _appConfig.modelFor(provider).trim();
    final baseUrl = switch (provider) {
      LlmProvider.deepseek => AppConstants.deepseekBaseUrl,
      LlmProvider.openai => AppConstants.openaiBaseUrl,
      LlmProvider.gemini => AppConstants.geminiBaseUrl,
    };

    return _ActiveApiConfig(
      provider: provider,
      apiKey: apiKey,
      model: model,
      baseUrl: baseUrl,
    );
  }

  List<Map<String, dynamic>> _toGeminiContents(List<Message> messages) {
    return messages
        .where((m) => m.content.trim().isNotEmpty)
        .map(
          (m) => {
            'role': m.role == MessageRole.user ? 'user' : 'model',
            'parts': [
              {'text': m.content}
            ],
          },
        )
        .toList();
  }

  String _extractCandidateText(Map<String, dynamic> json) {
    final candidates = json['candidates'];
    if (candidates is! List || candidates.isEmpty) return '';

    final first = candidates.first;
    if (first is! Map<String, dynamic>) return '';

    final content = first['content'];
    if (content is! Map<String, dynamic>) return '';

    final parts = content['parts'];
    if (parts is! List || parts.isEmpty) return '';

    final buffer = StringBuffer();
    for (final part in parts) {
      if (part is Map<String, dynamic>) {
        final text = part['text'] as String?;
        if (text != null && text.isNotEmpty) {
          buffer.write(text);
        }
      }
    }
    return buffer.toString();
  }
}

class _ActiveApiConfig {
  const _ActiveApiConfig({
    required this.provider,
    required this.apiKey,
    required this.model,
    required this.baseUrl,
  });

  final LlmProvider provider;
  final String apiKey;
  final String model;
  final String baseUrl;
}
