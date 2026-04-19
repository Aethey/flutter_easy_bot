import '../../domain/entities/message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/remote/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDatasource _datasource;

  ChatRepositoryImpl(this._datasource);

  @override
  Stream<String> streamResponse({
    required List<Message> messages,
    required String cancelKey,
  }) {
    return _datasource.streamChatResponse(
      messages: messages,
      cancelKey: cancelKey,
    );
  }

  @override
  Future<String> generateTitle(List<Message> messages) {
    return _datasource.generateTitle(messages);
  }
}
