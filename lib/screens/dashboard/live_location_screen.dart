
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../../services/location_service.dart';

class LiveLocationScreen extends StatefulWidget {
  const LiveLocationScreen({super.key});

  @override
  State<LiveLocationScreen> createState() =>
      _LiveLocationScreenState();
}

class _LiveLocationScreenState
    extends State<LiveLocationScreen> {
  final LocationService _locationService = LocationService();
  final MapController _mapController = MapController();

  StreamSubscription<Position>? _locationSubscription;

  Position? _position;
  String? _error;

  bool _loading = true;
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    _startLiveLocation();
  }

  Future<void> _startLiveLocation() async {
    try {
      await _locationSubscription?.cancel();

      _locationSubscription =
          _locationService.watchLocation().listen(
        (Position position) {
          if (!mounted) return;

          setState(() {
            _position = position;
            _error = null;
            _loading = false;
          });

          _moveToPosition(position);
        },
        onError: (Object error) {
          if (!mounted) return;

          setState(() {
            _error = error.toString();
            _loading = false;
          });
        },
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  void _moveToPosition(Position position) {
    if (!_mapReady) return;

    _mapController.move(
      LatLng(
        position.latitude,
        position.longitude,
      ),
      16,
    );
  }

  void _onMapReady() {
    _mapReady = true;

    final position = _position;

    if (position != null) {
      _moveToPosition(position);
    }
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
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

    return Scaffold(
      backgroundColor: const Color(0xFF020D25),
      appBar: AppBar(
        title: const Text('Live Location - Zeropy'),
        backgroundColor: const Color(0xFF03132F),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Refresh GPS',
            onPressed: _startLiveLocation,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter:
                        point ?? const LatLng(-2.5, 118.0),
                    initialZoom: point == null ? 4.5 : 16,
                    onMapReady: _onMapReady,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.exprawdev.zeropy',
                    ),
                    if (point != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: point,
                            width: 65,
                            height: 65,
                            child: const Icon(
                              Icons.my_location,
                              color: Colors.blue,
                              size: 42,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  right: 16,
                  top: 16,
                  child: FloatingActionButton.small(
                    heroTag: 'center_zeropy_location',
                    onPressed: () {
                      final position = _position;

                      if (position != null) {
                        _moveToPosition(position);
                      } else {
                        _startLiveLocation();
                      }
                    },
                    child: const Icon(Icons.my_location),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF071C3D),
            child: _buildLocationInformation(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationInformation() {
    if (_loading) {
      return const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF00D9FF),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Getting GPS location...',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    }

    if (_error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GPS LOCATION ERROR',
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _error!,
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _startLiveLocation,
            icon: const Icon(Icons.refresh),
            label: const Text('Try Again'),
          ),
        ],
      );
    }

    if (_position == null) {
      return const Text(
        'Waiting for GPS signal...',
        style: TextStyle(color: Colors.white),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(
              Icons.location_on,
              color: Color(0xFF35E66B),
              size: 25,
            ),
            SizedBox(width: 8),
            Text(
              'ZEROPY CURRENT LOCATION',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _informationRow(
          'Latitude',
          _position!.latitude.toStringAsFixed(7),
        ),
        _informationRow(
          'Longitude',
          _position!.longitude.toStringAsFixed(7),
        ),
        _informationRow(
          'Accuracy',
          '${_position!.accuracy.toStringAsFixed(1)} m',
        ),
        _informationRow(
          'Speed',
          '${(_position!.speed * 3.6).toStringAsFixed(1)} km/h',
        ),
        _informationRow(
          'Last GPS Update',
          TimeOfDay.fromDateTime(
            _position!.timestamp,
          ).format(context),
        ),
        const SizedBox(height: 10),
        const Text(
          'Live GPS is active while this screen is running.',
          style: TextStyle(
            color: Color(0xFF35E66B),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _informationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFFBBD7F5),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
