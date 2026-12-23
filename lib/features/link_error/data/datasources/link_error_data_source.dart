import '../../../../core/engine/download_engine.dart';

class LinkErrorDataSource {
  final DownloadEngine _engine;
  LinkErrorDataSource(this._engine);

  Future<void> update() => _engine.update();
}
