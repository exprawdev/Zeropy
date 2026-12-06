
import '../../models/streaming_model.dart';

class StreamingResponseDto {
  const StreamingResponseDto({
    required this.streaming,
  });

  final StreamingModel streaming;

  factory StreamingResponseDto.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawData = json['data'];

    if (rawData is! Map) {
      throw const FormatException(
        'Invalid streaming response data.',
      );
    }

    return StreamingResponseDto(
      streaming: StreamingModel.fromJson(
        Map<String, dynamic>.from(rawData),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': streaming.toJson(),
    };
  }
}
