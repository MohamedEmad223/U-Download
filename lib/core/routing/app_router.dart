import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/about/presentation/screens/about_screen.dart';
import '../../features/choose_format/presentation/bloc/choose_format_cubit.dart';
import '../../features/choose_format/presentation/screens/choose_format_screen.dart';
import '../../features/link_error/presentation/bloc/link_error_cubit.dart';
import '../../features/link_error/presentation/screens/link_error_screen.dart';
import '../../features/main_shell/presentation/screens/main_shell_screen.dart';
import '../di/injection.dart';
import 'app_routes.dart';
import 'link_error_args.dart';

class AppRouter {
  const AppRouter._();

  static Route<void> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.chooseFormat => _chooseFormat(settings.arguments),
      AppRoutes.linkError => _linkError(settings.arguments),
      AppRoutes.about => const AboutScreen(),
      _ => const MainShellScreen(),
    };
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }

  static Widget _chooseFormat(Object? arguments) {
    final link = arguments is String ? arguments : '';
    return BlocProvider(
      create: (_) => getIt<ChooseFormatCubit>()..load(link),
      child: ChooseFormatScreen(link: link),
    );
  }

  static Widget _linkError(Object? arguments) {
    final args = arguments is LinkErrorArgs
        ? arguments
        : const LinkErrorArgs(
            link: '',
            message: 'This link could not be read.',
          );
    return BlocProvider(
      create: (_) => getIt<LinkErrorCubit>(),
      child: LinkErrorScreen(args: args),
    );
  }
}
