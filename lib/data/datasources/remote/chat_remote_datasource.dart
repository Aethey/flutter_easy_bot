import '../../../domain/entities/message.dart';

abstract class ChatRemoteDatasource {
  Stream<String> streamChatResponse({
    required List<Message> messages,
    required String cancelKey,
  });

  Future<String> generateTitle(List<Message> messages);
}
