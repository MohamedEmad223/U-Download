import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/app_update/data/app_update_data_source.dart';
import '../../features/app_update/presentation/bloc/app_update_cubit.dart';
import '../../features/choose_format/data/datasources/choose_format_data_source.dart';
import '../../features/choose_format/data/repos/choose_format_repository_impl.dart';
import '../../features/choose_format/domain/repos/choose_format_repository.dart';
import '../../features/choose_format/domain/usecases/lookup_link_usecase.dart';
import '../../features/choose_format/domain/usecases/start_download_usecase.dart';
import '../../features/choose_format/presentation/bloc/choose_format_cubit.dart';
import '../../features/downloads/data/datasources/downloads_data_source.dart';
import '../../features/downloads/data/repos/downloads_repository_impl.dart';
import '../../features/downloads/domain/repos/downloads_repository.dart';
import '../../features/downloads/domain/usecases/delete_download_usecase.dart';
import '../../features/downloads/domain/usecases/open_download_usecase.dart';
import '../../features/downloads/domain/usecases/pause_download_usecase.dart';
import '../../features/downloads/domain/usecases/resume_download_usecase.dart';
import '../../features/downloads/domain/usecases/share_download_usecase.dart';
import '../../features/downloads/domain/usecases/watch_downloads_usecase.dart';
import '../../features/downloads/presentation/bloc/downloads_cubit.dart';
import '../../features/link_error/data/datasources/link_error_data_source.dart';
import '../../features/link_error/data/repos/link_error_repository_impl.dart';
import '../../features/link_error/domain/repos/link_error_repository.dart';
import '../../features/link_error/domain/usecases/update_downloader_usecase.dart';
import '../../features/link_error/presentation/bloc/link_error_cubit.dart';
import '../../features/main_shell/data/datasources/main_shell_data_source.dart';
import '../../features/main_shell/data/repos/main_shell_repository_impl.dart';
import '../../features/main_shell/domain/repos/main_shell_repository.dart';
import '../../features/main_shell/domain/usecases/watch_shared_links_usecase.dart';
import '../../features/main_shell/presentation/bloc/main_shell_cubit.dart';
import '../engine/download_engine.dart';
import '../theme/theme_cubit.dart';

final GetIt getIt = GetIt.instance;

/// Registers everything the app needs. Tests pass a fake [engine].
Future<void> configureDependencies({DownloadEngine? engine}) async {
  await getIt.reset();

  getIt.registerLazySingleton<DownloadEngine>(() => engine ?? DownloadEngine());

  // Loaded before the first frame so the saved theme shows right away.
  final prefs = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(prefs);
  getIt.registerFactory(() => ThemeCubit(getIt()));

  _chooseFormat();
  _downloads();
  _linkError();
  _mainShell();
  _appUpdate();
}

void _appUpdate() {
  getIt.registerLazySingleton(() => AppUpdateDataSource());
  getIt.registerFactory(() => AppUpdateCubit(getIt()));
}

void _chooseFormat() {
  getIt.registerLazySingleton(() => ChooseFormatDataSource(getIt()));
  getIt.registerLazySingleton<ChooseFormatRepository>(
    () => ChooseFormatRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => LookupLinkUseCase(getIt()));
  getIt.registerLazySingleton(() => StartDownloadUseCase(getIt()));
  getIt.registerFactory(() => ChooseFormatCubit(getIt(), getIt()));
}

void _downloads() {
  getIt.registerLazySingleton(() => DownloadsDataSource(getIt()));
  getIt.registerLazySingleton<DownloadsRepository>(
    () => DownloadsRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => WatchDownloadsUseCase(getIt()));
  getIt.registerLazySingleton(() => PauseDownloadUseCase(getIt()));
  getIt.registerLazySingleton(() => ResumeDownloadUseCase(getIt()));
  getIt.registerLazySingleton(() => DeleteDownloadUseCase(getIt()));
  getIt.registerLazySingleton(() => OpenDownloadUseCase(getIt()));
  getIt.registerLazySingleton(() => ShareDownloadUseCase(getIt()));
  getIt.registerFactory(
    () => DownloadsCubit(getIt(), getIt(), getIt(), getIt(), getIt(), getIt()),
  );
}

void _linkError() {
  getIt.registerLazySingleton(() => LinkErrorDataSource(getIt()));
  getIt.registerLazySingleton<LinkErrorRepository>(
    () => LinkErrorRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => UpdateDownloaderUseCase(getIt()));
  getIt.registerFactory(() => LinkErrorCubit(getIt()));
}

void _mainShell() {
  getIt.registerLazySingleton(() => MainShellDataSource(getIt()));
  getIt.registerLazySingleton<MainShellRepository>(
    () => MainShellRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => WatchSharedLinksUseCase(getIt()));
  getIt.registerFactory(() => MainShellCubit(getIt()));
}
