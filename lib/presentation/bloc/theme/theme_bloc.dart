import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme_event.dart';
import 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  static const _keyMode = 'bot_theme_mode';
  static const _keyColor = 'bot_color_scheme';

  final SharedPreferences _prefs;

  ThemeBloc(this._prefs) : super(const ThemeState()) {
    on<ThemeLoaded>(_onLoaded);
    on<ThemeModeChanged>(_onModeChanged);
    on<ThemeColorChanged>(_onColorChanged);
    add(const ThemeLoaded());
  }

  void _onLoaded(ThemeLoaded event, Emitter<ThemeState> emit) {
    final modeKey = _prefs.getString(_keyMode);
    final colorKey = _prefs.getString(_keyColor);

    final mode = AppThemeMode.values.firstWhere(
      (e) => e.key == modeKey,
      orElse: () => AppThemeMode.dark,
    );
    final color = AppColorScheme.values.firstWhere(
      (e) => e.key == colorKey,
      orElse: () => AppColorScheme.midnight,
    );

    emit(ThemeState(mode: mode, colorScheme: color));
  }

  Future<void> _onModeChanged(
    ThemeModeChanged event,
    Emitter<ThemeState> emit,
  ) async {
    emit(state.copyWith(mode: event.mode));
    await _prefs.setString(_keyMode, event.mode.key);
  }

  Future<void> _onColorChanged(
    ThemeColorChanged event,
    Emitter<ThemeState> emit,
  ) async {
    emit(state.copyWith(colorScheme: event.colorScheme));
    await _prefs.setString(_keyColor, event.colorScheme.key);
  }
}
