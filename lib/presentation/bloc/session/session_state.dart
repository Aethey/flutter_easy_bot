import 'package:equatable/equatable.dart';

import '../../../domain/entities/session.dart';

enum SessionStatus { initial, loading, loaded, error }

class SessionState extends Equatable {
  final List<Session> sessions;
  final SessionStatus status;
  final String? errorMessage;

  const SessionState({
    this.sessions = const [],
    this.status = SessionStatus.initial,
    this.errorMessage,
  });

  SessionState copyWith({
    List<Session>? sessions,
    SessionStatus? status,
    String? errorMessage,
  }) {
    return SessionState(
      sessions: sessions ?? this.sessions,
      status: status ?? this.status,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [sessions, status, errorMessage];
}
