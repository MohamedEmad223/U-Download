import '../../domain/entities/media_info_entity.dart';
import '../../domain/entities/quality_option_entity.dart';

sealed class ChooseFormatState {
  const ChooseFormatState();
}

/// Reading the link.
class ChooseFormatLoading extends ChooseFormatState {
  const ChooseFormatLoading();
}

class ChooseFormatLoaded extends ChooseFormatState {
  final MediaInfoEntity info;
  final bool isAudio;
  final int selected;

  /// A problem to show after the download could not start.
  final String? notice;

  const ChooseFormatLoaded({
    required this.info,
    required this.isAudio,
    required this.selected,
    this.notice,
  });

  List<QualityOptionEntity> get options =>
      isAudio ? info.audioOptions : info.videoOptions;

  QualityOptionEntity get option => options[selected];

  ChooseFormatLoaded copyWith({bool? isAudio, int? selected, String? notice}) {
    return ChooseFormatLoaded(
      info: info,
      isAudio: isAudio ?? this.isAudio,
      selected: selected ?? this.selected,
      notice: notice,
    );
  }
}

/// The download was added to the list.
class ChooseFormatStarted extends ChooseFormatState {
  const ChooseFormatStarted();
}

/// The link can't be saved.
class ChooseFormatError extends ChooseFormatState {
  final String message;
  const ChooseFormatError(this.message);
}
