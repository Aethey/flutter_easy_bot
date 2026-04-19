import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/error/failures.dart';
import '../../../domain/entities/message.dart';
import '../../models/message_model.dart';
import 'chat_remote_datasource.dart';

class OpenAiCompatibleRemoteDatasource implements ChatRemoteDatasource {
  OpenAiCompatibleRemoteDatasource({
    required Dio dio,
    required String baseUrl,
    required String apiKey,
    required String model,
  })  : _dio = dio,
        _baseUrl = baseUrl,
        _apiKey = apiKey,
        _model = model;

  final Dio _dio;
  final String _baseUrl;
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
      final body = {
        'model': _model,
        'messages': messages
            .map((m) => MessageModel.fromEntity(m).toApiFormat())
            .toList(),
        'stream': true,
        'max_tokens': 4096,
      };

      final response = await _dio.post<ResponseBody>(
        '$_baseUrl${AppConstants.chatCompletionsEndpoint}',
        data: body,
        options: Options(
          responseType: ResponseType.stream,
          headers: {
            'Authorization': 'Bearer $_apiKey',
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
        '$_baseUrl${AppConstants.chatCompletionsEndpoint}',
        data: {
          'model': _model,
          'messages': preview,
          'max_tokens': 20,
          'stream': false,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
        ),
      );

      final choices = response.data?['choices'] as List<dynamic>?;
      if (choices == null || choices.isEmpty) return 'New chat';

      final message = choices[0]['message'] as Map<String, dynamic>?;
      final content = message?['content'] as String?;
      return content?.trim() ?? 'New chat';
    } catch (_) {
      return 'New chat';
    }
  }
}
