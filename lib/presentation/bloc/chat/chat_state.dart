import 'package:equatable/equatable.dart';

import '../../../domain/entities/message.dart';
import '../../../domain/entities/session.dart';

enum ChatStatus { idle, streaming, error }

class ChatState extends Equatable {
  final Session? session;
  final ChatStatus status;
  final String? errorMessage;

  const ChatState({
    this.session,
    this.status = ChatStatus.idle,
    this.errorMessage,
  });

  bool get isStreaming => status == ChatStatus.streaming;
  bool get hasMessages => session != null && session!.messages.isNotEmpty;

  List<Message> get messages => session?.messages ?? [];

  ChatState copyWith({
    Session? session,
    ChatStatus? status,
    String? errorMessage,
  }) {
    return ChatState(
      session: session ?? this.session,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [session, status, errorMessage];
}
