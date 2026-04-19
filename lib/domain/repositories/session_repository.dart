import '../entities/session.dart';

abstract class SessionRepository {
  Future<List<Session>> getSessions();
  Future<void> saveSession(Session session);
  Future<void> deleteSession(String sessionId);
}
