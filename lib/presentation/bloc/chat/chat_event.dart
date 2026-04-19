import 'package:equatable/equatable.dart';

import '../../../domain/entities/session.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatSessionLoaded extends ChatEvent {
  final Session session;
  const ChatSessionLoaded(this.session);

  @override
  List<Object?> get props => [session];
}

class ChatNewSession extends ChatEvent {
  const ChatNewSession();
}

class ChatMessageSent extends ChatEvent {
  final String text;
  const ChatMessageSent(this.text);

  @override
  List<Object?> get props => [text];
}

class ChatStreamChunkReceived extends ChatEvent {
  final String chunk;
  const ChatStreamChunkReceived(this.chunk);

  @override
  List<Object?> get props => [chunk];
}

class ChatStreamCompleted extends ChatEvent {
  const ChatStreamCompleted();
}

class ChatStreamError extends ChatEvent {
  final String error;
  final bool cancelled;
  const ChatStreamError(this.error, {this.cancelled = false});

  @override
  List<Object?> get props => [error, cancelled];
}

class ChatStopRequested extends ChatEvent {
  const ChatStopRequested();
}

class ChatTitleUpdated extends ChatEvent {
  final String title;
  const ChatTitleUpdated(this.title);

  @override
  List<Object?> get props => [title];
}
