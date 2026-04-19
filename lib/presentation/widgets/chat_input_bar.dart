import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/l10n/app_localizations.dart';

const _charWarning = 800;
const _charLimit = 2000;

class ChatInputBar extends StatefulWidget {
  final bool isStreaming;
  final void Function(String text) onSend;
  final VoidCallback? onStop;

  const ChatInputBar({
    super.key,
    required this.isStreaming,
    required this.onSend,
    this.onStop,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;
  int _charCount = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final text = _controller.text;
    final has = text.trim().isNotEmpty;
    if (has != _hasText || text.length != _charCount) {
      setState(() {
        _hasText = has;
        _charCount = text.length;
      });
    }
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    widget.onSend(text);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;
    final showCounter = _charCount > _charWarning;
    final isOverLimit = _charCount > _charLimit;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Char counter (appears when > charWarning) ──
            AnimatedSize(
              duration: 200.ms,
              curve: Curves.easeOut,
              child: showCounter
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '$_charCount / $_charLimit',
                            style: TextStyle(
                              fontSize: 11,
                              color: isOverLimit
                                  ? cs.error
                                  : cs.onSurfaceVariant,
                              fontWeight: isOverLimit
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          )
                              .animate(key: const ValueKey('counter'))
                              .fadeIn(duration: 200.ms)
                              .slideY(begin: 0.3, end: 0, duration: 200.ms),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            // ── Input row ──────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !widget.isStreaming,
                    maxLines: 6,
                    minLines: 1,
                    maxLength: _charLimit,
                    textInputAction: TextInputAction.newline,
                    keyboardType: TextInputType.multiline,
                    style: TextStyle(
                      color: cs.onSurface,
                      fontSize: 15,
                      height: 1.5,
                    ),
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context).messageHint,
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                AnimatedSwitcher(
                  duration: 200.ms,
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: anim,
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: widget.isStreaming
                      ? _StopButton(
                          key: const ValueKey('stop'),
                          onStop: widget.onStop,
                        )
                      : _SendButton(
                          key: const ValueKey('send'),
                          enabled: _hasText && !isOverLimit,
                          onSend: _handleSend,
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onSend;

  const _SendButton({super.key, required this.enabled, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: enabled ? onSend : null,
      child: AnimatedContainer(
        duration: 200.ms,
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: enabled ? cs.primary : cs.surfaceContainerHighest,
        ),
        child: Icon(
          Icons.arrow_upward_rounded,
          size: 20,
          color: enabled ? cs.onPrimary : cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _StopButton extends StatelessWidget {
  final VoidCallback? onStop;
  const _StopButton({super.key, this.onStop});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onStop,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: cs.outline, width: 1.5),
          color: cs.surfaceContainerHighest,
        ),
        child: Icon(Icons.stop_rounded, size: 20, color: cs.onSurface),
      )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(begin: 1.0, end: 1.06, duration: 800.ms,
              curve: Curves.easeInOut),
    );
  }
}
