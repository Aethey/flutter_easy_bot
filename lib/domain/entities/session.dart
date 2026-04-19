import 'package:equatable/equatable.dart';

import 'message.dart';

class Session extends Equatable {
  final String id;
  final String? title;
  final List<Message> messages;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Session({
    required this.id,
    this.title,
    required this.messages,
    required this.createdAt,
    required this.updatedAt,
  });

  Session copyWith({
    String? title,
    List<Message>? messages,
    DateTime? updatedAt,
  }) {
    return Session(
      id: id,
      title: title ?? this.title,
      messages: messages ?? this.messages,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get hasTitle => title != null && title!.isNotEmpty;

  @override
  List<Object?> get props => [id, title, messages, createdAt, updatedAt];
}
