import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Shown when the AI has been called but no token has arrived yet.
class ThinkingIndicator extends StatelessWidget {
  const ThinkingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(3, (i) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color.withAlpha(200),
            shape: BoxShape.circle,
          ),
        )
            .animate(
              onPlay: (c) => c.repeat(reverse: true),
              delay: (i * 140).ms,
            )
            .slideY(
              begin: 0,
              end: -0.6,
              duration: 500.ms,
              curve: Curves.easeInOut,
            )
            .then()
            .slideY(
              begin: -0.6,
              end: 0,
              duration: 500.ms,
              curve: Curves.easeInOut,
            );
      }),
    );
  }
}
