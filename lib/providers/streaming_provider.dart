
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/streaming_entity.dart';
import '../services/streaming_service.dart';

final streamingServiceProvider = Provider<StreamingService>((ref) {
  throw UnimplementedError(
    'StreamingService must be initialized in the application.',
  );
});

final streamingProvider =
    NotifierProvider<StreamingNotifier, StreamingState>(
  StreamingNotifier.new,
);

class StreamingState {
  const StreamingState({
    this.sessions = const [],
    this.selectedSessionId,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<StreamingEntity> sessions;
  final String? selectedSessionId;
  final bool isLoading;
  final String? errorMessage;

  StreamingEntity? get selectedSession {
    for (final session in sessions) {
      if (session.sessionId == selectedSessionId) {
        return session;
      }
    }
    return null;
  }

  List<StreamingEntity> get activeSessions {
    return sessions.where((session) => session.isActive).toList();
  }

  StreamingState copyWith({
    List<StreamingEntity>? sessions,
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

class StreamingNotifier extends Notifier<StreamingState> {
  late StreamingService _service;

  @override
  StreamingState build() {
    _service = ref.watch(streamingServiceProvider);
    return const StreamingState();
  }

  Future<void> loadActiveStreams() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final sessions = await _service.getActiveStreams();

      state = state.copyWith(
        sessions: sessions,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> startStreaming({
    required String deviceId,
    required StreamingProtocol protocol,
  }) async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final session = await _service.start(
        deviceId: deviceId,
        protocol: protocol,
      );

      final updatedSessions = [
        session,
        ...state.sessions.where(
          (item) => item.sessionId != session.sessionId,
        ),
      ];

      state = state.copyWith(
        sessions: updatedSessions,
        selectedSessionId: session.sessionId,
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  Future<void> stopStreaming(String sessionId) async {
    try {
      await _service.stop(sessionId);

      final updatedSessions = state.sessions
          .where((session) => session.sessionId != sessionId)
          .toList();

      state = state.copyWith(
        sessions: updatedSessions,
        clearSelection: state.selectedSessionId == sessionId,
      );
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  Future<void> reconnectStreaming(String sessionId) async {
    try {
      await _service.reconnect(sessionId);
      await loadActiveStreams();
    } catch (error) {
      state = state.copyWith(errorMessage: error.toString());
    }
  }

  void selectSession(String sessionId) {
    final exists = state.sessions.any(
      (session) => session.sessionId == sessionId,
    );

    if (!exists) return;

    state = state.copyWith(
      selectedSessionId: sessionId,
      clearError: true,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void reset() {
    state = const StreamingState();
  }
}
