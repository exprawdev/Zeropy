
import '../../entities/streaming_entity.dart';
import '../../repositories/streaming_repository.dart';

class StartStreaming {
  const StartStreaming(this._repository);

  final StreamingRepository _repository;

  Future<StreamingEntity> call({
    required String deviceId,
    required StreamingProtocol protocol,
  }) {
    return _repository.startStreaming(
      deviceId: deviceId,
      protocol: protocol,
    );
  }
}
