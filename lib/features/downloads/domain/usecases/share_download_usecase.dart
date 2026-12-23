import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/result/api_result.dart';
import '../repos/downloads_repository.dart';

class ShareDownloadUseCase {
  final DownloadsRepository _repository;
  ShareDownloadUseCase(this._repository);

  Future<ApiResult<void>> call(DownloadItemEntity item) =>
      _repository.share(item);
}
