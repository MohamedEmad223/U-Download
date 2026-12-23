import '../../../../core/result/api_result.dart';

abstract class LinkErrorRepository {
  Future<ApiResult<void>> updateDownloader();
}
