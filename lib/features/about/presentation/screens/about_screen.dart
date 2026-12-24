import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/about_info.dart';
import '../../../../core/theme/app_style.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/round_back_button.dart';
import '../widgets/contact_card.dart';
import '../widgets/profile_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        leading: const RoundBackButton(),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  const ProfileCard(),
                  const SizedBox(height: 16),
                  const ContactCard(),
                  const SizedBox(height: 16),
                  Text(AboutInfo.permissionNote, style: context.style.muted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
