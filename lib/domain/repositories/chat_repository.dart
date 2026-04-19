import '../entities/message.dart';

abstract class ChatRepository {
  Stream<String> streamResponse({
    required List<Message> messages,
    required String cancelKey,
  });

  Future<String> generateTitle(List<Message> messages);
}
