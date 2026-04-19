import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';
import '../constants/app_constants.dart';

class ApiSecureStorage {
  ApiSecureStorage(this._storage);

  final FlutterSecureStorage _storage;

  Future<LlmProvider?> readProvider() async {
    final raw = await _storage.read(key: AppConstants.envLlmProvider);
    if (raw == null || raw.trim().isEmpty) return null;
    return LlmProviderX.fromRaw(raw);
  }

  Future<void> writeProvider(LlmProvider provider) {
    return _storage.write(
      key: AppConstants.envLlmProvider,
      value: provider.value,
    );
  }

  Future<String?> readApiKey(LlmProvider provider) {
    return _storage.read(key: _apiKeyStorageKey(provider));
  }

  Future<void> writeApiKey({
    required LlmProvider provider,
    required String apiKey,
  }) {
    return _storage.write(
      key: _apiKeyStorageKey(provider),
      value: apiKey.trim(),
    );
  }

  String _apiKeyStorageKey(LlmProvider provider) {
    return switch (provider) {
      LlmProvider.deepseek => AppConstants.envDeepseekApiKey,
      LlmProvider.gemini => AppConstants.envGeminiApiKey,
      LlmProvider.openai => AppConstants.envOpenAiApiKey,
    };
  }
}
