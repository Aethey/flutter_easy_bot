class AppConstants {
  AppConstants._();

  static const String deepseekBaseUrl = 'https://api.deepseek.com';
  static const String openaiBaseUrl = 'https://api.openai.com';
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com';

  static const String chatCompletionsEndpoint = '/v1/chat/completions';

  static const String envLlmProvider = 'llm_provider';
  static const String envDeepseekApiKey = 'deepseek_api_key';
  static const String envGeminiApiKey = 'gemini_api_key';
  static const String envOpenAiApiKey = 'openai_api_key';

  static const String envDeepseekModel = 'deepseek_model';
  static const String envGeminiModel = 'gemini_model';
  static const String envOpenAiModel = 'openai_model';

  static const String defaultDeepseekModel = 'deepseek-chat';
  static const String defaultGeminiModel = 'gemini-2.0-flash';
  static const String defaultOpenAiModel = 'gpt-4.1-mini';

  static const int maxHistoryMessages = 50;
  static const Duration streamTimeout = Duration(minutes: 5);
}
