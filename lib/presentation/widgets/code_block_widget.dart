import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CodeBlockWidget extends StatefulWidget {
  final String code;
  final String? language;

  const CodeBlockWidget({
    super.key,
    required this.code,
    this.language,
  });

  @override
  State<CodeBlockWidget> createState() => _CodeBlockWidgetState();
}

class _CodeBlockWidgetState extends State<CodeBlockWidget> {
  bool _copied = false;

  Future<void> _handleCopy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    HapticFeedback.lightImpact();
    if (!mounted) return;
    setState(() => _copied = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF1E1E2E);
    const headerBg = Color(0xFF181825);
    const textColor = Color(0xFFCDD6F4);
    const commentColor = Color(0xFF6C7086);
    final lang = widget.language;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withAlpha(18), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(60),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header bar ──────────────────────────────────
            Container(
              color: headerBg,
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                children: [
                  // Traffic-light dots
                  _TrafficDot(color: const Color(0xFFFF5F57)),
                  const SizedBox(width: 6),
                  _TrafficDot(color: const Color(0xFFFFBD2E)),
                  const SizedBox(width: 6),
                  _TrafficDot(color: const Color(0xFF28C840)),
                  const SizedBox(width: 12),
                  if (lang != null)
                    Text(
                      lang.toLowerCase(),
                      style: const TextStyle(
                        color: commentColor,
                        fontSize: 11,
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  const Spacer(),
                  // Copy button
                  GestureDetector(
                    onTap: _handleCopy,
                    child: AnimatedSwitcher(
                      duration: 200.ms,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(scale: anim, child: child),
                      ),
                      child: _copied
                          ? const Row(
                              key: ValueKey('copied'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_rounded,
                                    size: 14,
                                    color: Color(0xFFA6E3A1)),
                                SizedBox(width: 4),
                                Text(
                                  'Copied',
                                  style: TextStyle(
                                    color: Color(0xFFA6E3A1),
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            )
                          : const Row(
                              key: ValueKey('copy'),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.copy_rounded,
                                    size: 14,
                                    color: commentColor),
                                SizedBox(width: 4),
                                Text(
                                  'Copy',
                                  style: TextStyle(
                                    color: commentColor,
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
            // ── Code content ────────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: SelectableText(
                widget.code,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 13,
                  fontFamily: 'monospace',
                  height: 1.65,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrafficDot extends StatelessWidget {
  final Color color;
  const _TrafficDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
