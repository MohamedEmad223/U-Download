import '../../../../core/result/api_result.dart';
import '../entities/media_info_entity.dart';
import '../entities/quality_option_entity.dart';
import '../repos/choose_format_repository.dart';

class StartDownloadUseCase {
  final ChooseFormatRepository _repository;
  StartDownloadUseCase(this._repository);

  Future<ApiResult<void>> call({
    required MediaInfoEntity info,
    required QualityOptionEntity option,
    required bool isAudio,
  }) {
    return _repository.start(info: info, option: option, isAudio: isAudio);
  }
}
