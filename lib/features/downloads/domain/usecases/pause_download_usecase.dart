import '../../../../core/result/api_result.dart';
import '../repos/downloads_repository.dart';

class PauseDownloadUseCase {
  final DownloadsRepository _repository;
  PauseDownloadUseCase(this._repository);

  Future<ApiResult<void>> call(String id) => _repository.pause(id);
}
