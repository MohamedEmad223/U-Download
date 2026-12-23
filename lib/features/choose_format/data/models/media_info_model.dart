import '../../domain/entities/media_info_entity.dart';
import '../../domain/entities/quality_option_entity.dart';

/// Reads the details of a link as the download engine reports them.
class MediaInfoModel extends MediaInfoEntity {
  const MediaInfoModel({
    required super.url,
    required super.title,
    required super.thumbnailUrl,
    required super.seconds,
    required super.isLive,
    required super.videoOptions,
    required super.audioOptions,
  });

  factory MediaInfoModel.fromJson(String url, Map<String, dynamic> json) {
    final seconds = (json['duration'] as num?)?.round() ?? 0;
    final formats = [
      for (final f in (json['formats'] as List<dynamic>? ?? const []))
        if (f is Map<String, dynamic>) f,
    ];
    final live =
        json['is_live'] == true ||
        json['live_status'] == 'is_live' ||
        json['live_status'] == 'is_upcoming';

    return MediaInfoModel(
      url: url,
      title: json['title'] as String? ?? 'Untitled',
      thumbnailUrl: json['thumbnail'] as String? ?? '',
      seconds: seconds,
      isLive: live,
      videoOptions: _videoOptions(formats, seconds),
      audioOptions: [
        _mp3('Best quality', 320, seconds),
        _mp3('Balanced', 192, seconds),
        _mp3('Small file', 128, seconds),
      ],
    );
  }
}

bool _has(Map<String, dynamic> f, String key) =>
    f[key] != null && f[key] != 'none';

/// The shorter side is the "720" in 720p, so tall videos count too.
int _resolution(Map<String, dynamic> f) {
  final w = (f['width'] as num?)?.toInt() ?? 0;
  final h = (f['height'] as num?)?.toInt() ?? 0;
  return w > 0 && w < h ? w : h;
}

int? _bytes(Map<String, dynamic> f, int seconds) {
  final known = (f['filesize'] ?? f['filesize_approx']) as num?;
  if (known != null) return known.round();
  final rate = f['tbr'] as num?;
  return rate == null || seconds == 0 ? null : (rate * 125 * seconds).round();
}

List<QualityOptionEntity> _videoOptions(
  List<Map<String, dynamic>> formats,
  int seconds,
) {
  final videos = [
    for (final f in formats)
      if (f['vcodec'] != 'none' && _resolution(f) > 0) f,
  ];
  final sounds =
      [
        for (final f in formats)
          if (f['vcodec'] == 'none' && _has(f, 'acodec')) f,
      ]..sort(
        (a, b) => ((b['tbr'] as num?) ?? 0).compareTo((a['tbr'] as num?) ?? 0),
      );

  int? sizeAt(int height) {
    final same = videos.where((f) => _resolution(f) == height).toList();
    if (same.isEmpty) return null;
    final pick = same.firstWhere(
      (f) => '${f['vcodec']}'.startsWith('avc'),
      orElse: () => same.last,
    );
    final size = _bytes(pick, seconds);
    if (size == null || _has(pick, 'acodec') || sounds.isEmpty) return size;
    return size + (_bytes(sounds.first, seconds) ?? 0);
  }

  final heights = {for (final f in videos) _resolution(f)}.toList()
    ..sort((a, b) => b.compareTo(a));
  int? upTo(int limit) => heights.where((h) => h <= limit).firstOrNull;

  final options = <QualityOptionEntity>[];
  void add(String name, String hint, int? height) {
    if (height == null || options.any((o) => o.quality == height)) return;
    options.add(
      QualityOptionEntity(
        name: name,
        hint: '${height}p, $hint',
        label: '${height}p',
        quality: height,
        bytes: sizeAt(height),
      ),
    );
  }

  add('Best quality', 'for big screens', heights.firstOrNull);
  add('Balanced', 'good for phones', upTo(720));
  add('Small file', 'saves space', upTo(360));

  // Some sites list a video without saying how big the picture is.
  final onlySound =
      formats.isNotEmpty && formats.every((f) => f['vcodec'] == 'none');
  if (options.isEmpty && !onlySound) {
    options.add(
      const QualityOptionEntity(
        name: 'Best quality',
        hint: 'The best this site offers',
        label: '',
        quality: 0,
        bytes: null,
      ),
    );
  }
  return options;
}

QualityOptionEntity _mp3(String name, int kbps, int seconds) {
  return QualityOptionEntity(
    name: name,
    hint: 'MP3, $kbps kbps',
    label: 'MP3',
    quality: kbps,
    bytes: seconds == 0 ? null : kbps * 125 * seconds,
  );
}
