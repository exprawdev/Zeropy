
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../models/device_model.dart';
import '../../services/location_service.dart';
import '../../services/parent_api_service.dart';

class ParentLiveMap extends StatefulWidget {
  const ParentLiveMap({super.key});

  @override
  State<ParentLiveMap> createState() => _ParentLiveMapState();
}

class _ParentLiveMapState extends State<ParentLiveMap> {
  static const Color blueColor = Color(0xFF087BFF);
  static const Color cyanColor = Color(0xFF00D9FF);
  static const Color childColor = Color(0xFF20C875);
  static const Color offlineColor = Color(0xFFFF6474);

  final LocationService _locationService = LocationService();
  final ParentApiService _parentApi = ParentApiService();
  final MapController _mapController = MapController();

  StreamSubscription<Position>? _subscription;
  Timer? _childRefreshTimer;

  Position? _position;
  List<DeviceModel> _children = [];

  bool _mapReady = false;
  bool _loading = true;
  bool _hasLocationError = false;
  bool _loadingChildren = true;
  bool _childrenRequestInFlight = false;

  @override
  void initState() {
    super.initState();

    _startLocation();
    _loadChildren();

    _childRefreshTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => _loadChildren(),
    );
  }

  Future<void> _loadChildren() async {
    if (_childrenRequestInFlight) return;

    _childrenRequestInFlight = true;

    try {
      final devices = await _parentApi.getChildren();

      if (!mounted) return;

      setState(() {
        _children = devices;
        _loadingChildren = false;
      });
    } catch (error) {
      debugPrint('Zeropy child refresh error: $error');

      if (!mounted) return;

      setState(() {
        _loadingChildren = false;
      });
    } finally {
      _childrenRequestInFlight = false;
    }
  }

  Future<void> _startLocation() async {
    await _subscription?.cancel();

    if (!mounted) return;

    setState(() {
      _loading = true;
      _hasLocationError = false;
    });

    try {
      _subscription = _locationService.watchLocation().listen(
        (Position position) {
          if (!mounted) return;

          setState(() {
            _position = position;
            _loading = false;
            _hasLocationError = false;
          });

          _moveToPosition(position);
        },
        onError: (Object error) {
          debugPrint('Parent GPS error: $error');

          if (!mounted) return;

          setState(() {
            _loading = false;
            _hasLocationError = true;
          });
        },
      );
    } catch (error) {
      debugPrint('Parent GPS startup error: $error');

      if (!mounted) return;

      setState(() {
        _loading = false;
        _hasLocationError = true;
      });
    }
  }

  Future<void> _refreshMap() async {
    await Future.wait([
      _loadChildren(),
      _startLocation(),
    ]);
  }

  bool _isChildOnline(DeviceModel device) {
    return device.status == DeviceStatus.online;
  }

  bool _canShowChildMarker(DeviceModel device) {
    return _isChildOnline(device) && device.hasLocation;
  }

  void _moveToPosition(Position position) {
    if (!_mapReady) return;

    _mapController.move(
      LatLng(position.latitude, position.longitude),
      16,
    );
  }

  void _moveToChild(DeviceModel device) {
    if (!_mapReady || !_canShowChildMarker(device)) return;

    _mapController.move(
      LatLng(
        device.latitude!,
        device.longitude!,
      ),
      16,
    );
  }

  void _onMapReady() {
    _mapReady = true;

    if (_position != null) {
      _moveToPosition(_position!);
    }
  }

  void _zoomIn() {
    if (!_mapReady) return;

    final camera = _mapController.camera;

    _mapController.move(
      camera.center,
      camera.zoom + 1,
    );
  }

  void _zoomOut() {
    if (!_mapReady) return;

    final camera = _mapController.camera;

    _mapController.move(
      camera.center,
      camera.zoom - 1,
    );
  }

  List<Marker> _buildChildMarkers() {
    final onlineChildren = _children
        .where(_canShowChildMarker)
        .toList();

    return onlineChildren.map((device) {
      return Marker(
        point: LatLng(
          device.latitude!,
          device.longitude!,
        ),
        width: 160,
        height: 90,
        child: GestureDetector(
          onTap: () => _moveToChild(device),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF073B2A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: childColor,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: childColor.withValues(alpha: 0.3),
                      blurRadius: 9,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.phone_android_rounded,
                      color: childColor,
                      size: 17,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        device.deviceName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: childColor.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: childColor,
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.person_pin_circle_rounded,
                  color: childColor,
                  size: 46,
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  @override
  void dispose() {
    _childRefreshTimer?.cancel();
    _subscription?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final point = _position == null
        ? null
        : LatLng(
            _position!.latitude,
            _position!.longitude,
          );

    final childMarkers = _buildChildMarkers();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 290,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: blueColor,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: blueColor.withValues(alpha: 0.25),
                blurRadius: 18,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter:
                        point ?? const LatLng(-2.5, 118.0),
                    initialZoom: point == null ? 4.5 : 16,
                    minZoom: 3,
                    maxZoom: 18,
                    onMapReady: _onMapReady,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.exprawdev.zeropy',
                    ),

                    if (point != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: point,
                            width: 70,
                            height: 70,
                            child: Container(
                              decoration: BoxDecoration(
                                color: blueColor.withValues(
                                  alpha: 0.16,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person_pin_circle_rounded,
                                color: blueColor,
                                size: 48,
                              ),
                            ),
                          ),
                        ],
                      ),

                    if (childMarkers.isNotEmpty)
                      MarkerLayer(
                        markers: childMarkers,
                      ),
                  ],
                ),

                Positioned(
                  top: 24,
                  left: 14,
                  child: _mapActionButton(
                    icon: Icons.person_pin_circle_rounded,
                    title: 'Parent Location',
                    onTap: () {
                      if (_position != null) {
                        _moveToPosition(_position!);
                      } else {
                        _startLocation();
                      }
                    },
                  ),
                ),

                Positioned(
                  top: 24,
                  right: 14,
                  child: _mapCircleButton(
                    icon: Icons.refresh_rounded,
                    onTap: _refreshMap,
                  ),
                ),

                Positioned(
                  right: 14,
                  bottom: 16,
                  child: Column(
                    children: [
                      _mapCircleButton(
                        icon: Icons.add,
                        onTap: _zoomIn,
                      ),
                      const SizedBox(height: 7),
                      _mapCircleButton(
                        icon: Icons.remove,
                        onTap: _zoomOut,
                      ),
                    ],
                  ),
                ),

                Positioned(
                  right: 12,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      '© OpenStreetMap',
                      style: TextStyle(
                        color: Colors.black87,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        _locationStatus(),

        const SizedBox(height: 8),

        _childLocationStatus(),
      ],
    );
  }

  Widget _locationStatus() {
    final bool active = _position != null &&
        !_hasLocationError;

    final String status;
    final String detail;
    final Color statusColor;

    if (_loading && _position == null) {
      status = 'PARENT LOCATION';
      detail = 'Getting GPS location...';
      statusColor = cyanColor;
    } else if (active) {
      status = 'PARENT LOCATION ACTIVE';
      detail =
          '${_position!.latitude.toStringAsFixed(6)}, '
          '${_position!.longitude.toStringAsFixed(6)}';
      statusColor = const Color(0xFF35E66B);
    } else {
      status = 'PARENT LOCATION';
      detail = 'Waiting for GPS signal';
      statusColor = cyanColor;
    }

    return _statusCard(
      icon: Icons.person_pin_circle_rounded,
      status: status,
      detail: detail,
      statusColor: statusColor,
      loading: _loading,
    );
  }

  Widget _childLocationStatus() {
    if (_children.isEmpty) {
      return _statusCard(
        icon: Icons.phone_android_rounded,
        status: 'CHILD LOCATION',
        detail: _loadingChildren
            ? 'Loading Child devices...'
            : 'No paired devices found',
        statusColor: cyanColor,
        loading: _loadingChildren,
      );
    }

    return Column(
      children: _children.map((device) {
        final online = _isChildOnline(device);
        final hasLiveLocation = _canShowChildMarker(device);

        final status = online
            ? 'CHILD: ${device.deviceName}'
            : 'CHILD OFFLINE: ${device.deviceName}';

        final detail = !online
            ? 'Offline • GPS marker hidden'
            : hasLiveLocation
                ? '${device.latitude!.toStringAsFixed(6)}, '
                    '${device.longitude!.toStringAsFixed(6)}'
                    '${device.batteryLevel == null ? '' : ' • ${device.batteryLevel}% battery'}'
                : 'Online • Waiting for GPS data';

        return Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: GestureDetector(
            onTap: hasLiveLocation
                ? () => _moveToChild(device)
                : null,
            child: _statusCard(
              icon: Icons.phone_android_rounded,
              status: status,
              detail: detail,
              statusColor: online
                  ? childColor
                  : offlineColor,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _statusCard({
    required IconData icon,
    required String status,
    required String detail,
    required Color statusColor,
    bool loading = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xE8172D4D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: statusColor,
            size: 30,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFBBD7F5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (loading)
            const SizedBox(
              width: 17,
              height: 17,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: cyanColor,
              ),
            ),
        ],
      ),
    );
  }

  Widget _mapActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 11,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: blueColor,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF08265A),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mapCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 43,
          height: 43,
          child: Icon(
            icon,
            color: const Color(0xFF08265A),
            size: 25,
          ),
        ),
      ),
    );
  }
}
