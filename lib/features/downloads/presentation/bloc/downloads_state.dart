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
  DownloadsLoaded(this.items);

  // Computed once per state. As plain getters they built two new lists every
  // time a widget asked, and widgets ask on every rebuild.

  /// Everything that is not saved yet, including paused and failed.
  late final List<DownloadItemEntity> active = [
    for (final item in items)
      if (!item.isCompleted) item,
  ];

  late final List<DownloadItemEntity> finished = [
    for (final item in items)
      if (item.isCompleted) item,
  ];
}

class DownloadsError extends DownloadsState {
  final String message;
  const DownloadsError(this.message);
}
