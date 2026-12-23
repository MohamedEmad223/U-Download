import '../../../../core/error/api_error_handler.dart';
import '../../../../core/result/api_failure.dart';
import '../../../../core/result/api_result.dart';
import '../../domain/entities/media_info_entity.dart';
import '../../domain/entities/quality_option_entity.dart';
import '../../domain/repos/choose_format_repository.dart';
import '../datasources/choose_format_data_source.dart';

class ChooseFormatRepositoryImpl implements ChooseFormatRepository {
  final ChooseFormatDataSource _dataSource;
  ChooseFormatRepositoryImpl(this._dataSource);

  @override
  Future<ApiResult<MediaInfoEntity>> lookup(String url) async {
    try {
      final info = await _dataSource.lookup(url);
      if (info.isLive) {
        return const ApiResult.failure(
          ApiFailure("Live streams can't be saved."),
        );
      }
      return ApiResult.success(info);
    } catch (e) {
      return ApiResult.failure(ApiErrorHandler.handle(e));
    }
  }

  @override
  Future<ApiResult<void>> start({
    required MediaInfoEntity info,
    required QualityOptionEntity option,
    required bool isAudio,
  }) async {
    try {
      await _dataSource.add(
        url: info.url,
        title: info.title,
        thumbnail: info.thumbnailUrl,
        audio: isAudio,
        label: option.label,
        quality: option.quality,
        seconds: info.seconds,
        size: option.bytes ?? 0,
      );
      return const ApiResult.success(null);
    } catch (e) {
      return ApiResult.failure(ApiErrorHandler.handle(e));
    }
  }
}
