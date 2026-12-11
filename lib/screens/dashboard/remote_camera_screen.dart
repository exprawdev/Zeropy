
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../models/device_model.dart';
import '../../services/remote_camera_service.dart';

class RemoteCameraScreen extends StatefulWidget {
  const RemoteCameraScreen({
    super.key,
    required this.devices,
  });

  final List<DeviceModel> devices;

  @override
  State<RemoteCameraScreen> createState() => _RemoteCameraScreenState();
}

class _RemoteCameraScreenState extends State<RemoteCameraScreen> {
  static const Color background = Color(0xFF020D25);
  static const Color panel = Color(0xFF071C3D);
  static const Color blue = Color(0xFF087BFF);
  static const Color cyan = Color(0xFF00D9FF);

  final RemoteCameraService _service = RemoteCameraService();
  final RTCVideoRenderer _renderer = RTCVideoRenderer();

  DeviceModel? _selectedDevice;

  String _status = 'Pilih perangkat Zerocy.';
  bool _rendererReady = false;
  bool _starting = false;
  bool _active = false;
  bool _speakerEnabled = true;
  bool _switchingCamera = false;

  @override
  void initState() {
    super.initState();

    if (widget.devices.isNotEmpty) {
      _selectedDevice = widget.devices.first;
    }

    _initializeRenderer();
  }

  Future<void> _initializeRenderer() async {
    try {
      await _renderer.initialize();

      if (!mounted) return;

      setState(() {
        _rendererReady = true;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _status = 'Gagal menyiapkan pemutar video: $error';
      });
    }
  }

  Future<void> _startCamera() async {
    final device = _selectedDevice;

    if (device == null) {
      _showMessage('Pilih perangkat Zerocy terlebih dahulu.');
      return;
    }

    if (!_rendererReady) {
      _showMessage('Pemutar video belum siap.');
      return;
    }

    if (_starting || _active) return;

    setState(() {
      _starting = true;
      _status = 'Meminta izin sesi Remote Camera...';
    });

    try {
      await _service.start(
        childId: device.id,
        renderer: _renderer,
        onStatus: (message) {
          if (!mounted) return;

          setState(() {
            _status = message;

            if (message.contains('diterima') ||
                message.contains('Terhubung')) {
              _active = true;
            }
          });
        },
        onError: (message) {
          if (!mounted) return;

          setState(() {
            _status = message;
          });

          _showMessage(message);
        },
      );

      if (!mounted) return;

      setState(() {
        _active = true;
        _status = 'Permintaan terkirim. Menunggu video Zerocy...';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _active = false;
        _status = 'Gagal memulai sesi Remote Camera.';
      });

      _showMessage('Remote Camera gagal: $error');
    } finally {
      if (mounted) {
        setState(() {
          _starting = false;
        });
      }
    }
  }

  Future<void> _switchCamera() async {
    if (!_active || _switchingCamera) return;

    setState(() {
      _switchingCamera = true;
    });

    try {
      await _service.switchCamera();

      if (!mounted) return;

      _showMessage('Perintah ganti kamera dikirim.');
    } catch (error) {
      if (!mounted) return;

      _showMessage('Gagal mengganti kamera: $error');
    } finally {
      if (mounted) {
        setState(() {
          _switchingCamera = false;
        });
      }
    }
  }

  Future<void> _toggleSpeaker() async {
    final nextValue = !_speakerEnabled;

    try {
      await Helper.setSpeakerphoneOn(nextValue);

      if (!mounted) return;

      setState(() {
        _speakerEnabled = nextValue;
      });
    } catch (error) {
      if (!mounted) return;

      _showMessage('Pengaturan speaker gagal: $error');
    }
  }

  Future<void> _endSession() async {
    if (!_active && !_starting) return;

    setState(() {
      _status = 'Mengakhiri sesi...';
      _starting = false;
    });

    try {
      await _service.stop();
      _renderer.srcObject = null;

      if (!mounted) return;

      setState(() {
        _active = false;
        _status = 'Sesi Remote Camera telah berakhir.';
      });
    } catch (error) {
      if (!mounted) return;

      _showMessage('Gagal mengakhiri sesi: $error');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF12345B),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_service.stop());
    _renderer.srcObject = null;
    _renderer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF03132F),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Remote Camera',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: _buildStatusIndicator(),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDeviceSelector(),
              const SizedBox(height: 18),
              _buildVideoPreview(),
              const SizedBox(height: 16),
              _buildConnectionStatus(),
              const SizedBox(height: 18),
              _buildControls(),
              const SizedBox(height: 20),
              _buildPrivacyNotice(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
    final Color color = _active
        ? const Color(0xFF35E66B)
        : _starting
            ? const Color(0xFFFFB74D)
            : const Color(0xFF8CA6C8);

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          _active
              ? 'ACTIVE'
              : _starting
                  ? 'WAITING'
                  : 'IDLE',
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceSelector() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: blue.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.devices_rounded,
                color: cyan,
              ),
              SizedBox(width: 9),
              Text(
                'Pilih Perangkat',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (widget.devices.isEmpty)
            const Text(
              'Belum ada perangkat Zerocy yang terhubung.',
              style: TextStyle(
                color: Color(0xFFBBD7F5),
              ),
            )
          else
            DropdownButtonFormField<DeviceModel>(
              value: _selectedDevice,
              isExpanded: true,
              dropdownColor: const Color(0xFF0A2549),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFF0A2549),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: const BorderSide(
                    color: Color(0xFF31577F),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: const BorderSide(
                    color: Color(0xFF31577F),
                  ),
                ),
              ),
              iconEnabledColor: cyan,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
              items: widget.devices.map((device) {
                return DropdownMenuItem<DeviceModel>(
                  value: device,
                  child: Text(
                    device.deviceName,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: _active || _starting
                  ? null
                  : (device) {
                      setState(() {
                        _selectedDevice = device;
                      });
                    },
            ),
        ],
      ),
    );
  }

  Widget _buildVideoPreview() {
    return Container(
      width: double.infinity,

      // Ukuran preview diperbesar dan menyesuaikan tinggi layar HP.
      height: MediaQuery.sizeOf(context).height * 0.55,

      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF010611),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: cyan.withValues(alpha: 0.65),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: blue.withValues(alpha: 0.15),
            blurRadius: 20,
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_rendererReady && _renderer.srcObject != null)
            RTCVideoView(
              _renderer,
              mirror: false,
              objectFit:
                  RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
            )
          else
            _buildVideoPlaceholder(),
          Positioned(
            top: 13,
            left: 13,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: _active
                        ? const Color(0xFF35E66B)
                        : Colors.orangeAccent,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    _active ? 'LIVE STREAM' : 'CAMERA PREVIEW',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_active)
            Positioned(
              right: 13,
              top: 13,
              child: IconButton(
                onPressed: _toggleSpeaker,
                style: IconButton.styleFrom(
                  backgroundColor:
                      Colors.black.withValues(alpha: 0.65),
                ),
                icon: Icon(
                  _speakerEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: blue.withValues(alpha: 0.13),
            border: Border.all(
              color: cyan.withValues(alpha: 0.55),
              width: 1.5,
            ),
          ),
          child: const Icon(
            Icons.videocam_rounded,
            color: cyan,
            size: 45,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Remote Camera',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Text(
            _starting
                ? 'Menunggu Zerocy menerima permintaan...'
                : 'Tekan tombol mulai untuk meminta sesi kamera.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF91AFCF),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ),
        if (_starting) ...[
          const SizedBox(height: 20),
          const SizedBox(
            width: 25,
            height: 25,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: cyan,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildConnectionStatus() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF23466F),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _active
                ? Icons.check_circle_rounded
                : Icons.info_outline_rounded,
            color: _active ? const Color(0xFF35E66B) : cyan,
            size: 23,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Koneksi',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _status,
                  style: const TextStyle(
                    color: Color(0xFFBBD7F5),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'KONTROL KAMERA',
          style: TextStyle(
            color: Color(0xFF9BBBE4),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _controlButton(
                icon: Icons.flip_camera_android_rounded,
                label: 'Ganti Kamera',
                color: const Color(0xFF087BFF),
                onPressed: _active && !_switchingCamera
                    ? _switchCamera
                    : null,
                loading: _switchingCamera,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: _controlButton(
                icon: _speakerEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                label: _speakerEnabled ? 'Speaker ON' : 'Speaker OFF',
                color: const Color(0xFF008F83),
                onPressed: _active ? _toggleSpeaker : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (!_active)
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _starting ||
                      !_rendererReady ||
                      _selectedDevice == null
                  ? null
                  : _startCamera,
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                    const Color(0xFF29466D),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: _starting
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.videocam_rounded),
              label: Text(
                _starting
                    ? 'Menghubungkan...'
                    : 'Mulai Remote Camera',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
        else
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _endSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB52C45),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.stop_circle_rounded),
              label: const Text(
                'Akhiri Sesi',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _controlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
    bool loading = false,
  }) {
    return SizedBox(
      height: 55,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: color.withValues(alpha: 0.12),
          side: BorderSide(
            color: onPressed == null
                ? const Color(0xFF29466D)
                : color,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(
                width: 17,
                height: 17,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              Icon(icon, size: 21),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF102541),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF38516E),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.shield_outlined,
            color: cyan,
            size: 22,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Kamera hanya berjalan setelah sesi diminta dan '
              'diterima oleh perangkat Zerocy. Akhiri sesi setelah '
              'selesai digunakan.',
              style: TextStyle(
                color: Color(0xFFBBD7F5),
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
