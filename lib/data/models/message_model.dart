import '../../domain/entities/message.dart';

class MessageModel extends Message {
  const MessageModel({
    required super.id,
    required super.role,
    required super.content,
    required super.timestamp,
    super.isStreaming,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      role: json['role'] == 'user' ? MessageRole.user : MessageRole.assistant,
      content: json['content'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role == MessageRole.user ? 'user' : 'assistant',
        'content': content,
        'timestamp': timestamp.toIso8601String(),
      };

  Map<String, dynamic> toApiFormat() => {
        'role': role == MessageRole.user ? 'user' : 'assistant',
        'content': content,
      };

  factory MessageModel.fromEntity(Message message) {
    return MessageModel(
      id: message.id,
      role: message.role,
      content: message.content,
      timestamp: message.timestamp,
      isStreaming: message.isStreaming,
    );
  }
}
