import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entities/message.dart';
import '../../bloc/api_settings/api_settings_bloc.dart';
import '../../bloc/api_settings/api_settings_state.dart';
import '../../bloc/chat/chat_bloc.dart';
import '../../bloc/chat/chat_event.dart';
import '../../bloc/chat/chat_state.dart';
import '../../bloc/session/session_bloc.dart';
import '../../bloc/session/session_event.dart';
import '../../widgets/api_settings_dialog.dart';
import '../../widgets/chat_bubble.dart';
import '../../widgets/chat_input_bar.dart';
import '../../widgets/logo_widget.dart';
import '../../widgets/scroll_to_bottom_button.dart';
import '../../widgets/session_drawer.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ScrollController _scrollController = ScrollController();
  bool _showScrollButton = false;
  bool _userScrolledUp = false;
  String? _lastSessionId;
  bool _hasShownInitialApiDialog = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<SessionBloc>().add(const SessionLoadRequested());
    context.read<ChatBloc>().add(const ChatNewSession());
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final atBottom = _scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 80;
    setState(() {
      _userScrolledUp = !atBottom;
      _showScrollButton = !atBottom;
    });
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    if (animated) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  void _autoScroll() {
    if (!_userScrolledUp) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ChatBloc, ChatState>(
          listenWhen: (prev, curr) =>
              prev.messages.length != curr.messages.length ||
              prev.session?.id != curr.session?.id,
          listener: (context, state) {
            if (state.session?.id != _lastSessionId) {
              _lastSessionId = state.session?.id;
              _userScrolledUp = false;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_scrollController.hasClients &&
                    _scrollController.position.hasContentDimensions) {
                  _scrollController.jumpTo(
                      _scrollController.position.maxScrollExtent);
                }
              });
            } else {
              _autoScroll();
            }

            if (!state.isStreaming) {
              context.read<SessionBloc>().add(const SessionRefreshRequested());
            }
          },
        ),
        BlocListener<ApiSettingsBloc, ApiSettingsState>(
          listenWhen: (prev, curr) =>
              prev.isLoading != curr.isLoading ||
              prev.needsSetup != curr.needsSetup,
          listener: (context, state) {
            if (!state.isLoading &&
                state.needsSetup &&
                !_hasShownInitialApiDialog) {
              _hasShownInitialApiDialog = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!context.mounted) return;
                showApiSettingsDialog(context, mandatory: true);
              });
            }
          },
        ),
      ],
      child: Scaffold(
        drawer: const SessionDrawer(),
        appBar: _buildAppBar(context),
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(child: _buildBody()),
                  BlocBuilder<ChatBloc, ChatState>(
                    builder: (context, state) => ChatInputBar(
                      isStreaming: state.isStreaming,
                      onSend: (text) {
                        HapticFeedback.lightImpact();
                        _userScrolledUp = false;
                        context.read<ChatBloc>().add(ChatMessageSent(text));
                      },
                      onStop: () {
                        HapticFeedback.mediumImpact();
                        context
                            .read<ChatBloc>()
                            .add(const ChatStopRequested());
                      },
                    ),
                  ),
                ],
              ),
              // ── Scroll-to-bottom button ──────────────────
              Positioned.fill(
                child: AnimatedOpacity(
                  opacity: _showScrollButton ? 1.0 : 0.0,
                  duration: 200.ms,
                  child: IgnorePointer(
                    ignoring: !_showScrollButton,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 80),
                        child: ScrollToBottomButton(
                          onPressed: () {
                            _userScrolledUp = false;
                            _scrollToBottom();
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBar(
      leading: Builder(
        builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
          tooltip: l10n.history,
        ),
      ),
      title: BlocBuilder<ChatBloc, ChatState>(
        buildWhen: (prev, curr) =>
            prev.session?.title != curr.session?.title ||
            prev.session?.id != curr.session?.id,
        builder: (context, state) {
          final title = state.session?.title;
          return AnimatedSwitcher(
            duration: 300.ms,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: title != null
                ? Text(title,
                    key: ValueKey(title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis)
                : const SizedBox.shrink(key: ValueKey('empty')),
          );
        },
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined, size: 20),
          onPressed: () =>
              context.read<ChatBloc>().add(const ChatNewSession()),
          tooltip: l10n.newChat,
        ),
      ],
    );
  }

  Widget _buildBody() {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: 400.ms,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1.0).animate(anim),
              child: child,
            ),
          ),
          child: state.hasMessages
              ? _MessageList(
                  key: const ValueKey('messages'),
                  messages: state.messages,
                  scrollController: _scrollController,
                )
              : const _EmptyState(key: ValueKey('empty')),
        );
      },
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: const LogoWidget(),
      ),
    );
  }
}

// ─── Message list ─────────────────────────────────────────────────────────────

class _MessageList extends StatelessWidget {
  final List<Message> messages;
  final ScrollController scrollController;

  const _MessageList({
    super.key,
    required this.messages,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isLast = index == messages.length - 1;

        return Padding(
          key: ValueKey(message.id),
          padding: EdgeInsets.only(
            bottom: isLast && message.role == MessageRole.assistant
                ? 32
                : 12,
          ),
          child: ChatBubble(message: message),
        );
      },
    );
  }
}
