import 'package:flutter/material.dart';

class LoadingDots extends StatefulWidget {
  final Color color;
  final double size;

  const LoadingDots({
    super.key,
    this.color = const Color(0xFF8AB4F8),
    this.size = 5,
  });

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with TickerProviderStateMixin {
  final List<AnimationController> _controllers = [];
  final List<Animation<double>> _animations = [];

  static const int _dotCount = 3;
  static const Duration _animDuration = Duration(milliseconds: 600);
  static const Duration _stagger = Duration(milliseconds: 150);

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < _dotCount; i++) {
      final controller = AnimationController(vsync: this, duration: _animDuration)
        ..repeat(reverse: true);
      _controllers.add(controller);
      _animations.add(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
      Future.delayed(_stagger * i, () {
        if (mounted) controller.forward();
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_dotCount, (i) {
        return AnimatedBuilder(
          animation: _animations[i],
          builder: (context, _) {
            return Container(
              margin: EdgeInsets.symmetric(horizontal: widget.size * 0.3),
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.color.withAlpha(
                  ((_animations[i].value * 0.7 + 0.3) * 255).round(),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
