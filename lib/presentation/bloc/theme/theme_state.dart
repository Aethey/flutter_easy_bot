import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum AppThemeMode { system, light, dark }

enum AppColorScheme {
  midnight,
  ocean,
  violet,
  sage,
  sunset,
  rose,
}

extension AppColorSchemeX on AppColorScheme {
  Color get seed => const {
        AppColorScheme.midnight: Color(0xFF1565C0),
        AppColorScheme.ocean: Color(0xFF0288D1),
        AppColorScheme.violet: Color(0xFF7C3AED),
        AppColorScheme.sage: Color(0xFF00897B),
        AppColorScheme.sunset: Color(0xFFE64A19),
        AppColorScheme.rose: Color(0xFFD81B60),
      }[this]!;

  String get key => name;
}

extension AppThemeModeX on AppThemeMode {
  ThemeMode get flutterMode => const {
        AppThemeMode.system: ThemeMode.system,
        AppThemeMode.light: ThemeMode.light,
        AppThemeMode.dark: ThemeMode.dark,
      }[this]!;

  String get key => name;
}

class ThemeState extends Equatable {
  final AppThemeMode mode;
  final AppColorScheme colorScheme;

  const ThemeState({
    this.mode = AppThemeMode.dark,
    this.colorScheme = AppColorScheme.midnight,
  });

  ThemeState copyWith({AppThemeMode? mode, AppColorScheme? colorScheme}) {
    return ThemeState(
      mode: mode ?? this.mode,
      colorScheme: colorScheme ?? this.colorScheme,
    );
  }

  @override
  List<Object?> get props => [mode, colorScheme];
}
