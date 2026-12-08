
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

  Position? _position;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      final position =
          await _locationService.getCurrentLocation();

      if (!mounted) return;

      setState(() {
        _position = position;
        _error = null;
        _loading = false;
      });

      _mapController.move(
        LatLng(position.latitude, position.longitude),
        16,
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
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
                    heroTag: 'refresh_location',
                    onPressed: _loadLocation,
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
            child: _loading
                ? const Text(
                    'Getting GPS location...',
                    style: TextStyle(color: Colors.white),
                  )
                : _error != null
                    ? Text(
                        _error!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                        ),
                      )
                    : Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ZEROPY CURRENT LOCATION',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Latitude: ${_position!.latitude}',
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Longitude: ${_position!.longitude}',
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Accuracy: ${_position!.accuracy.toStringAsFixed(1)} m',
                            style: const TextStyle(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}
