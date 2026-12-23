enum DownloadStatus { downloading, paused, completed }

/// A video or audio file that is being saved, or was saved already.
class DownloadItemEntity {
  final String id;
  final String title;
  final bool isAudio;
  final int durationSeconds;
  final int sizeMb;

  /// Quality text, for example `720p` or `192 kbps`.
  final String quality;

  /// Download progress from 0.0 to 1.0.
  final double progress;
  final DownloadStatus status;

  /// Picks the colour of the placeholder thumbnail.
  final int thumbnailSeed;

  const DownloadItemEntity({
    required this.id,
    required this.title,
    required this.isAudio,
    required this.durationSeconds,
    required this.sizeMb,
    required this.quality,
    required this.progress,
    required this.status,
    this.thumbnailSeed = 0,
  });

  bool get isCompleted => status == DownloadStatus.completed;
  bool get isPaused => status == DownloadStatus.paused;
  int get percent => (progress * 100).floor();

  String get kindLabel => isAudio ? 'Audio' : 'Video';

  String get durationLabel {
    final minutes = durationSeconds ~/ 60;
    final seconds = (durationSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// For example `Video, 720p` and `Video, 720p, 76 MB`.
  String get shortDetails => '$kindLabel, $quality';

  String get detailsLabel => '$kindLabel, $quality, $sizeMb MB';

  DownloadItemEntity copyWith({double? progress, DownloadStatus? status}) {
    return DownloadItemEntity(
      id: id,
      title: title,
      isAudio: isAudio,
      durationSeconds: durationSeconds,
      sizeMb: sizeMb,
      quality: quality,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      thumbnailSeed: thumbnailSeed,
    );
  }
}
