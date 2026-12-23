import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/error/api_error_handler.dart';

/// One download as the engine reports it.
class DownloadItemModel extends DownloadItemEntity {
  const DownloadItemModel({
    required super.id,
    required super.title,
    required super.isAudio,
    required super.status,
    super.thumbnailUrl,
    super.durationSeconds,
    super.sizeBytes,
    super.quality,
    super.progress,
    super.etaSeconds,
    super.errorMessage,
    super.fileUri,
    super.mimeType,
  });

  factory DownloadItemModel.fromJson(Map<String, dynamic> json) {
    final percent = (json['percent'] as num?)?.toDouble() ?? 0;
    final rawError = json['error'] as String? ?? '';
    return DownloadItemModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled',
      isAudio: json['audio'] as bool? ?? false,
      status: _status(json['status'] as String?, json['finishing'] == true),
      thumbnailUrl: json['thumbnail'] as String? ?? '',
      durationSeconds: (json['seconds'] as num?)?.toInt() ?? 0,
      sizeBytes: (json['size'] as num?)?.toInt() ?? 0,
      quality: json['label'] as String? ?? '',
      progress: (percent / 100).clamp(0.0, 1.0),
      etaSeconds: (json['eta'] as num?)?.toInt() ?? -1,
      errorMessage: rawError.isEmpty
          ? ''
          : ApiErrorHandler.messageFor(rawError),
      fileUri: json['uri'] as String? ?? '',
      mimeType: json['mime'] as String? ?? '',
    );
  }

  static DownloadStatus _status(String? value, bool finishing) {
    return switch (value) {
      'queued' => DownloadStatus.queued,
      'running' =>
        finishing ? DownloadStatus.finishing : DownloadStatus.running,
      'done' => DownloadStatus.completed,
      'failed' => DownloadStatus.failed,
      _ => DownloadStatus.paused,
    };
  }
}
