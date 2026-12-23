import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../entities/download_item_entity.dart';
import 'sample_data.dart';

/// Temporary in-memory downloads with a fake progress timer.
/// Replace with real cubits and use cases later.
class SampleDownloadsStore extends ChangeNotifier {
  SampleDownloadsStore({this.tick = const Duration(milliseconds: 400)});

  /// How long a fake download takes.
  static const int secondsPerDownload = 20;

  final Duration tick;
  final List<DownloadItemEntity> _items = [...SampleData.finishedItems];
  Timer? _timer;
  int _nextId = 0;

  List<DownloadItemEntity> get active =>
      _items.where((item) => !item.isCompleted).toList();

  List<DownloadItemEntity> get finished =>
      _items.where((item) => item.isCompleted).toList();

  void start({required bool isAudio, required SampleFormatOption option}) {
    _nextId++;
    _items.insert(
      0,
      DownloadItemEntity(
        id: 'new-$_nextId',
        title: SampleData.videoTitle,
        isAudio: isAudio,
        durationSeconds: SampleData.videoSeconds,
        sizeMb: option.sizeMb,
        quality: option.quality,
        progress: 0,
        status: DownloadStatus.downloading,
        thumbnailSeed: 2,
      ),
    );
    _ensureTimer();
    notifyListeners();
  }

  void pause(String id) => _setStatus(id, DownloadStatus.paused);

  void resume(String id) {
    _setStatus(id, DownloadStatus.downloading);
    _ensureTimer();
  }

  void cancel(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void delete(String id) => cancel(id);

  void _setStatus(String id, DownloadStatus status) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _items[index] = _items[index].copyWith(status: status);
    notifyListeners();
  }

  void _ensureTimer() {
    _timer ??= Timer.periodic(tick, (_) => _advance());
  }

  void _advance() {
    var anyDownloading = false;
    for (var i = 0; i < _items.length; i++) {
      final item = _items[i];
      if (item.status != DownloadStatus.downloading) continue;
      final next =
          item.progress + 1 / (secondsPerDownload * 1000 / tick.inMilliseconds);
      if (next >= 1) {
        _items[i] = item.copyWith(
          progress: 1,
          status: DownloadStatus.completed,
        );
      } else {
        _items[i] = item.copyWith(progress: next);
        anyDownloading = true;
      }
    }
    if (!anyDownloading) {
      _timer?.cancel();
      _timer = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
