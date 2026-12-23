import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubit/safe_emit.dart';
import '../../domain/usecases/lookup_link_usecase.dart';
import '../../domain/usecases/start_download_usecase.dart';
import 'choose_format_state.dart';

class ChooseFormatCubit extends Cubit<ChooseFormatState> with SafeEmit {
  final LookupLinkUseCase _lookupLink;
  final StartDownloadUseCase _startDownload;
  bool _starting = false;

  ChooseFormatCubit(this._lookupLink, this._startDownload)
    : super(const ChooseFormatLoading());

  Future<void> load(String link) async {
    safeEmit(const ChooseFormatLoading());
    final result = await _lookupLink(link);
    result.when(
      success: (info) => safeEmit(
        ChooseFormatLoaded(
          info: info,
          // A link with sound only has no video to choose.
          isAudio: !info.hasVideo,
          selected: _balanced(info.hasVideo ? info.videoOptions.length : 3),
        ),
      ),
      failure: (error) => safeEmit(ChooseFormatError(error.message)),
    );
  }

  void selectKind({required bool isAudio}) {
    final current = state;
    if (current is! ChooseFormatLoaded || current.isAudio == isAudio) return;
    if (!isAudio && !current.info.hasVideo) return;
    final count = isAudio
        ? current.info.audioOptions.length
        : current.info.videoOptions.length;
    safeEmit(current.copyWith(isAudio: isAudio, selected: _balanced(count)));
  }

  void selectOption(int index) {
    final current = state;
    if (current is! ChooseFormatLoaded) return;
    if (index < 0 || index >= current.options.length) return;
    safeEmit(current.copyWith(selected: index));
  }

  Future<void> startDownload() async {
    final current = state;
    if (current is! ChooseFormatLoaded || _starting) return;
    _starting = true;
    final result = await _startDownload(
      info: current.info,
      option: current.option,
      isAudio: current.isAudio,
    );
    _starting = false;
    result.when(
      success: (_) => safeEmit(const ChooseFormatStarted()),
      failure: (error) => safeEmit(current.copyWith(notice: error.message)),
    );
  }

  /// The middle choice, which is the "Balanced" one.
  int _balanced(int count) => min(1, count - 1);
}
