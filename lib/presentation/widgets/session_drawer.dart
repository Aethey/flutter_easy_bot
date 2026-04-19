import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../core/l10n/app_localizations.dart';
import '../../domain/entities/session.dart';
import '../bloc/chat/chat_bloc.dart';
import '../bloc/chat/chat_event.dart';
import '../bloc/session/session_bloc.dart';
import '../bloc/session/session_event.dart';
import '../bloc/session/session_state.dart';
import '../pages/settings/settings_page.dart';

class SessionDrawer extends StatelessWidget {
  const SessionDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Drawer(
      child: Column(
        children: [
          _DrawerHeader(l10n: l10n),
          const Divider(height: 1),
          Expanded(
            child: BlocBuilder<SessionBloc, SessionState>(
              builder: (context, state) {
                return _DrawerBody(sessions: state.sessions, l10n: l10n);
              },
            ),
          ),
          const Divider(height: 1),
          _SettingsButton(l10n: l10n),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _DrawerHeader extends StatelessWidget {
  final AppLocalizations l10n;
  const _DrawerHeader({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 12, 16),
        child: Row(
          children: [
            const _LogoText(),
            const Spacer(),
            IconButton(
              onPressed: () {
                context.read<ChatBloc>().add(const ChatNewSession());
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: l10n.newChat,
              style: IconButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoText extends StatelessWidget {
  const _LogoText();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'B',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF8AB4F8),
          ),
        ),
        Text(
          'O',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFFC084FC),
          ),
        ),
        Text(
          'T',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF34D399),
          ),
        ),
      ],
    );
  }
}

// ─── Body with search ─────────────────────────────────────────────────────────

class _DrawerBody extends StatefulWidget {
  final List<Session> sessions;
  final AppLocalizations l10n;

  const _DrawerBody({required this.sessions, required this.l10n});

  @override
  State<_DrawerBody> createState() => _DrawerBodyState();
}

class _DrawerBodyState extends State<_DrawerBody> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Session> get _filtered {
    if (_query.isEmpty) return widget.sessions;
    final q = _query.toLowerCase();
    return widget.sessions.where((s) {
      final title = (s.title ?? '').toLowerCase();
      return title.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = _filtered;

    return Column(
      children: [
        // ── Search field ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            style: TextStyle(fontSize: 14, color: cs.onSurface),
            decoration: InputDecoration(
              hintText: 'Search conversations…',
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 18,
                color: cs.onSurfaceVariant,
              ),
              suffixIcon:
                  _query.isNotEmpty
                      ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: cs.onSurfaceVariant,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                      : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              filled: true,
              fillColor: cs.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              isDense: true,
            ),
          ),
        ),
        // ── Session list / empty state ────────────────────
        Expanded(
          child:
              filtered.isEmpty
                  ? Center(
                    child: Text(
                      _query.isEmpty
                          ? widget.l10n.noConversations
                          : 'No results',
                      style: TextStyle(
                        color: cs.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  )
                  : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      return _SessionTile(
                            session: filtered[index],
                            l10n: widget.l10n,
                          )
                          .animate(delay: (index * 30).ms)
                          .fadeIn(duration: 200.ms)
                          .slideX(begin: -0.04, end: 0, duration: 200.ms);
                    },
                  ),
        ),
      ],
    );
  }
}

// ─── Session tile ─────────────────────────────────────────────────────────────

class _SessionTile extends StatelessWidget {
  final Session session;
  final AppLocalizations l10n;

  const _SessionTile({required this.session, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final chatBloc = context.read<ChatBloc>();
    final isActive = chatBloc.state.session?.id == session.id;
    final primary = Theme.of(context).colorScheme.primary;
    final cs = Theme.of(context).colorScheme;

    return Dismissible(
      key: Key(session.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red.withAlpha(51),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
      ),
      onDismissed:
          (_) => context.read<SessionBloc>().add(
            SessionDeleteRequested(session.id),
          ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
        selected: isActive,
        selectedTileColor: primary.withAlpha(26),
        title: Text(
          session.title ?? l10n.newConversation,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            color: isActive ? primary : cs.onSurface,
            fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
        subtitle: Text(
          _formatDate(session.updatedAt),
          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
        ),
        onTap: () {
          chatBloc.add(ChatSessionLoaded(session));
          Navigator.of(context).pop();
        },
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return diff.inMinutes <= 1 ? 'Just now' : '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return DateFormat('EEEE').format(dt);
    } else {
      return DateFormat('MMM d').format(dt);
    }
  }
}

// ─── Settings button ──────────────────────────────────────────────────────────

class _SettingsButton extends StatelessWidget {
  final AppLocalizations l10n;
  const _SettingsButton({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        leading: Icon(
          Icons.settings_outlined,
          color: cs.onSurfaceVariant,
          size: 20,
        ),
        title: Text(
          l10n.settings,
          style: TextStyle(fontSize: 14, color: cs.onSurface),
        ),
        onTap: () {
          Navigator.of(context).pop();
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const SettingsPage()));
        },
      ),
    );
  }
}
