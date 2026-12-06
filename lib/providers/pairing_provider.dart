
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/pairing_model.dart';

class PairingState {
  const PairingState({
    this.pairingCode,
    this.requests = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final PairingModel? pairingCode;
  final List<PairingRequestModel> requests;
  final bool isLoading;
  final String? errorMessage;

  int get pendingCount {
    return requests
        .where((request) =>
            request.status == PairingStatus.pending)
        .length;
  }

  PairingState copyWith({
    PairingModel? pairingCode,
    List<PairingRequestModel>? requests,
    bool? isLoading,
    String? errorMessage,
    bool clearPairingCode = false,
    bool clearError = false,
  }) {
    return PairingState(
      pairingCode: clearPairingCode
          ? null
          : pairingCode ?? this.pairingCode,
      requests: requests ?? this.requests,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}

final pairingProvider =
    NotifierProvider<PairingNotifier, PairingState>(
  PairingNotifier.new,
);

class PairingNotifier extends Notifier<PairingState> {
  @override
  PairingState build() {
    return const PairingState();
  }

  void setLoading() {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );
  }

  void setPairingCode(PairingModel pairingCode) {
    state = state.copyWith(
      pairingCode: pairingCode,
      isLoading: false,
      clearError: true,
    );
  }

  void setRequests(List<PairingRequestModel> requests) {
    state = state.copyWith(
      requests: List.unmodifiable(requests),
      isLoading: false,
      clearError: true,
    );
  }

  void addRequest(PairingRequestModel request) {
    final exists = state.requests.any(
      (item) => item.id == request.id,
    );

    if (exists) return;

    state = state.copyWith(
      requests: List.unmodifiable([
        request,
        ...state.requests,
      ]),
    );
  }

  void updateRequest(PairingRequestModel updatedRequest) {
    final index = state.requests.indexWhere(
      (request) => request.id == updatedRequest.id,
    );

    if (index == -1) return;

    final updatedRequests = [...state.requests];
    updatedRequests[index] = updatedRequest;

    state = state.copyWith(
      requests: List.unmodifiable(updatedRequests),
    );
  }

  void disablePairingCode() {
    state = state.copyWith(
      clearPairingCode: true,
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
    state = const PairingState();
  }
}
