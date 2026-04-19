import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:intl/intl.dart';
import 'package:markdown/markdown.dart' as md;

import '../../domain/entities/message.dart';
import 'code_block_widget.dart';
import 'loading_dots.dart';
import 'thinking_indicator.dart';

class ChatBubble extends StatelessWidget {
  final Message message;

  const ChatBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final child = message.role == MessageRole.user
        ? _UserBubble(message: message)
        : _AiBubble(message: message);

    return child
        .animate(key: ValueKey('bubble_${message.id}'))
        .fadeIn(duration: 280.ms, curve: Curves.easeOut)
        .slideY(
          begin: 0.14,
          end: 0,
          duration: 280.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

// ─── User bubble ──────────────────────────────────────────────────────────────

class _UserBubble extends StatelessWidget {
  final Message message;
  const _UserBubble({required this.message});

  void _showActions(BuildContext context) {
    HapticFeedback.mediumImpact();
    _showMessageSheet(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onLongPress: () => _showActions(context),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          margin: const EdgeInsets.only(left: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.outline, width: 1),
          ),
          child: Text(
            message.content,
            style: TextStyle(
              color: cs.onSurface,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── AI bubble ────────────────────────────────────────────────────────────────

class _AiBubble extends StatelessWidget {
  final Message message;
  const _AiBubble({required this.message});

  void _showActions(BuildContext context) {
    HapticFeedback.mediumImpact();
    _showMessageSheet(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final isThinking = message.isStreaming && message.content.isEmpty;
    final isStreaming = message.isStreaming && message.content.isNotEmpty;

    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: message.content.isNotEmpty
            ? () => _showActions(context)
            : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.92,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isThinking)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: const ThinkingIndicator(),
                )
              else if (message.content.isNotEmpty)
                MarkdownBody(
                  data: message.content,
                  styleSheet: _buildMarkdownStyle(context),
                  builders: {'pre': _CodeBlockBuilder()},
                  selectable: true,
                ),
              if (isStreaming) ...[
                const SizedBox(height: 10),
                const LoadingDots(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  MarkdownStyleSheet _buildMarkdownStyle(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textColor = cs.onSurface;
    final primary = cs.primary;
    final outline = cs.outline;
    final surfaceVariant = cs.surfaceContainerHighest;

    return MarkdownStyleSheet(
      p: TextStyle(
          color: textColor, fontSize: 15, height: 1.65, letterSpacing: 0.1),
      h1: TextStyle(
          color: textColor,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          height: 1.4),
      h2: TextStyle(
          color: textColor,
          fontSize: 19,
          fontWeight: FontWeight.w600,
          height: 1.4),
      h3: TextStyle(
          color: textColor,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.4),
      code: TextStyle(
        color: primary,
        fontSize: 13,
        fontFamily: 'monospace',
        backgroundColor: surfaceVariant,
      ),
      codeblockDecoration: BoxDecoration(
        color: surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: outline, width: 1),
      ),
      blockquoteDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: primary, width: 3)),
      ),
      blockquotePadding: const EdgeInsets.only(left: 12),
      blockquote: TextStyle(
        color: cs.onSurfaceVariant,
        fontSize: 15,
        fontStyle: FontStyle.italic,
        height: 1.6,
      ),
      listBullet:
          TextStyle(color: textColor, fontSize: 15),
      strong: TextStyle(
          color: textColor, fontWeight: FontWeight.w600, fontSize: 15),
      em: TextStyle(
          color: textColor, fontStyle: FontStyle.italic, fontSize: 15),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: outline, width: 0.5)),
      ),
    );
  }
}

// ─── Code block element builder for markdown ─────────────────────────────────

class _CodeBlockBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(
      md.Element element, TextStyle? preferredStyle) {
    var code = '';
    String? language;

    if (element.children?.isNotEmpty ?? false) {
      final inner = element.children!.first;
      if (inner is md.Element) {
        code = inner.textContent;
        final cls = inner.attributes['class'];
        if (cls?.startsWith('language-') ?? false) {
          language = cls!.substring(9);
        }
      }
    }

    return CodeBlockWidget(
      code: code.trimRight(),
      language: language,
    );
  }
}

// ─── Long-press message action sheet ─────────────────────────────────────────

void _showMessageSheet(BuildContext context, Message message) {
  final cs = Theme.of(context).colorScheme;

  showModalBottomSheet(
    context: context,
    backgroundColor: cs.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 4),
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: cs.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Timestamp
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              DateFormat('MMM d, y · HH:mm').format(message.timestamp),
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontSize: 12,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Divider(height: 1, color: cs.outlineVariant),
          // Copy action
          ListTile(
            leading: Icon(Icons.copy_rounded, size: 20, color: cs.onSurface),
            title: const Text('Copy text'),
            onTap: () async {
              await Clipboard.setData(
                  ClipboardData(text: message.content));
              HapticFeedback.lightImpact();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Copied to clipboard'),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: cs.inverseSurface,
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
