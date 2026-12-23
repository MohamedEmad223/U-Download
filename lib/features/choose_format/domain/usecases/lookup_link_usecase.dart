import '../../../../core/result/api_result.dart';
import '../entities/media_info_entity.dart';
import '../repos/choose_format_repository.dart';

class LookupLinkUseCase {
  final ChooseFormatRepository _repository;
  LookupLinkUseCase(this._repository);

  Future<ApiResult<MediaInfoEntity>> call(String url) =>
      _repository.lookup(url);
}
