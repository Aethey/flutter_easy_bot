import 'package:equatable/equatable.dart';

import '../../../core/config/app_config.dart';

class ApiSettingsState extends Equatable {
  const ApiSettingsState({
    this.isLoading = true,
    this.isSaving = false,
    this.needsSetup = false,
    this.provider = LlmProvider.deepseek,
    this.errorMessage,
    this.successTick = 0,
  });

  final bool isLoading;
  final bool isSaving;
  final bool needsSetup;
  final LlmProvider provider;
  final String? errorMessage;
  final int successTick;

  ApiSettingsState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? needsSetup,
    LlmProvider? provider,
    String? errorMessage,
    bool clearError = false,
    int? successTick,
  }) {
    return ApiSettingsState(
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      needsSetup: needsSetup ?? this.needsSetup,
      provider: provider ?? this.provider,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successTick: successTick ?? this.successTick,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSaving,
        needsSetup,
        provider,
        errorMessage,
        successTick,
      ];
}
