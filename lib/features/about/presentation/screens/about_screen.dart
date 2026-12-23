import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/about_info.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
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
                children: const [
                  ProfileCard(),
                  SizedBox(height: 16),
                  ContactCard(),
                  SizedBox(height: 16),
                  Text(AboutInfo.permissionNote, style: AppTextStyles.muted),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: AppColors.mint,
                  foregroundColor: AppColors.darkGreen,
                  textStyle: AppTextStyles.button,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                  ),
                ),
                onPressed: () => showLicensePage(
                  context: context,
                  applicationName: 'UDownload',
                  applicationVersion: AboutInfo.version,
                ),
                child: const Text('Open-source licenses'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
