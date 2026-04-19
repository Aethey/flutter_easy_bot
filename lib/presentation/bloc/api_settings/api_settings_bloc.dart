import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config.dart';
import '../../../core/utils/api_key_validator.dart';
import '../../../core/utils/api_secure_storage.dart';
import 'api_settings_event.dart';
import 'api_settings_state.dart';

class ApiSettingsBloc extends Bloc<ApiSettingsEvent, ApiSettingsState> {
  ApiSettingsBloc({
    required ApiSecureStorage storage,
    required ApiKeyValidator validator,
    required AppConfig appConfig,
  })  : _storage = storage,
        _validator = validator,
        _appConfig = appConfig,
        super(ApiSettingsState(provider: appConfig.provider)) {
    on<ApiSettingsLoadRequested>(_onLoadRequested);
    on<ApiSettingsSaveRequested>(_onSaveRequested);
    on<ApiSettingsStatusCleared>(_onStatusCleared);

    add(const ApiSettingsLoadRequested());
  }

  final ApiSecureStorage _storage;
  final ApiKeyValidator _validator;
  final AppConfig _appConfig;

  Future<void> _onLoadRequested(
    ApiSettingsLoadRequested event,
    Emitter<ApiSettingsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    final provider = await _storage.readProvider() ?? _appConfig.provider;
    final savedKey = (await _storage.readApiKey(provider))?.trim() ?? '';

    emit(state.copyWith(
      isLoading: false,
      provider: provider,
      needsSetup: savedKey.isEmpty,
      clearError: true,
    ));
  }

  Future<void> _onSaveRequested(
    ApiSettingsSaveRequested event,
    Emitter<ApiSettingsState> emit,
  ) async {
    final apiKey = event.apiKey.trim();
    if (apiKey.isEmpty) {
      emit(state.copyWith(
        isSaving: false,
        errorMessage: 'Please enter an API key.',
      ));
      return;
    }

    emit(state.copyWith(
      isSaving: true,
      provider: event.provider,
      clearError: true,
    ));

    final result = await _validator.validate(
      provider: event.provider,
      apiKey: apiKey,
    );

    if (!result.isValid) {
      emit(state.copyWith(
        isSaving: false,
        errorMessage:
            result.message ?? 'API key validation failed. Check provider and key.',
      ));
      return;
    }

    await _storage.writeProvider(event.provider);
    await _storage.writeApiKey(provider: event.provider, apiKey: apiKey);

    emit(state.copyWith(
      isSaving: false,
      provider: event.provider,
      needsSetup: false,
      clearError: true,
      successTick: state.successTick + 1,
    ));
  }

  void _onStatusCleared(
    ApiSettingsStatusCleared event,
    Emitter<ApiSettingsState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }
}
