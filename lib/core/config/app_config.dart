import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../constants/app_constants.dart';

enum LlmProvider { deepseek, gemini, openai }

class AppConfig {
  AppConfig._({
    required this.provider,
    required this.deepseekApiKey,
    required this.geminiApiKey,
    required this.openAiApiKey,
    required this.deepseekModel,
    required this.geminiModel,
    required this.openAiModel,
  });

  final LlmProvider provider;
  final String deepseekApiKey;
  final String geminiApiKey;
  final String openAiApiKey;
  final String deepseekModel;
  final String geminiModel;
  final String openAiModel;

  factory AppConfig.fromEnv() {
    final providerRaw = (dotenv.env[AppConstants.envLlmProvider] ?? 'deepseek')
        .trim()
        .toLowerCase();

    return AppConfig._(
      provider: switch (providerRaw) {
        'gemini' => LlmProvider.gemini,
        'openai' => LlmProvider.openai,
        _ => LlmProvider.deepseek,
      },
      deepseekApiKey: (dotenv.env[AppConstants.envDeepseekApiKey] ?? '').trim(),
      geminiApiKey: (dotenv.env[AppConstants.envGeminiApiKey] ?? '').trim(),
      openAiApiKey: (dotenv.env[AppConstants.envOpenAiApiKey] ?? '').trim(),
      deepseekModel:
          (dotenv.env[AppConstants.envDeepseekModel] ?? AppConstants.defaultDeepseekModel)
              .trim(),
      geminiModel:
          (dotenv.env[AppConstants.envGeminiModel] ?? AppConstants.defaultGeminiModel).trim(),
      openAiModel:
          (dotenv.env[AppConstants.envOpenAiModel] ?? AppConstants.defaultOpenAiModel).trim(),
    );
  }

  String envKeyFor(LlmProvider provider) {
    return switch (provider) {
      LlmProvider.deepseek => deepseekApiKey,
      LlmProvider.gemini => geminiApiKey,
      LlmProvider.openai => openAiApiKey,
    };
  }

  String modelFor(LlmProvider provider) {
    return switch (provider) {
      LlmProvider.deepseek => deepseekModel,
      LlmProvider.gemini => geminiModel,
      LlmProvider.openai => openAiModel,
    };
  }
}

extension LlmProviderX on LlmProvider {
  String get value => switch (this) {
        LlmProvider.deepseek => 'deepseek',
        LlmProvider.gemini => 'gemini',
        LlmProvider.openai => 'openai',
      };

  String get displayName => switch (this) {
        LlmProvider.deepseek => 'DeepSeek',
        LlmProvider.gemini => 'Gemini',
        LlmProvider.openai => 'GPT',
      };

  static LlmProvider fromRaw(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'gemini' => LlmProvider.gemini,
      'openai' => LlmProvider.openai,
      _ => LlmProvider.deepseek,
    };
  }
}
