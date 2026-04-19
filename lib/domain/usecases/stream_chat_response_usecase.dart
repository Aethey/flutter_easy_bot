import '../entities/message.dart';
import '../repositories/chat_repository.dart';

class StreamChatResponseUsecase {
  final ChatRepository _repository;

  StreamChatResponseUsecase(this._repository);

  Stream<String> call({
    required List<Message> messages,
    required String cancelKey,
  }) {
    return _repository.streamResponse(
      messages: messages,
      cancelKey: cancelKey,
    );
  }
}
