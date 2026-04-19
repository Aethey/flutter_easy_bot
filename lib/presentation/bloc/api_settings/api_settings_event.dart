import 'package:equatable/equatable.dart';

import '../../../core/config/app_config.dart';

sealed class ApiSettingsEvent extends Equatable {
  const ApiSettingsEvent();

  @override
  List<Object?> get props => [];
}

class ApiSettingsLoadRequested extends ApiSettingsEvent {
  const ApiSettingsLoadRequested();
}

class ApiSettingsSaveRequested extends ApiSettingsEvent {
  const ApiSettingsSaveRequested({
    required this.provider,
    required this.apiKey,
  });

  final LlmProvider provider;
  final String apiKey;

  @override
  List<Object?> get props => [provider, apiKey];
}

class ApiSettingsStatusCleared extends ApiSettingsEvent {
  const ApiSettingsStatusCleared();
}
