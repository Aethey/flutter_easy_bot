import 'dart:convert';

import '../../domain/entities/session.dart';
import 'message_model.dart';

class SessionModel extends Session {
  const SessionModel({
    required super.id,
    super.title,
    required super.messages,
    required super.createdAt,
    required super.updatedAt,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final messagesJson = json['messages'] as List<dynamic>;
    return SessionModel(
      id: json['id'] as String,
      title: json['title'] as String?,
      messages: messagesJson
          .map((m) => MessageModel.fromJson(m as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'messages': messages
            .map((m) => MessageModel.fromEntity(m).toJson())
            .toList(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  String toJsonString() => jsonEncode(toJson());

  factory SessionModel.fromEntity(Session session) {
    return SessionModel(
      id: session.id,
      title: session.title,
      messages: session.messages,
      createdAt: session.createdAt,
      updatedAt: session.updatedAt,
    );
  }
}
