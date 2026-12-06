
import '../../domain/entities/streaming_entity.dart';
import '../../domain/repositories/streaming_repository.dart';
import '../datasources/remote/streaming_api_data_source.dart';
import '../dto/streaming_mapper.dart';

class StreamingRepositoryImpl implements StreamingRepository {
  const StreamingRepositoryImpl(this._dataSource);

  final StreamingApiDataSource _dataSource;

  @override
  Future<StreamingEntity> startStreaming({
    required String deviceId,
    required StreamingProtocol protocol,
  }) async {
    final response = await _dataSource.startStreaming(
      deviceId: deviceId,
      protocol: protocol,
    );

    return StreamingMapper.toEntity(response.streaming);
  }

  @override
  Future<StreamingEntity?> getStreamingSession(
    String sessionId,
  ) async {
    final response = await _dataSource.getStreamingSession(sessionId);

    if (response == null) {
      return null;
    }

    return StreamingMapper.toEntity(response.streaming);
  }

  @override
  Future<List<StreamingEntity>> getActiveStreams() async {
    final responses = await _dataSource.getActiveStreams();

    return responses
        .map((response) => StreamingMapper.toEntity(response.streaming))
        .toList();
  }

  @override
  Future<void> stopStreaming(String sessionId) {
    return _dataSource.stopStreaming(sessionId);
  }

  @override
  Future<void> reconnectStreaming(String sessionId) {
    return _dataSource.reconnectStreaming(sessionId);
  }
}
