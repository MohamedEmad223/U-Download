import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubit/safe_emit.dart';
import '../../domain/usecases/update_downloader_usecase.dart';
import 'link_error_state.dart';

class LinkErrorCubit extends Cubit<LinkErrorState> with SafeEmit {
  final UpdateDownloaderUseCase _updateDownloader;

  LinkErrorCubit(this._updateDownloader) : super(const LinkErrorIdle());

  Future<void> updateDownloader() async {
    if (state is LinkErrorUpdating) return;
    safeEmit(const LinkErrorUpdating());
    final result = await _updateDownloader();
    result.when(
      success: (_) => safeEmit(const LinkErrorUpdated()),
      failure: (error) => safeEmit(LinkErrorIdle(updateFailure: error.message)),
    );
  }
}
