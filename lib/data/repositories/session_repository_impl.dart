import '../../domain/entities/session.dart';
import '../../domain/repositories/session_repository.dart';
import '../datasources/local/session_local_datasource.dart';
import '../models/session_model.dart';

class SessionRepositoryImpl implements SessionRepository {
  final SessionLocalDatasource _datasource;

  SessionRepositoryImpl(this._datasource);

  @override
  Future<List<Session>> getSessions() => _datasource.getSessions();

  @override
  Future<void> saveSession(Session session) =>
      _datasource.saveSession(SessionModel.fromEntity(session));

  @override
  Future<void> deleteSession(String sessionId) =>
      _datasource.deleteSession(sessionId);
}
