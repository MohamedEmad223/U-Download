import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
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
        success: _push,
        failure: (error) => safeEmit(DownloadsError(error.message)),
      ),
    );
  }

  /// The engine reports progress many times a second. The screen only needs
  /// a few updates a second, so extra lists wait for the next slot and only
  /// the newest one is shown.
  static const _minGap = Duration(milliseconds: 250);
  Timer? _gap;
  bool _disposed = false;
  List<DownloadItemEntity>? _pending;

  void _push(List<DownloadItemEntity> items) {
    final current = state;
    final latest =
        _pending ?? (current is DownloadsLoaded ? current.items : null);
    if (latest != null && listEquals(latest, items)) return; // nothing new
    _pending = items;
    // Pause, failure, completion, new or removed items show at once. Only
    // plain progress ticks wait for the slot.
    final progressOnly = latest != null && _sameShape(latest, items);
    if (progressOnly && (_gap?.isActive ?? false)) return;
    _flush();
  }

  /// True when both lists hold the same items in the same state, so only
  /// numbers like progress and time left can differ.
  bool _sameShape(List<DownloadItemEntity> a, List<DownloadItemEntity> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id || a[i].status != b[i].status) return false;
    }
    return true;
  }

  void _flush() {
    final items = _pending;
    if (items == null || _disposed) return;
    _pending = null;
    safeEmit(DownloadsLoaded(items));
    _gap?.cancel(); // a status change can flush while a slot is still open
    _gap = Timer(_minGap, () {
      if (_pending != null) _flush();
    });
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
    _disposed = true; // no new timers from here on
    _gap?.cancel();
    await _items.cancel();
    return super.close();
  }
}
