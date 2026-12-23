import '../../../../core/error/api_error_handler.dart';
import '../../../../core/result/api_result.dart';
import '../../domain/repos/link_error_repository.dart';
import '../datasources/link_error_data_source.dart';

class LinkErrorRepositoryImpl implements LinkErrorRepository {
  final LinkErrorDataSource _dataSource;
  LinkErrorRepositoryImpl(this._dataSource);

  @override
  Future<ApiResult<void>> updateDownloader() async {
    try {
      await _dataSource.update();
      return const ApiResult.success(null);
    } catch (e) {
      return ApiResult.failure(ApiErrorHandler.handle(e));
    }
  }
}
