import 'quality_option_entity.dart';

/// What a link points to, and the ways it can be saved.
class MediaInfoEntity {
  final String url;
  final String title;
  final String thumbnailUrl;

  /// Length in seconds. 0 when unknown.
  final int seconds;
  final bool isLive;
  final List<QualityOptionEntity> videoOptions;
  final List<QualityOptionEntity> audioOptions;

  const MediaInfoEntity({
    required this.url,
    required this.title,
    required this.thumbnailUrl,
    required this.seconds,
    required this.isLive,
    required this.videoOptions,
    required this.audioOptions,
  });

  bool get hasVideo => videoOptions.isNotEmpty;
}
