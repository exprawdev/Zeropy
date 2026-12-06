
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/location_model.dart';

class LocationState {
  const LocationState({
    this.locations = const [],
    this.selectedDeviceId,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<LocationModel> locations;
  final String? selectedDeviceId;
  final bool isLoading;
  final String? errorMessage;

  LocationModel? get selectedLocation {
    for (final location in locations) {
      if (location.deviceId == selectedDeviceId) {
        return location;
      }
    }
    return null;
  }

  LocationState copyWith({
    List<LocationModel>? locations,
    String? selectedDeviceId,
    bool? isLoading,
    String? errorMessage,
    bool clearSelection = false,
    bool clearError = false,
  }) {
    return LocationState(
      locations: locations ?? this.locations,
      selectedDeviceId: clearSelection
          ? null
          : selectedDeviceId ?? this.selectedDeviceId,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}

final locationProvider =
    NotifierProvider<LocationNotifier, LocationState>(
  LocationNotifier.new,
);

class LocationNotifier extends Notifier<LocationState> {
  @override
  LocationState build() {
    return const LocationState();
  }

  void setLoading() {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );
  }

  void setLocations(List<LocationModel> locations) {
    final validLocations = locations
        .where((location) => location.hasValidCoordinates)
        .toList();

    final selectedId = validLocations.any(
      (location) => location.deviceId == state.selectedDeviceId,
    )
        ? state.selectedDeviceId
        : null;

    state = state.copyWith(
      locations: List.unmodifiable(validLocations),
      selectedDeviceId: selectedId,
      isLoading: false,
      clearError: true,
    );
  }

  void updateLocation(LocationModel location) {
    if (!location.hasValidCoordinates) return;

    final updatedLocations = [...state.locations];

    final index = updatedLocations.indexWhere(
      (item) => item.deviceId == location.deviceId,
    );

    if (index == -1) {
      updatedLocations.add(location);
    } else {
      updatedLocations[index] = location;
    }

    state = state.copyWith(
      locations: List.unmodifiable(updatedLocations),
    );
  }

  void selectDevice(String deviceId) {
    final exists = state.locations.any(
      (location) => location.deviceId == deviceId,
    );

    if (!exists) return;

    state = state.copyWith(
      selectedDeviceId: deviceId,
      clearError: true,
    );
  }

  void removeLocation(String deviceId) {
    final updatedLocations = state.locations
        .where((location) => location.deviceId != deviceId)
        .toList();

    state = state.copyWith(
      locations: List.unmodifiable(updatedLocations),
      clearSelection: state.selectedDeviceId == deviceId,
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
    state = const LocationState();
  }
}
