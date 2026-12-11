
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../app/app_config.dart';

class RemoteCameraService {
  RemoteCameraService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 20),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        );

  final Dio _dio;

  RTCPeerConnection? _peer;
  Timer? _pollTimer;

  String? _sessionId;

  int _lastSignalTimestamp = 0;

  final Set<String> _processedSignals = {};

  bool _closed = false;
  bool _polling = false;

  String? get sessionId => _sessionId;

  Future<String> _getToken() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('Akun Zeropy belum login.');
    }

    final token = await user.getIdToken(true);

    if (token == null || token.isEmpty) {
      throw StateError('Token autentikasi tidak tersedia.');
    }

    return token;
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? query,
  }) async {
    final token = await _getToken();

    final response = await _dio.request<dynamic>(
      path,
      data: data,
      queryParameters: query,
      options: Options(
        method: method,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),
    );

    if (response.data is! Map) {
      throw StateError('Respons server tidak valid.');
    }

    final result = Map<String, dynamic>.from(
      response.data as Map,
    );

    if (result['success'] != true) {
      throw StateError(
        result['message']?.toString() ??
            'Permintaan server gagal.',
      );
    }

    return result;
  }

  Future<String> start({
    required String childId,
    required RTCVideoRenderer renderer,
    required void Function(String) onStatus,
    required void Function(String) onError,
  }) async {
    if (childId.trim().isEmpty) {
      throw ArgumentError(
        'Perangkat Zerocy belum dipilih.',
      );
    }

    await stop(sendEnd: false);

    _closed = false;
    _lastSignalTimestamp = 0;
    _processedSignals.clear();

    onStatus('Mengirim permintaan ke Zerocy...');

    final result = await _request(
      'POST',
      '/api/parent/remote-camera/request',
      data: {
        'child_id': childId,
      },
    );

    final session = result['session'];

    if (session is! Map || session['id'] == null) {
      throw StateError(
        'ID sesi kamera tidak diterima.',
      );
    }

    _sessionId = session['id'].toString();

    final configuration = <String, dynamic>{
      'sdpSemantics': 'unified-plan',
      'iceServers': [
        {
          'urls': 'stun:stun.l.google.com:19302',
        },
      ],
    };

    _peer = await createPeerConnection(configuration);

    _peer!.onIceCandidate = (candidate) {
      if (candidate.candidate == null ||
          _sessionId == null ||
          _closed) {
        return;
      }

      unawaited(
        _sendSignal(
          'ice',
          {
            'candidate': candidate.candidate,
            'sdpMid': candidate.sdpMid,
            'sdpMLineIndex': candidate.sdpMLineIndex,
          },
        ),
      );
    };

    _peer!.onTrack = (event) {
      if (event.track.kind == 'audio') {
        event.track.enabled = true;
        onStatus('Audio Zerocy diterima.');
      }

      if (event.track.kind == 'video' &&
          event.streams.isNotEmpty) {
        renderer.srcObject = event.streams.first;
        onStatus('Video kamera Zerocy diterima.');
      }
    };

    _peer!.onConnectionState = (state) {
      if (_closed) return;

      switch (state) {
        case RTCPeerConnectionState.RTCPeerConnectionStateConnected:
          onStatus('Terhubung ke Zerocy.');
          break;

        case RTCPeerConnectionState.RTCPeerConnectionStateConnecting:
          onStatus('Menghubungkan video dan audio...');
          break;

        case RTCPeerConnectionState.RTCPeerConnectionStateDisconnected:
          onStatus('Koneksi terputus sementara.');
          break;

        case RTCPeerConnectionState.RTCPeerConnectionStateFailed:
          onError(
            'Koneksi WebRTC gagal. '
            'Jaringan mungkin membutuhkan TURN.',
          );
          break;

        default:
          break;
      }
    };

    onStatus('Menunggu Zerocy mengaktifkan kamera...');

    _pollTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        unawaited(
          _pollSignals(onStatus, onError),
        );
      },
    );

    await _pollSignals(onStatus, onError);

    return _sessionId!;
  }

  Future<void> _pollSignals(
    void Function(String) onStatus,
    void Function(String) onError,
  ) async {
    final id = _sessionId;

    if (id == null || _closed || _polling) {
      return;
    }

    _polling = true;

    try {
      final result = await _request(
        'GET',
        '/api/parent/remote-camera/signals',
        query: {
          'session_id': id,
          'after': _lastSignalTimestamp,
        },
      );

      final signals = result['signals'];

      if (signals is! List) return;

      for (final raw in signals) {
        if (raw is! Map) continue;

        final signal = Map<String, dynamic>.from(raw);

        final signalId = signal['id']?.toString() ?? '';

        if (signalId.isNotEmpty &&
            !_processedSignals.add(signalId)) {
          continue;
        }

        final timestamp =
            int.tryParse(
              signal['created_at']?.toString() ?? '',
            ) ??
            0;

        if (timestamp > _lastSignalTimestamp) {
          _lastSignalTimestamp = timestamp;
        }

        if (signal['sender_role'] != 'child') {
          continue;
        }

        final payload = signal['payload'] is Map
            ? Map<String, dynamic>.from(
                signal['payload'] as Map,
              )
            : <String, dynamic>{};

        switch (signal['message_type']) {
          case 'offer':
            await _answerOffer(
              payload,
              onStatus,
            );
            break;

          case 'ice':
            final candidate =
                payload['candidate']?.toString();

            if (candidate != null &&
                candidate.isNotEmpty) {
              await _peer?.addCandidate(
                RTCIceCandidate(
                  candidate,
                  payload['sdpMid']?.toString(),
                  (payload['sdpMLineIndex'] as num?)
                      ?.toInt(),
                ),
              );
            }
            break;

          case 'end':
            onError(
              'Sesi Remote Camera diakhiri oleh Zerocy.',
            );

            await stop(sendEnd: false);
            break;
        }
      }
    } catch (error) {
      onStatus('Menunggu koneksi Zerocy...');
    } finally {
      _polling = false;
    }
  }

  Future<void> _answerOffer(
    Map<String, dynamic> payload,
    void Function(String) onStatus,
  ) async {
    final sdp = payload['sdp']?.toString();

    if (sdp == null ||
        sdp.isEmpty ||
        _peer == null) {
      return;
    }

    onStatus('Menyiapkan koneksi WebRTC...');

    await _peer!.setRemoteDescription(
      RTCSessionDescription(
        sdp,
        'offer',
      ),
    );

    final answer = await _peer!.createAnswer();

    await _peer!.setLocalDescription(answer);

    await _sendSignal(
      'answer',
      {
        'type': answer.type,
        'sdp': answer.sdp,
      },
    );

    onStatus('Menghubungkan kamera Zerocy...');
  }

  Future<void> _sendSignal(
    String type,
    Map<String, dynamic> payload,
  ) async {
    final id = _sessionId;

    if (id == null || _closed) return;

    await _request(
      'POST',
      '/api/parent/remote-camera/signal',
      data: {
        'session_id': id,
        'message_type': type,
        'payload': payload,
      },
    );
  }

  Future<void> switchCamera() async {
    final id = _sessionId;

    if (id == null) {
      throw StateError(
        'Sesi kamera belum aktif.',
      );
    }

    await _request(
      'POST',
      '/api/parent/remote-camera/control',
      data: {
        'session_id': id,
        'control_type': 'switch_camera',
      },
    );
  }

  Future<void> stop({
    bool sendEnd = true,
  }) async {
    if (_closed && _peer == null) return;

    _closed = true;

    _pollTimer?.cancel();
    _pollTimer = null;

    final id = _sessionId;

    _sessionId = null;

    if (sendEnd && id != null) {
      try {
        await _request(
          'POST',
          '/api/parent/remote-camera/end',
          data: {
            'session_id': id,
          },
        );
      } catch (_) {}
    }

    try {
      await _peer?.close();
      await _peer?.dispose();
    } catch (_) {}

    _peer = null;
    _polling = false;
  }
}
