import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/result/api_result.dart';

abstract class DownloadsRepository {
  /// The live list of downloads. A new result arrives on every change.
  Stream<ApiResult<List<DownloadItemEntity>>> watch();

  Future<ApiResult<void>> pause(String id);
  Future<ApiResult<void>> resume(String id);

  /// Cancels a download, or removes a finished one and its file.
  Future<ApiResult<void>> delete(String id);

  Future<ApiResult<void>> open(DownloadItemEntity item);
  Future<ApiResult<void>> share(DownloadItemEntity item);
}
