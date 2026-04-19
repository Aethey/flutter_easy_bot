import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/failures.dart';
import '../../models/session_model.dart';

abstract class SessionLocalDatasource {
  Future<List<SessionModel>> getSessions();
  Future<void> saveSession(SessionModel session);
  Future<void> deleteSession(String sessionId);
}

class SessionLocalDatasourceImpl implements SessionLocalDatasource {
  static const String _sessionsKey = 'bot_sessions';
  final SharedPreferences _prefs;

  SessionLocalDatasourceImpl(this._prefs);

  @override
  Future<List<SessionModel>> getSessions() async {
    try {
      final jsonString = _prefs.getString(_sessionsKey);
      if (jsonString == null) return [];

      final list = jsonDecode(jsonString) as List<dynamic>;
      return list
          .map((e) => SessionModel.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (e) {
      throw StorageFailure('Failed to load sessions: $e');
    }
  }

  @override
  Future<void> saveSession(SessionModel session) async {
    try {
      final sessions = await getSessions();
      final index = sessions.indexWhere((s) => s.id == session.id);
      if (index >= 0) {
        sessions[index] = session;
      } else {
        sessions.add(session);
      }
      sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      final json = sessions.map((s) => s.toJson()).toList();
      await _prefs.setString(_sessionsKey, jsonEncode(json));
    } catch (e) {
      throw StorageFailure('Failed to save session: $e');
    }
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    try {
      final sessions = await getSessions();
      sessions.removeWhere((s) => s.id == sessionId);
      final json = sessions.map((s) => s.toJson()).toList();
      await _prefs.setString(_sessionsKey, jsonEncode(json));
    } catch (e) {
      throw StorageFailure('Failed to delete session: $e');
    }
  }
}
