import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/result/api_result.dart';
import '../repos/downloads_repository.dart';

class WatchDownloadsUseCase {
  final DownloadsRepository _repository;
  WatchDownloadsUseCase(this._repository);

  Stream<ApiResult<List<DownloadItemEntity>>> call() => _repository.watch();
}
