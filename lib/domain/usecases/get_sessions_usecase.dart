import '../entities/session.dart';
import '../repositories/session_repository.dart';

class GetSessionsUsecase {
  final SessionRepository _repository;

  GetSessionsUsecase(this._repository);

  Future<List<Session>> call() => _repository.getSessions();
}
