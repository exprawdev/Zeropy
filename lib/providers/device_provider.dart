
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/device_model.dart';

class DeviceState {
  const DeviceState({
    this.devices = const [],
    this.selectedDeviceId,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<DeviceModel> devices;
  final String? selectedDeviceId;
  final bool isLoading;
  final String? errorMessage;

  DeviceModel? get selectedDevice {
    for (final device in devices) {
      if (device.id == selectedDeviceId) {
        return device;
      }
    }
    return null;
  }

  int get connectedCount {
    return devices
        .where((device) => device.status == DeviceStatus.online)
        .length;
  }

  DeviceState copyWith({
    List<DeviceModel>? devices,
    String? selectedDeviceId,
    bool? isLoading,
    String? errorMessage,
    bool clearSelection = false,
    bool clearError = false,
  }) {
    return DeviceState(
      devices: devices ?? this.devices,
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

final deviceProvider =
    NotifierProvider<DeviceNotifier, DeviceState>(
  DeviceNotifier.new,
);

class DeviceNotifier extends Notifier<DeviceState> {
  @override
  DeviceState build() {
    return const DeviceState();
  }

  void setLoading() {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );
  }

  void setDevices(List<DeviceModel> devices) {
    final selectedId = devices.any(
      (device) => device.id == state.selectedDeviceId,
    )
        ? state.selectedDeviceId
        : null;

    state = state.copyWith(
      devices: List.unmodifiable(devices),
      selectedDeviceId: selectedId,
      isLoading: false,
      clearError: true,
    );
  }

  void selectDevice(String deviceId) {
    final exists = state.devices.any(
      (device) => device.id == deviceId,
    );

    if (!exists) return;

    state = state.copyWith(
      selectedDeviceId: deviceId,
      clearError: true,
    );
  }

  void updateDevice(DeviceModel updatedDevice) {
    final index = state.devices.indexWhere(
      (device) => device.id == updatedDevice.id,
    );

    if (index == -1) return;

    final updatedDevices = [...state.devices];
    updatedDevices[index] = updatedDevice;

    state = state.copyWith(
      devices: List.unmodifiable(updatedDevices),
    );
  }

  void removeDevice(String deviceId) {
    final updatedDevices = state.devices
        .where((device) => device.id != deviceId)
        .toList();

    state = state.copyWith(
      devices: List.unmodifiable(updatedDevices),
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
    state = const DeviceState();
  }
}
