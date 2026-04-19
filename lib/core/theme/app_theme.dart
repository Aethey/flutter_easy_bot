import 'package:flutter/material.dart';

import '../../presentation/bloc/theme/theme_state.dart';

class AppTheme {
  AppTheme._();

  // ─── Static Midnight dark palette (kept as-is from original) ──────────────
  static const Color _midnightBg = Color(0xFF131314);
  static const Color _midnightSurface = Color(0xFF1E1E1F);
  static const Color _midnightSurfaceVariant = Color(0xFF2A2A2B);
  static const Color _midnightOnBg = Color(0xFFE3E3E3);
  static const Color _midnightOnSurface = Color(0xFFBDBDBD);
  static const Color _midnightOutline = Color(0xFF3C3C3E);
  static const Color _midnightPrimary = Color(0xFF8AB4F8);

  // ─── Theme generation ─────────────────────────────────────────────────────

  static ThemeData light(AppColorScheme colorScheme) {
    if (colorScheme == AppColorScheme.midnight) {
      return _buildSeededTheme(
        seed: const Color(0xFF1565C0),
        brightness: Brightness.light,
      );
    }
    return _buildSeededTheme(
      seed: colorScheme.seed,
      brightness: Brightness.light,
    );
  }

  static ThemeData dark(AppColorScheme colorScheme) {
    if (colorScheme == AppColorScheme.midnight) {
      return _midnightDark();
    }
    return _buildSeededDark(colorScheme.seed);
  }

  // ─── Midnight custom dark (original hand-crafted theme) ───────────────────
  static ThemeData _midnightDark() {
    const scheme = ColorScheme.dark(
      surface: _midnightSurface,
      onSurface: _midnightOnSurface,
      primary: _midnightPrimary,
      onPrimary: Colors.black,
      surfaceContainerHighest: _midnightSurfaceVariant,
      outline: _midnightOutline,
    );
    return _base(
      scheme: scheme,
      scaffoldBg: _midnightBg,
      onBg: _midnightOnBg,
    );
  }

  // ─── Seeded dark: M3 ColorScheme.fromSeed with darkened bg override ───────
  static ThemeData _buildSeededDark(Color seed) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: Color.alphaBlend(seed.withAlpha(12), const Color(0xFF131314)),
      surfaceContainerHighest:
          Color.alphaBlend(seed.withAlpha(20), const Color(0xFF1E1E1F)),
    );
    return _base(
      scheme: scheme,
      scaffoldBg:
          Color.alphaBlend(seed.withAlpha(10), const Color(0xFF101010)),
      onBg: const Color(0xFFE3E3E3),
    );
  }

  // ─── Seeded light: standard M3 light ──────────────────────────────────────
  static ThemeData _buildSeededTheme({
    required Color seed,
    required Brightness brightness,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return _base(
      scheme: scheme,
      scaffoldBg: scheme.surface,
      onBg: scheme.onSurface,
    );
  }

  // ─── Shared base ThemeData ─────────────────────────────────────────────────
  static ThemeData _base({
    required ColorScheme scheme,
    required Color scaffoldBg,
    required Color onBg,
  }) {
    final isDark = scheme.brightness == Brightness.dark;
    final hintColor = isDark
        ? const Color(0xFF6E6E70)
        : scheme.onSurface.withAlpha(102);
    final outlineColor = isDark ? const Color(0xFF3C3C3E) : scheme.outlineVariant;
    final surfaceVariant = scheme.surfaceContainerHighest;

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: onBg),
        titleTextStyle: TextStyle(
          color: onBg,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.15,
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(color: outlineColor, width: 1),
        ),
        hintStyle: TextStyle(color: hintColor, fontSize: 15),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
      ),
      textTheme: TextTheme(
        bodyLarge: TextStyle(
          color: onBg,
          fontSize: 15,
          height: 1.6,
          letterSpacing: 0.1,
        ),
        bodyMedium: TextStyle(
          color: scheme.onSurfaceVariant,
          fontSize: 14,
          height: 1.5,
        ),
        labelSmall: TextStyle(color: hintColor, fontSize: 12),
      ),
      dividerTheme: DividerThemeData(color: outlineColor, thickness: 0.5),
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        textColor: onBg,
        iconColor: scheme.onSurfaceVariant,
      ),
    );
  }

  // ─── Static helpers used by widgets ───────────────────────────────────────

  static Color userBubbleBorder(BuildContext context) {
    return Theme.of(context).colorScheme.outline;
  }

  static Color userBubbleBg(BuildContext context) {
    return Theme.of(context).colorScheme.surfaceContainerHighest;
  }
}
