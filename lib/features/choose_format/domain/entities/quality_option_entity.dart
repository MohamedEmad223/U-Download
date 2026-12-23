import '../../../../core/utils/size_format.dart';

/// One quality the person can pick.
class QualityOptionEntity {
  /// Short name, for example `Balanced`.
  final String name;

  /// What the choice means, for example `720p, good for phones`.
  final String hint;

  /// Quality text kept with the download, for example `720p` or `MP3`.
  final String label;

  /// Video height (720) or MP3 kbps (192). 0 means the best available.
  final int quality;

  /// Estimated size in bytes. Null when the site does not say.
  final int? bytes;

  const QualityOptionEntity({
    required this.name,
    required this.hint,
    required this.label,
    required this.quality,
    required this.bytes,
  });

  /// For example `76 MB`, or null when the size is not known.
  String? get sizeLabel => bytes == null ? null : formatSize(bytes!);
}
