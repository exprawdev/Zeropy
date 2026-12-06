
import '../../../../core/constants/api_constants.dart';
import '../../../../domain/entities/streaming_entity.dart';
import '../../../dto/streaming_request_dto.dart';
import '../../../dto/streaming_response_dto.dart';
import 'remote_data_source.dart';

class StreamingApiDataSource {
  const StreamingApiDataSource(this._remoteDataSource);

  final RemoteDataSource _remoteDataSource;

  Future<StreamingResponseDto> startStreaming({
    required String deviceId,
    required StreamingProtocol protocol,
  }) async {
    final request = StreamingRequestDto(
      deviceId: deviceId,
      protocol: protocol,
    );

    final path = protocol == StreamingProtocol.hls
        ? ApiConstants.hlsSession
        : ApiConstants.webrtcSession;

    final response = await _remoteDataSource.post(
      path,
      data: request.toJson(),
    );

    return StreamingResponseDto.fromJson(response);
  }

  Future<StreamingResponseDto?> getStreamingSession(
    String sessionId,
  ) async {
    final response = await _remoteDataSource.get(
      '${ApiConstants.streamingSessions}/$sessionId',
    );

    if (response['data'] == null) {
      return null;
    }

    return StreamingResponseDto.fromJson(response);
  }

  Future<List<StreamingResponseDto>> getActiveStreams() async {
    final response = await _remoteDataSource.get(
      ApiConstants.streamingSessions,
      queryParameters: {'status': 'active'},
    );

    final rawData = response['data'];

    if (rawData is! List) {
      return [];
    }

    return rawData
        .whereType<Map>()
        .map(
          (item) => StreamingResponseDto.fromJson({
            'data': Map<String, dynamic>.from(item),
          }),
        )
        .toList();
  }

  Future<void> stopStreaming(String sessionId) async {
    await _remoteDataSource.post(
      '${ApiConstants.streamingSessions}/$sessionId/stop',
    );
  }

  Future<void> reconnectStreaming(String sessionId) async {
    await _remoteDataSource.post(
      '${ApiConstants.streamingSessions}/$sessionId/reconnect',
    );
  }
}
