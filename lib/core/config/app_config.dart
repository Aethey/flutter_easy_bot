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
}
