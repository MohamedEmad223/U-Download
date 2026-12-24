import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_style.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/home_header.dart';
import '../widgets/link_input_card.dart';
import '../widgets/recent_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding).copyWith(
        bottom: AppTheme.pagePadding + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        const HomeHeader(),
        const SizedBox(height: 24),
        Text('Paste a link to save it', style: context.style.screenTitle),
        const SizedBox(height: 16),
        const LinkInputCard(),
        const SizedBox(height: 28),
        const RecentSection(),
      ],
    );
  }
}
