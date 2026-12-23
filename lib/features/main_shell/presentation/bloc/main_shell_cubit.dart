import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/cubit/safe_emit.dart';
import '../../domain/usecases/watch_shared_links_usecase.dart';
import 'main_shell_state.dart';

class MainShellCubit extends Cubit<MainShellState> with SafeEmit {
  static const int homeTab = 0;
  static const int downloadsTab = 1;

  late final StreamSubscription<String> _shares;

  MainShellCubit(WatchSharedLinksUseCase watchSharedLinks)
    : super(const MainShellState()) {
    _shares = watchSharedLinks().listen(
      (link) =>
          safeEmit(MainShellState(tabIndex: state.tabIndex, sharedLink: link)),
      // If the hand-over fails there is simply no link to open.
      onError: (Object _) {},
    );
  }

  void selectTab(int index) {
    safeEmit(MainShellState(tabIndex: index, sharedLink: state.sharedLink));
  }

  /// Call after the shared link was opened.
  void sharedLinkHandled() {
    if (state.sharedLink == null) return;
    safeEmit(MainShellState(tabIndex: state.tabIndex));
  }

  @override
  Future<void> close() async {
    await _shares.cancel();
    return super.close();
  }
}
