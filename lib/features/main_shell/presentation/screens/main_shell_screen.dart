import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../app_update/presentation/bloc/app_update_cubit.dart';
import '../../../app_update/presentation/widgets/update_dialog.dart';
import '../../../downloads/presentation/screens/downloads_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../bloc/main_shell_cubit.dart';
import '../bloc/main_shell_state.dart';
import '../widgets/shell_bottom_bar.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late final AppUpdateCubit _update = getIt<AppUpdateCubit>();
  StreamSubscription<Object?>? _updateSub;

  @override
  void dispose() {
    _updateSub?.cancel();
    _update.close();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _updateSub = _update.stream.listen((info) {
      if (info != null && mounted) showUpdateDialog(context, info);
    });
    _update.check();
    // A link may have arrived before this screen was ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openSharedLink(context.read<MainShellCubit>().state);
    });
  }

  void _openSharedLink(MainShellState state) {
    final link = state.sharedLink;
    if (link == null) return;
    context.read<MainShellCubit>().sharedLinkHandled();
    Navigator.of(context).pushNamed(AppRoutes.chooseFormat, arguments: link);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MainShellCubit, MainShellState>(
      listenWhen: (previous, current) => current.sharedLink != null,
      // Only a tab change needs a new Scaffold; a shared link does not.
      buildWhen: (previous, current) => previous.tabIndex != current.tabIndex,
      listener: (context, state) => _openSharedLink(state),
      builder: (context, state) {
        return Scaffold(
          extendBody: true,
          body: SafeArea(
            bottom: false,
            child: IndexedStack(
              index: state.tabIndex,
              children: const [HomeScreen(), DownloadsScreen()],
            ),
          ),
          bottomNavigationBar: ShellBottomBar(
            selectedIndex: state.tabIndex,
            onSelected: context.read<MainShellCubit>().selectTab,
          ),
        );
      },
    );
  }
}
