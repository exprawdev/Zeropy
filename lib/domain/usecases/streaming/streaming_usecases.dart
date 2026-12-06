
import 'get_active_streams.dart';
import 'get_streaming_session.dart';
import 'get_streaming_status.dart';
import 'reconnect_streaming.dart';
import 'start_streaming.dart';
import 'stop_streaming.dart';

class StreamingUseCases {
  const StreamingUseCases({
    required this.startStreaming,
    required this.getStreamingSession,
    required this.getActiveStreams,
    required this.stopStreaming,
    required this.reconnectStreaming,
    required this.getStreamingStatus,
  });

  final StartStreaming startStreaming;
  final GetStreamingSession getStreamingSession;
  final GetActiveStreams getActiveStreams;
  final StopStreaming stopStreaming;
  final ReconnectStreaming reconnectStreaming;
  final GetStreamingStatus getStreamingStatus;
}
