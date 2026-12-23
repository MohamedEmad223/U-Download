import '../utils/size_format.dart';

enum DownloadStatus { queued, running, paused, finishing, completed, failed }

/// A video or audio file that is being saved, or was saved already.
class DownloadItemEntity {
  final String id;
  final String title;

  /// Web address of the picture. Empty when there is none.
  final String thumbnailUrl;
  final bool isAudio;

  /// Length of the video in seconds. 0 when unknown.
  final int durationSeconds;

  /// Size in bytes. 0 when unknown.
  final int sizeBytes;

  /// Quality text, for example `720p` or `MP3`. Empty for "best".
  final String quality;

  /// Download progress from 0.0 to 1.0.
  final double progress;
  final DownloadStatus status;

  /// Seconds left, or -1 when unknown.
  final int etaSeconds;

  /// Why the download stopped. Empty unless it failed.
  final String errorMessage;

  /// Where the finished file is. Empty until it is saved.
  final String fileUri;
  final String mimeType;

  const DownloadItemEntity({
    required this.id,
    required this.title,
    required this.isAudio,
    required this.status,
    this.thumbnailUrl = '',
    this.durationSeconds = 0,
    this.sizeBytes = 0,
    this.quality = '',
    this.progress = 0,
    this.etaSeconds = -1,
    this.errorMessage = '',
    this.fileUri = '',
    this.mimeType = '',
  });

  // Value equality lets the UI see "nothing changed for this item" and skip
  // rebuilding it when the engine re-sends the whole list.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DownloadItemEntity &&
          id == other.id &&
          title == other.title &&
          thumbnailUrl == other.thumbnailUrl &&
          isAudio == other.isAudio &&
          durationSeconds == other.durationSeconds &&
          sizeBytes == other.sizeBytes &&
          quality == other.quality &&
          progress == other.progress &&
          status == other.status &&
          etaSeconds == other.etaSeconds &&
          errorMessage == other.errorMessage &&
          fileUri == other.fileUri &&
          mimeType == other.mimeType;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    thumbnailUrl,
    isAudio,
    durationSeconds,
    sizeBytes,
    quality,
    progress,
    status,
    etaSeconds,
    errorMessage,
    fileUri,
    mimeType,
  );

  bool get isCompleted => status == DownloadStatus.completed;
  bool get isPaused => status == DownloadStatus.paused;
  bool get isFailed => status == DownloadStatus.failed;
  bool get isFinishing => status == DownloadStatus.finishing;
  int get percent => (progress * 100).floor();

  /// Picks the colour of the placeholder thumbnail.
  int get thumbnailSeed => id.codeUnits.fold(0, (sum, unit) => sum + unit) % 3;

  String get kindLabel => isAudio ? 'Audio' : 'Video';

  /// For example `Video, 720p`.
  String get shortDetails =>
      [kindLabel, if (quality.isNotEmpty) quality].join(', ');

  /// For example `Video, 720p, 76 MB`. The size is left out when unknown.
  String get detailsLabel =>
      [shortDetails, if (sizeBytes > 0) formatSize(sizeBytes)].join(', ');

  /// One line that says what the download is doing.
  String get statusText {
    switch (status) {
      case DownloadStatus.queued:
        return 'Waiting for its turn';
      case DownloadStatus.paused:
        return 'Paused at $percent%';
      case DownloadStatus.failed:
        final reason = errorMessage.isEmpty
            ? 'Check your connection and try again.'
            : errorMessage;
        return 'Stopped at $percent%. $reason';
      case DownloadStatus.finishing:
        return 'Finishing';
      case DownloadStatus.completed:
        return 'Saved';
      case DownloadStatus.running:
        if (etaSeconds >= 60) {
          return '$percent%, about ${(etaSeconds / 60).ceil()} min left';
        }
        if (etaSeconds >= 0) return '$percent%, about $etaSeconds sec left';
        return '$percent%';
    }
  }
}
