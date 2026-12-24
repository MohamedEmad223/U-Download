import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection.dart';
import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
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
    // These cubits sit above MaterialApp because every screen uses them.
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ThemeCubit>()),
        BlocProvider(create: (_) => getIt<DownloadsCubit>()),
        BlocProvider(create: (_) => getIt<MainShellCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) => MaterialApp(
          title: 'UDownload',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          initialRoute: AppRoutes.shell,
          onGenerateRoute: AppRouter.onGenerateRoute,
          builder: (context, child) => _StatusBarStyle(child: child!),
        ),
      ),
    );
  }
}

/// Keeps the status bar icons readable on screens without an app bar.
class _StatusBarStyle extends StatelessWidget {
  const _StatusBarStyle({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: brightness,
        statusBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: child,
    );
  }
}
