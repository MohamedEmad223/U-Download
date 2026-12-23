import '../../../../core/result/api_result.dart';
import '../repos/downloads_repository.dart';

class DeleteDownloadUseCase {
  final DownloadsRepository _repository;
  DeleteDownloadUseCase(this._repository);

  Future<ApiResult<void>> call(String id) => _repository.delete(id);
}
