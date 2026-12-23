import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/downloads/presentation/bloc/downloads_cubit.dart';
import 'features/main_shell/presentation/bloc/main_shell_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const UDownloadApp());
}

class UDownloadApp extends StatelessWidget {
  const UDownloadApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Both cubits sit above MaterialApp because every screen uses them.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<DownloadsCubit>()),
        BlocProvider(create: (_) => getIt<MainShellCubit>()),
      ],
      child: MaterialApp(
        title: 'UDownload',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        initialRoute: AppRoutes.shell,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
