import 'package:material_ui/material_ui.dart';

import '../../features/about/presentation/screens/about_screen.dart';
import '../../features/choose_format/presentation/screens/choose_format_screen.dart';
import '../../features/link_error/presentation/screens/link_error_screen.dart';
import '../../features/main_shell/presentation/screens/main_shell_screen.dart';
import 'app_routes.dart';

class AppRouter {
  const AppRouter._();

  static Route<void> onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.chooseFormat => ChooseFormatScreen(
        link: settings.arguments is String ? settings.arguments! as String : '',
      ),
      AppRoutes.linkError => const LinkErrorScreen(),
      AppRoutes.about => const AboutScreen(),
      _ => const MainShellScreen(),
    };
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }
}
