import 'package:equatable/equatable.dart';

abstract class SessionEvent extends Equatable {
  const SessionEvent();

  @override
  List<Object?> get props => [];
}

class SessionLoadRequested extends SessionEvent {
  const SessionLoadRequested();
}

class SessionSaveRequested extends SessionEvent {
  final String sessionId;
  const SessionSaveRequested(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class SessionDeleteRequested extends SessionEvent {
  final String sessionId;
  const SessionDeleteRequested(this.sessionId);

  @override
  List<Object?> get props => [sessionId];
}

class SessionRefreshRequested extends SessionEvent {
  const SessionRefreshRequested();
}
