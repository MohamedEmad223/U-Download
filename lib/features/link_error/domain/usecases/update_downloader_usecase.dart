import '../../../../core/result/api_result.dart';
import '../repos/link_error_repository.dart';

class UpdateDownloaderUseCase {
  final LinkErrorRepository _repository;
  UpdateDownloaderUseCase(this._repository);

  Future<ApiResult<void>> call() => _repository.updateDownloader();
}
