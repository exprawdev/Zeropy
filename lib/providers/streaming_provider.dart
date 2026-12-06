
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/streaming_model.dart';

class StreamingState {
  const StreamingState({
    this.sessions = const [],
    this.selectedSessionId,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<StreamingModel> sessions;
  final String? selectedSessionId;
  final bool isLoading;
  final String? errorMessage;

  StreamingModel? get selectedSession {
    for (final session in sessions) {
      if (session.id == selectedSessionId) {
        return session;
      }
    }
    return null;
  }

  List<StreamingModel> get activeSessions {
    return sessions
        .where((session) => session.isActive)
        .toList();
  }

  StreamingState copyWith({
    List<StreamingModel>? sessions,
    String? selectedSessionId,
    bool? isLoading,
    String? errorMessage,
    bool clearSelection = false,
    bool clearError = false,
  }) {
    return StreamingState(
      sessions: sessions ?? this.sessions,
      selectedSessionId: clearSelection
          ? null
          : selectedSessionId ?? this.selectedSessionId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}

final streamingProvider =
    NotifierProvider<StreamingNotifier, StreamingState>(
  StreamingNotifier.new,
);

class StreamingNotifier extends Notifier<StreamingState> {
  @override
  StreamingState build() {
    return const StreamingState();
  }

  void setLoading() {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );
  }

  void setSessions(List<StreamingModel> sessions) {
    final selectedId = sessions.any(
      (session) => session.id == state.selectedSessionId,
    )
        ? state.selectedSessionId
        : null;

    state = state.copyWith(
      sessions: List.unmodifiable(sessions),
      selectedSessionId: selectedId,
      isLoading: false,
      clearError: true,
    );
  }

  void addSession(StreamingModel session) {
    final exists = state.sessions.any(
      (item) => item.id == session.id,
    );

    if (exists) return;

    state = state.copyWith(
      sessions: List.unmodifiable([
        session,
        ...state.sessions,
      ]),
    );
  }

  void updateSession(StreamingModel updatedSession) {
    final index = state.sessions.indexWhere(
      (session) => session.id == updatedSession.id,
    );

    if (index == -1) return;

    final updatedSessions = [...state.sessions];
    updatedSessions[index] = updatedSession;

    state = state.copyWith(
      sessions: List.unmodifiable(updatedSessions),
    );
  }

  void selectSession(String sessionId) {
    final exists = state.sessions.any(
      (session) => session.id == sessionId,
    );

    if (!exists) return;

    state = state.copyWith(
      selectedSessionId: sessionId,
      clearError: true,
    );
  }

  void removeSession(String sessionId) {
    final updatedSessions = state.sessions
        .where((session) => session.id != sessionId)
        .toList();

    state = state.copyWith(
      sessions: List.unmodifiable(updatedSessions),
      clearSelection: state.selectedSessionId == sessionId,
    );
  }

  void setError(String message) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: message,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void reset() {
    state = const StreamingState();
  }
}
