import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../core/error/failures.dart';
import '../../../domain/entities/message.dart';
import '../../../domain/entities/session.dart';
import '../../../domain/usecases/generate_title_usecase.dart';
import '../../../domain/usecases/save_session_usecase.dart';
import '../../../domain/usecases/stream_chat_response_usecase.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final StreamChatResponseUsecase _streamChatResponse;
  final GenerateTitleUsecase _generateTitle;
  final SaveSessionUsecase _saveSession;

  static const _uuid = Uuid();
  StreamSubscription<String>? _streamSub;
  String? _currentCancelKey;

  ChatBloc({
    required StreamChatResponseUsecase streamChatResponse,
    required GenerateTitleUsecase generateTitle,
    required SaveSessionUsecase saveSession,
  })  : _streamChatResponse = streamChatResponse,
        _generateTitle = generateTitle,
        _saveSession = saveSession,
        super(const ChatState()) {
    on<ChatSessionLoaded>(_onSessionLoaded);
    on<ChatNewSession>(_onNewSession);
    on<ChatMessageSent>(_onMessageSent);
    on<ChatStreamChunkReceived>(_onStreamChunk);
    on<ChatStreamCompleted>(_onStreamCompleted);
    on<ChatStreamError>(_onStreamError);
    on<ChatStopRequested>(_onStopRequested);
    on<ChatTitleUpdated>(_onTitleUpdated);
  }

  void _onSessionLoaded(ChatSessionLoaded event, Emitter<ChatState> emit) {
    emit(ChatState(session: event.session));
  }

  void _onNewSession(ChatNewSession event, Emitter<ChatState> emit) {
    final now = DateTime.now();
    final session = Session(
      id: _uuid.v4(),
      messages: const [],
      createdAt: now,
      updatedAt: now,
    );
    emit(ChatState(session: session));
  }

  Future<void> _onMessageSent(
    ChatMessageSent event,
    Emitter<ChatState> emit,
  ) async {
    if (state.session == null) {
      add(const ChatNewSession());
      await Future.delayed(Duration.zero);
    }

    final userMsg = Message(
      id: _uuid.v4(),
      role: MessageRole.user,
      content: event.text.trim(),
      timestamp: DateTime.now(),
    );

    final aiMsg = Message(
      id: _uuid.v4(),
      role: MessageRole.assistant,
      content: '',
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    final updatedMessages = [...state.messages, userMsg, aiMsg];
    final updatedSession = state.session!.copyWith(
      messages: updatedMessages,
      updatedAt: DateTime.now(),
    );

    emit(state.copyWith(
      session: updatedSession,
      status: ChatStatus.streaming,
    ));

    _currentCancelKey = _uuid.v4();
    final cancelKey = _currentCancelKey!;

    final historyMessages = updatedMessages
        .where((m) => !m.isStreaming)
        .toList();

    _streamSub = _streamChatResponse(
      messages: historyMessages,
      cancelKey: cancelKey,
    ).listen(
      (chunk) => add(ChatStreamChunkReceived(chunk)),
      onDone: () => add(const ChatStreamCompleted()),
      onError: (Object error) {
        if (error is CancelledFailure) {
          add(const ChatStreamError('cancelled', cancelled: true));
        } else {
          final msg = error is Failure ? error.message : error.toString();
          add(ChatStreamError(msg));
        }
      },
      cancelOnError: true,
    );
  }

  void _onStreamChunk(ChatStreamChunkReceived event, Emitter<ChatState> emit) {
    if (state.session == null) return;

    final messages = List<Message>.from(state.messages);
    final lastIndex = messages.length - 1;

    if (lastIndex >= 0 && messages[lastIndex].role == MessageRole.assistant) {
      messages[lastIndex] = messages[lastIndex].copyWith(
        content: messages[lastIndex].content + event.chunk,
      );
    }

    emit(state.copyWith(
      session: state.session!.copyWith(
        messages: messages,
        updatedAt: DateTime.now(),
      ),
    ));
  }

  Future<void> _onStreamCompleted(
    ChatStreamCompleted event,
    Emitter<ChatState> emit,
  ) async {
    if (state.session == null) return;

    final messages = List<Message>.from(state.messages);
    final lastIndex = messages.length - 1;

    if (lastIndex >= 0 && messages[lastIndex].isStreaming) {
      messages[lastIndex] = messages[lastIndex].copyWith(isStreaming: false);
    }

    final completedSession = state.session!.copyWith(
      messages: messages,
      updatedAt: DateTime.now(),
    );

    emit(state.copyWith(
      session: completedSession,
      status: ChatStatus.idle,
    ));

    await _saveSession(completedSession);

    if (!completedSession.hasTitle && messages.length >= 2) {
      _generateTitleAsync(completedSession);
    }
  }

  void _generateTitleAsync(Session session) async {
    try {
      final title = await _generateTitle(session.messages);
      if (title.isNotEmpty) {
        add(ChatTitleUpdated(title));
      }
    } catch (_) {}
  }

  Future<void> _onStreamError(
    ChatStreamError event,
    Emitter<ChatState> emit,
  ) async {
    if (state.session == null) return;

    final messages = List<Message>.from(state.messages);
    final lastIndex = messages.length - 1;

    if (lastIndex >= 0 && messages[lastIndex].isStreaming) {
      if (event.cancelled && messages[lastIndex].content.isEmpty) {
        messages.removeAt(lastIndex);
      } else {
        messages[lastIndex] = messages[lastIndex].copyWith(isStreaming: false);
      }
    }

    final updatedSession = state.session!.copyWith(
      messages: messages,
      updatedAt: DateTime.now(),
    );

    emit(state.copyWith(
      session: updatedSession,
      status: ChatStatus.idle,
    ));

    if (messages.isNotEmpty) {
      await _saveSession(updatedSession);
    }
  }

  void _onStopRequested(ChatStopRequested event, Emitter<ChatState> emit) {
    _streamSub?.cancel();
    _streamSub = null;
    add(const ChatStreamError('cancelled', cancelled: true));
  }

  Future<void> _onTitleUpdated(
    ChatTitleUpdated event,
    Emitter<ChatState> emit,
  ) async {
    if (state.session == null) return;

    final updatedSession = state.session!.copyWith(title: event.title);
    emit(state.copyWith(session: updatedSession));
    await _saveSession(updatedSession);
  }

  @override
  Future<void> close() {
    _streamSub?.cancel();
    return super.close();
  }
}
