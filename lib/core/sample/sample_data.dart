import '../entities/download_item_entity.dart';

/// Temporary sample data. Delete the whole `sample` folder when real data
/// is ready.
class SampleFormatOption {
  final String label;
  final String quality;
  final String description;
  final int sizeMb;

  const SampleFormatOption(
    this.label,
    this.quality,
    this.description,
    this.sizeMb,
  );

  /// For example `1080p, for big screens`.
  String get subtitle =>
      description.isEmpty ? quality : '$quality, $description';
}

class SampleData {
  const SampleData._();

  static const String videoTitle = 'A quiet walk by the sea';
  static const int videoSeconds = 492;

  static const List<SampleFormatOption> videoOptions = [
    SampleFormatOption('Best quality', '1080p', 'for big screens', 148),
    SampleFormatOption('Balanced', '720p', 'for phones', 76),
    SampleFormatOption('Small file', '360p', 'saves space', 28),
  ];

  static const List<SampleFormatOption> audioOptions = [
    SampleFormatOption('Best quality', 'MP3 320 kbps', 'best sound', 20),
    SampleFormatOption('Balanced', 'MP3 192 kbps', 'good for most', 12),
    SampleFormatOption('Small file', 'MP3 96 kbps', 'saves space', 6),
  ];

  static const List<DownloadItemEntity> finishedItems = [
    DownloadItemEntity(
      id: 'sample-1',
      title: 'Sunset over the desert',
      isAudio: false,
      durationSeconds: 312,
      sizeMb: 92,
      quality: '1080p',
      progress: 1,
      status: DownloadStatus.completed,
      thumbnailSeed: 0,
    ),
    DownloadItemEntity(
      id: 'sample-2',
      title: 'Morning podcast',
      isAudio: true,
      durationSeconds: 1824,
      sizeMb: 24,
      quality: 'MP3',
      progress: 1,
      status: DownloadStatus.completed,
      thumbnailSeed: 0,
    ),
    DownloadItemEntity(
      id: 'sample-3',
      title: 'Bread in one hour',
      isAudio: false,
      durationSeconds: 3600,
      sizeMb: 61,
      quality: '720p',
      progress: 1,
      status: DownloadStatus.completed,
      thumbnailSeed: 1,
    ),
    DownloadItemEntity(
      id: 'sample-4',
      title: 'Rain for sleeping',
      isAudio: true,
      durationSeconds: 7200,
      sizeMb: 38,
      quality: 'MP3',
      progress: 1,
      status: DownloadStatus.completed,
      thumbnailSeed: 1,
    ),
  ];
}
