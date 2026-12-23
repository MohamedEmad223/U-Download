import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubit/safe_emit.dart';
import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/result/api_result.dart';
import '../../domain/usecases/delete_download_usecase.dart';
import '../../domain/usecases/open_download_usecase.dart';
import '../../domain/usecases/pause_download_usecase.dart';
import '../../domain/usecases/resume_download_usecase.dart';
import '../../domain/usecases/share_download_usecase.dart';
import '../../domain/usecases/watch_downloads_usecase.dart';
import 'downloads_state.dart';

/// Holds the live list of downloads. Provided above the whole app because
/// both Home and Downloads show it.
class DownloadsCubit extends Cubit<DownloadsState> with SafeEmit {
  final PauseDownloadUseCase _pause;
  final ResumeDownloadUseCase _resume;
  final DeleteDownloadUseCase _delete;
  final OpenDownloadUseCase _open;
  final ShareDownloadUseCase _share;
  late final StreamSubscription<ApiResult<List<DownloadItemEntity>>> _items;

  DownloadsCubit(
    WatchDownloadsUseCase watchDownloads,
    this._pause,
    this._resume,
    this._delete,
    this._open,
    this._share,
  ) : super(const DownloadsLoading()) {
    _items = watchDownloads().listen(
      (result) => result.when(
        success: (items) => safeEmit(DownloadsLoaded(items)),
        failure: (error) => safeEmit(DownloadsError(error.message)),
      ),
    );
  }

  // Each action gives back a message when it failed, and null when it worked.

  Future<String?> pause(String id) async => _message(await _pause(id));

  Future<String?> resume(String id) async => _message(await _resume(id));

  Future<String?> delete(String id) async => _message(await _delete(id));

  Future<String?> play(DownloadItemEntity item) async =>
      _message(await _open(item));

  Future<String?> share(DownloadItemEntity item) async =>
      _message(await _share(item));

  String? _message(ApiResult<void> result) =>
      result.when(success: (_) => null, failure: (error) => error.message);

  @override
  Future<void> close() async {
    await _items.cancel();
    return super.close();
  }
}
