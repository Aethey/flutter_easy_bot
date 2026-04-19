import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/l10n/app_localizations.dart';

class LogoWidget extends StatefulWidget {
  const LogoWidget({super.key});

  @override
  State<LogoWidget> createState() => _LogoWidgetState();
}

class _LogoWidgetState extends State<LogoWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _colorController;

  @override
  void initState() {
    super.initState();
    _colorController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            _CyclingLetter(
                  letter: 'B',
                  colorA: const Color(0xFF8AB4F8),
                  colorB: const Color(0xFF60CDFF),
                  controller: _colorController,
                  phase: 0.0,
                )
                .animate()
                .fadeIn(duration: 400.ms)
                .scaleXY(
                  begin: 0.4,
                  end: 1.0,
                  curve: Curves.elasticOut,
                  duration: 700.ms,
                ),
            _CyclingLetter(
                  letter: 'O',
                  colorA: const Color(0xFFC084FC),
                  colorB: const Color(0xFFF472B6),
                  controller: _colorController,
                  phase: 0.33,
                )
                .animate(delay: 80.ms)
                .fadeIn(duration: 400.ms)
                .scaleXY(
                  begin: 0.4,
                  end: 1.0,
                  curve: Curves.elasticOut,
                  duration: 700.ms,
                ),
            _CyclingLetter(
                  letter: 'T',
                  colorA: const Color(0xFF34D399),
                  colorB: const Color(0xFF6EE7B7),
                  controller: _colorController,
                  phase: 0.66,
                )
                .animate(delay: 160.ms)
                .fadeIn(duration: 400.ms)
                .scaleXY(
                  begin: 0.4,
                  end: 1.0,
                  curve: Curves.elasticOut,
                  duration: 700.ms,
                ),
          ],
        ),
        const SizedBox(height: 18),
        Builder(
              builder:
                  (context) => Text(
                    AppLocalizations.of(context).howCanIHelp,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withAlpha(140),
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.15,
                    ),
                  ),
            )
            .animate(delay: 500.ms)
            .fadeIn(duration: 500.ms)
            .slideY(
              begin: 0.4,
              end: 0,
              curve: Curves.easeOutCubic,
              duration: 500.ms,
            ),
      ],
    );
  }
}

class _CyclingLetter extends StatelessWidget {
  final String letter;
  final Color colorA;
  final Color colorB;
  final AnimationController controller;
  final double phase;

  const _CyclingLetter({
    required this.letter,
    required this.colorA,
    required this.colorB,
    required this.controller,
    required this.phase,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = (math.sin((controller.value + phase) * 2 * math.pi) + 1) / 2;
        final color = Color.lerp(colorA, colorB, t)!;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          child: Text(
            letter,
            style: TextStyle(
              fontSize: 62,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -2,
              height: 1.0,
              shadows: [
                Shadow(
                  color: color.withAlpha(120),
                  blurRadius: 24,
                  offset: Offset.zero,
                ),
                Shadow(
                  color: color.withAlpha(60),
                  blurRadius: 48,
                  offset: Offset.zero,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
