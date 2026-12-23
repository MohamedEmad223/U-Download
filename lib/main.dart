import 'package:material_ui/material_ui.dart';

import 'core/routing/app_router.dart';
import 'core/routing/app_routes.dart';
import 'core/sample/sample_downloads_store.dart';
import 'core/sample/sample_scope.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const UDownloadApp());
}

class UDownloadApp extends StatefulWidget {
  const UDownloadApp({super.key});

  @override
  State<UDownloadApp> createState() => _UDownloadAppState();
}

class _UDownloadAppState extends State<UDownloadApp> {
  final SampleDownloadsStore _store = SampleDownloadsStore();
  final ValueNotifier<int> _tabIndex = ValueNotifier<int>(0);

  @override
  void dispose() {
    _store.dispose();
    _tabIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SampleScope(
      store: _store,
      tabIndex: _tabIndex,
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
