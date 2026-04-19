import '../repositories/session_repository.dart';

class DeleteSessionUsecase {
  final SessionRepository _repository;

  DeleteSessionUsecase(this._repository);

  Future<void> call(String sessionId) => _repository.deleteSession(sessionId);
}
