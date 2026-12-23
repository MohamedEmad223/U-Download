import '../../../../core/engine/download_engine.dart';
import '../models/media_info_model.dart';

class ChooseFormatDataSource {
  final DownloadEngine _engine;
  ChooseFormatDataSource(this._engine);

  Future<MediaInfoModel> lookup(String url) async {
    return MediaInfoModel.fromJson(url, await _engine.lookup(url));
  }

  Future<void> add({
    required String url,
    required String title,
    required String thumbnail,
    required bool audio,
    required String label,
    required int quality,
    required int seconds,
    required int size,
  }) {
    return _engine.add(
      url: url,
      title: title,
      thumbnail: thumbnail,
      audio: audio,
      label: label,
      quality: quality,
      seconds: seconds,
      size: size,
    );
  }
}
