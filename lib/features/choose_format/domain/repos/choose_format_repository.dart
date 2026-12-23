import '../../../../core/result/api_result.dart';
import '../entities/media_info_entity.dart';
import '../entities/quality_option_entity.dart';

abstract class ChooseFormatRepository {
  Future<ApiResult<MediaInfoEntity>> lookup(String url);

  Future<ApiResult<void>> start({
    required MediaInfoEntity info,
    required QualityOptionEntity option,
    required bool isAudio,
  });
}
