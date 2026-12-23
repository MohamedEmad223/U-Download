import '../../../../core/result/api_result.dart';
import '../repos/downloads_repository.dart';

class ResumeDownloadUseCase {
  final DownloadsRepository _repository;
  ResumeDownloadUseCase(this._repository);

  Future<ApiResult<void>> call(String id) => _repository.resume(id);
}
