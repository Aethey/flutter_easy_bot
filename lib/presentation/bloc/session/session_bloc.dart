import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/delete_session_usecase.dart';
import '../../../domain/usecases/get_sessions_usecase.dart';
import '../../../domain/usecases/save_session_usecase.dart';
import 'session_event.dart';
import 'session_state.dart';

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  final GetSessionsUsecase _getSessions;
  // ignore: unused_field
  final SaveSessionUsecase _saveSession;
  final DeleteSessionUsecase _deleteSession;

  SessionBloc({
    required GetSessionsUsecase getSessions,
    required SaveSessionUsecase saveSession,
    required DeleteSessionUsecase deleteSession,
  })  : _getSessions = getSessions,
        _saveSession = saveSession,
        _deleteSession = deleteSession,
        super(const SessionState()) {
    on<SessionLoadRequested>(_onLoad);
    on<SessionDeleteRequested>(_onDelete);
    on<SessionRefreshRequested>(_onRefresh);
  }

  Future<void> _onLoad(
    SessionLoadRequested event,
    Emitter<SessionState> emit,
  ) async {
    emit(state.copyWith(status: SessionStatus.loading));
    try {
      final sessions = await _getSessions();
      emit(state.copyWith(sessions: sessions, status: SessionStatus.loaded));
    } catch (e) {
      emit(state.copyWith(
        status: SessionStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDelete(
    SessionDeleteRequested event,
    Emitter<SessionState> emit,
  ) async {
    try {
      await _deleteSession(event.sessionId);
      final sessions = await _getSessions();
      emit(state.copyWith(sessions: sessions));
    } catch (_) {}
  }

  Future<void> _onRefresh(
    SessionRefreshRequested event,
    Emitter<SessionState> emit,
  ) async {
    try {
      final sessions = await _getSessions();
      emit(state.copyWith(sessions: sessions, status: SessionStatus.loaded));
    } catch (_) {}
  }
}
