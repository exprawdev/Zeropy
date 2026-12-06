
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_client.dart';
import '../data/datasources/remote/api_remote_data_source.dart';
import '../data/datasources/remote/remote_data_source.dart';
import '../data/datasources/remote/streaming_api_data_source.dart';
import '../data/repositories/streaming_repository_impl.dart';
import '../domain/repositories/streaming_repository.dart';
import '../domain/usecases/streaming/streaming_usecases.dart';
import '../domain/usecases/streaming/get_active_streams.dart';
import '../domain/usecases/streaming/get_streaming_session.dart';
import '../domain/usecases/streaming/get_streaming_status.dart';
import '../domain/usecases/streaming/reconnect_streaming.dart';
import '../domain/usecases/streaming/start_streaming.dart';
import '../domain/usecases/streaming/stop_streaming.dart';
import '../services/streaming_service.dart';

final streamingApiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

final streamingRemoteDataSourceProvider =
    Provider<RemoteDataSource>((ref) {
  return ApiRemoteDataSource(
    ref.watch(streamingApiClientProvider),
  );
});

final streamingApiDataSourceProvider =
    Provider<StreamingApiDataSource>((ref) {
  return StreamingApiDataSource(
    ref.watch(streamingRemoteDataSourceProvider),
  );
});

final streamingRepositoryProvider =
    Provider<StreamingRepository>((ref) {
  return StreamingRepositoryImpl(
    ref.watch(streamingApiDataSourceProvider),
  );
});

final streamingUseCasesProvider = Provider<StreamingUseCases>((ref) {
  final repository = ref.watch(streamingRepositoryProvider);

  return StreamingUseCases(
    startStreaming: StartStreaming(repository),
    getStreamingSession: GetStreamingSession(repository),
    getActiveStreams: GetActiveStreams(repository),
    stopStreaming: StopStreaming(repository),
    reconnectStreaming: ReconnectStreaming(repository),
    getStreamingStatus: GetStreamingStatus(repository),
  );
});

final configuredStreamingServiceProvider =
    Provider<StreamingService>((ref) {
  return StreamingService(
    ref.watch(streamingUseCasesProvider),
  );
});
