import '../../../../core/engine/download_engine.dart';
import '../models/download_item_model.dart';

class DownloadsDataSource {
  final DownloadEngine _engine;
  DownloadsDataSource(this._engine);

  Stream<List<DownloadItemModel>> watch() {
    return _engine.items().map(
      (list) => [for (final json in list) DownloadItemModel.fromJson(json)],
    );
  }

  Future<void> pause(String id) => _engine.pause(id);
  Future<void> resume(String id) => _engine.resume(id);
  Future<void> delete(String id) => _engine.delete(id);
  Future<void> open(String uri, String mime) => _engine.open(uri, mime);
  Future<void> share(String uri, String mime) => _engine.share(uri, mime);
}
