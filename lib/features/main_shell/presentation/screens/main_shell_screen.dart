import 'package:material_ui/material_ui.dart';

import '../../../../core/sample/sample_scope.dart';
import '../../../downloads/presentation/screens/downloads_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../widgets/shell_bottom_bar.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tabIndex = SampleScope.of(context).tabIndex;
    return ValueListenableBuilder<int>(
      valueListenable: tabIndex,
      builder: (context, index, _) {
        return Scaffold(
          body: SafeArea(
            child: IndexedStack(
              index: index,
              children: const [HomeScreen(), DownloadsScreen()],
            ),
          ),
          bottomNavigationBar: ShellBottomBar(
            selectedIndex: index,
            onSelected: (value) => tabIndex.value = value,
          ),
        );
      },
    );
  }
}
