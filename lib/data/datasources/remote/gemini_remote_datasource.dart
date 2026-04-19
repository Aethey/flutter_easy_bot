import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/error/failures.dart';
import '../../../domain/entities/message.dart';
import 'chat_remote_datasource.dart';

class GeminiRemoteDatasource implements ChatRemoteDatasource {
  GeminiRemoteDatasource({
    required Dio dio,
    required String apiKey,
    required String model,
  })  : _dio = dio,
        _apiKey = apiKey,
        _model = model;

  final Dio _dio;
  final String _apiKey;
  final String _model;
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
      final response = await _dio.post<ResponseBody>(
        '${AppConstants.geminiBaseUrl}/v1beta/models/$_model:streamGenerateContent',
        queryParameters: {
          'alt': 'sse',
          'key': _apiKey,
        },
        data: {
          'contents': _toGeminiContents(messages),
        },
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            'Content-Type': 'application/json',
          },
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

  @override
  Future<String> generateTitle(List<Message> messages) async {
    try {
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
        '${AppConstants.geminiBaseUrl}/v1beta/models/$_model:generateContent',
        queryParameters: {'key': _apiKey},
        data: {'contents': _toGeminiContents(preview)},
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      final text = _extractCandidateText(response.data ?? const {});
      return text.isEmpty ? 'New chat' : text.trim();
    } catch (_) {
      return 'New chat';
    }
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
