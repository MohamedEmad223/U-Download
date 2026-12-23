import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/error/api_error_handler.dart';
import '../../../../core/result/api_result.dart';
import '../../domain/repos/downloads_repository.dart';
import '../datasources/downloads_data_source.dart';

class DownloadsRepositoryImpl implements DownloadsRepository {
  final DownloadsDataSource _dataSource;
  DownloadsRepositoryImpl(this._dataSource);

  @override
  Stream<ApiResult<List<DownloadItemEntity>>> watch() async* {
    try {
      await for (final items in _dataSource.watch()) {
        yield ApiResult.success(items);
      }
    } catch (e) {
      yield ApiResult.failure(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<void>> pause(String id) => _run(() => _dataSource.pause(id));

  @override
  Future<ApiResult<void>> resume(String id) =>
      _run(() => _dataSource.resume(id));

  @override
  Future<ApiResult<void>> delete(String id) =>
      _run(() => _dataSource.delete(id));

  @override
  Future<ApiResult<void>> open(DownloadItemEntity item) =>
      _run(() => _dataSource.open(item.fileUri, item.mimeType));

  @override
  Future<ApiResult<void>> share(DownloadItemEntity item) =>
      _run(() => _dataSource.share(item.fileUri, item.mimeType));

  Future<ApiResult<void>> _run(Future<void> Function() action) async {
    try {
      await action();
      return const ApiResult.success(null);
    } catch (e) {
      return ApiResult.failure(ApiErrorHandler.handle(e));
    }
  }
}
