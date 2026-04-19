import '../entities/session.dart';
import '../repositories/session_repository.dart';

class SaveSessionUsecase {
  final SessionRepository _repository;

  SaveSessionUsecase(this._repository);

  Future<void> call(Session session) => _repository.saveSession(session);
}
