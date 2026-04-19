import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../constants/app_constants.dart';

class ApiKeyValidationResult {
  const ApiKeyValidationResult({
    required this.isValid,
    this.message,
  });

  final bool isValid;
  final String? message;
}

class ApiKeyValidator {
  ApiKeyValidator({
    required Dio dio,
    required AppConfig config,
  }) : _dio = dio;

  final Dio _dio;

  Future<ApiKeyValidationResult> validate({
    required LlmProvider provider,
    required String apiKey,
  }) async {
    if (apiKey.trim().isEmpty) {
      return const ApiKeyValidationResult(
        isValid: false,
        message: 'Please enter an API key.',
      );
    }

    try {
      switch (provider) {
        case LlmProvider.deepseek:
          await _validateOpenAiCompatible(
            baseUrl: AppConstants.deepseekBaseUrl,
            apiKey: apiKey,
          );
          return const ApiKeyValidationResult(isValid: true);
        case LlmProvider.openai:
          await _validateOpenAiCompatible(
            baseUrl: AppConstants.openaiBaseUrl,
            apiKey: apiKey,
          );
          return const ApiKeyValidationResult(isValid: true);
        case LlmProvider.gemini:
          await _validateGemini(
            apiKey: apiKey,
          );
          return const ApiKeyValidationResult(isValid: true);
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode ?? 0;
      if (provider == LlmProvider.deepseek && code == 402) {
        return const ApiKeyValidationResult(
          isValid: false,
          message: 'DeepSeek key is valid, but account balance is insufficient (402).',
        );
      }
      if (code == 401 || code == 403) {
        return const ApiKeyValidationResult(
          isValid: false,
          message: 'Invalid API key or no permission for this provider.',
        );
      }
      if (code == 429) {
        return const ApiKeyValidationResult(
          isValid: false,
          message: 'Key is valid but quota/rate limit was hit (429).',
        );
      }
      if (code == 400 || code == 404) {
        return ApiKeyValidationResult(
          isValid: false,
          message:
              'Request rejected ($code). Check provider selection or model configuration.',
        );
      }
      if (code == 0) {
        final detail = switch (e.type) {
          DioExceptionType.connectionTimeout => 'connection timeout',
          DioExceptionType.sendTimeout => 'send timeout',
          DioExceptionType.receiveTimeout => 'receive timeout',
          DioExceptionType.connectionError => 'connection error',
          DioExceptionType.cancel => 'request cancelled',
          _ => 'network',
        };
        return ApiKeyValidationResult(
          isValid: false,
          message: 'Validation request failed ($detail). Check internet/VPN/proxy.',
        );
      }
      return ApiKeyValidationResult(
        isValid: false,
        message: 'Validation request failed ($code).',
      );
    } catch (_) {
      return const ApiKeyValidationResult(
        isValid: false,
        message: 'Validation failed due to an unexpected error.',
      );
    }
  }

  Future<void> _validateOpenAiCompatible({
    required String baseUrl,
    required String apiKey,
  }) {
    return _dio.get<Map<String, dynamic>>(
      '$baseUrl/v1/models',
      options: Options(
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  Future<void> _validateGemini({
    required String apiKey,
  }) {
    return _dio.get<Map<String, dynamic>>(
      '${AppConstants.geminiBaseUrl}/v1beta/models',
      queryParameters: {'key': apiKey},
      options: Options(
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }
}
