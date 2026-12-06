
import '../../entities/streaming_entity.dart';
import '../../repositories/streaming_repository.dart';

class GetActiveStreams {
  const GetActiveStreams(this._repository);

  final StreamingRepository _repository;

  Future<List<StreamingEntity>> call() {
    return _repository.getActiveStreams();
  }
}
