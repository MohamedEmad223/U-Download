import '../../../../core/entities/download_item_entity.dart';

sealed class DownloadsState {
  const DownloadsState();
}

/// Waiting for the first list.
class DownloadsLoading extends DownloadsState {
  const DownloadsLoading();
}

class DownloadsLoaded extends DownloadsState {
  final List<DownloadItemEntity> items;
  const DownloadsLoaded(this.items);

  /// Everything that is not saved yet, including paused and failed.
  List<DownloadItemEntity> get active =>
      items.where((item) => !item.isCompleted).toList();

  List<DownloadItemEntity> get finished =>
      items.where((item) => item.isCompleted).toList();
}

class DownloadsError extends DownloadsState {
  final String message;
  const DownloadsError(this.message);
}
