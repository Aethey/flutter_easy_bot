import '../entities/message.dart';
import '../repositories/chat_repository.dart';

class GenerateTitleUsecase {
  final ChatRepository _repository;

  GenerateTitleUsecase(this._repository);

  Future<String> call(List<Message> messages) {
    return _repository.generateTitle(messages);
  }
}
