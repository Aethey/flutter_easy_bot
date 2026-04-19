import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/app_config.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../bloc/api_settings/api_settings_bloc.dart';
import '../../bloc/api_settings/api_settings_state.dart';
import '../../bloc/locale/locale_bloc.dart';
import '../../bloc/locale/locale_event.dart';
import '../../bloc/locale/locale_state.dart';
import '../../bloc/theme/theme_bloc.dart';
import '../../bloc/theme/theme_event.dart';
import '../../bloc/theme/theme_state.dart';
import '../../widgets/api_settings_dialog.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _SectionHeader(label: l10n.appearance),
          _ThemeModeSection(l10n: l10n),
          const SizedBox(height: 8),
          _ColorThemeSection(l10n: l10n),
          const Divider(height: 32),
          _SectionHeader(label: l10n.language),
          _LanguageSection(l10n: l10n),
          const Divider(height: 32),
          const _SectionHeader(label: 'AI'),
          const _ApiSettingsSection(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ApiSettingsSection extends StatelessWidget {
  const _ApiSettingsSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ApiSettingsBloc, ApiSettingsState>(
      builder: (context, state) {
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          leading: const Icon(Icons.key_outlined, size: 20),
          title: const Text(
            'API Configuration',
            style: TextStyle(fontSize: 15),
          ),
          subtitle: Text(
            'Current provider: ${state.provider.displayName}',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showApiSettingsDialog(context, mandatory: false),
        );
      },
    );
  }
}

// ─── Section header ──────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

// ─── Theme mode: SegmentedButton ─────────────────────────────────────────────

class _ThemeModeSection extends StatelessWidget {
  final AppLocalizations l10n;

  const _ThemeModeSection({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return SegmentedButton<AppThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: AppThemeMode.system,
                icon: const Icon(Icons.brightness_auto_outlined, size: 16),
                label: Text(l10n.system),
              ),
              ButtonSegment(
                value: AppThemeMode.light,
                icon: const Icon(Icons.light_mode_outlined, size: 16),
                label: Text(l10n.light),
              ),
              ButtonSegment(
                value: AppThemeMode.dark,
                icon: const Icon(Icons.dark_mode_outlined, size: 16),
                label: Text(l10n.dark),
              ),
            ],
            selected: {state.mode},
            onSelectionChanged: (selection) {
              context
                  .read<ThemeBloc>()
                  .add(ThemeModeChanged(selection.first));
            },
          );
        },
      ),
    );
  }
}

// ─── Color theme grid ─────────────────────────────────────────────────────────

class _ColorThemeSection extends StatelessWidget {
  final AppLocalizations l10n;

  const _ColorThemeSection({required this.l10n});

  String _name(AppColorScheme cs) => switch (cs) {
        AppColorScheme.midnight => l10n.midnight,
        AppColorScheme.ocean => l10n.ocean,
        AppColorScheme.violet => l10n.violet,
        AppColorScheme.sage => l10n.sage,
        AppColorScheme.sunset => l10n.sunset,
        AppColorScheme.rose => l10n.rose,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: AppColorScheme.values.map((cs) {
              final isSelected = state.colorScheme == cs;
              return _ColorChip(
                colorScheme: cs,
                label: _name(cs),
                isSelected: isSelected,
                onTap: () => context
                    .read<ThemeBloc>()
                    .add(ThemeColorChanged(cs)),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _ColorChip extends StatelessWidget {
  final AppColorScheme colorScheme;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorChip({
    required this.colorScheme,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final seed = colorScheme.seed;
    final outline = Theme.of(context).colorScheme.outline;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? seed.withAlpha(38)
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
            color: isSelected ? seed : outline,
            width: isSelected ? 1.5 : 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: seed,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? seed
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Icon(Icons.check_rounded, size: 14, color: seed),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Language picker ──────────────────────────────────────────────────────────

class _LanguageSection extends StatelessWidget {
  final AppLocalizations l10n;

  const _LanguageSection({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final options = [
      (const Locale('en'), l10n.english, '🇺🇸'),
      (const Locale('ja'), l10n.japanese, '🇯🇵'),
      (const Locale('zh'), l10n.chinese, '🇨🇳'),
    ];

    return BlocBuilder<LocaleBloc, LocaleState>(
      builder: (context, state) {
        final primary = Theme.of(context).colorScheme.primary;
        return Column(
          children: options.map((opt) {
            final (locale, name, flag) = opt;
            final isSelected =
                state.locale.languageCode == locale.languageCode;
            return ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20),
              leading: Text(flag, style: const TextStyle(fontSize: 20)),
              title: Text(
                name,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight:
                      isSelected ? FontWeight.w500 : FontWeight.w400,
                  color: isSelected
                      ? primary
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
              trailing: isSelected
                  ? Icon(Icons.check_rounded, color: primary, size: 20)
                  : null,
              onTap: () => context
                  .read<LocaleBloc>()
                  .add(LocaleChanged(locale)),
            );
          }).toList(),
        );
      },
    );
  }
}
