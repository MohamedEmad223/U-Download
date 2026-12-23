import '../../../../core/engine/download_engine.dart';

class MainShellDataSource {
  final DownloadEngine _engine;
  MainShellDataSource(this._engine);

  Stream<String> watchSharedTexts() => _engine.sharedTexts();
}
