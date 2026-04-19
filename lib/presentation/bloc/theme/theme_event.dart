import 'package:equatable/equatable.dart';

import 'theme_state.dart';

abstract class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

class ThemeLoaded extends ThemeEvent {
  const ThemeLoaded();
}

class ThemeModeChanged extends ThemeEvent {
  final AppThemeMode mode;
  const ThemeModeChanged(this.mode);

  @override
  List<Object?> get props => [mode];
}

class ThemeColorChanged extends ThemeEvent {
  final AppColorScheme colorScheme;
  const ThemeColorChanged(this.colorScheme);

  @override
  List<Object?> get props => [colorScheme];
}
