import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/round_back_button.dart';
import '../../../../core/widgets/sample_message.dart';
import '../../../../core/widgets/yellow_button.dart';
import '../widgets/broken_link_picture.dart';
import '../widgets/error_tips_card.dart';

class LinkErrorScreen extends StatelessWidget {
  const LinkErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const RoundBackButton()),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  const BrokenLinkPicture(),
                  const SizedBox(height: 20),
                  const Text(
                    "This link can't be saved",
                    style: AppTextStyles.heading,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'The video may be private, removed or protected by the '
                    'site.',
                    style: AppTextStyles.muted,
                  ),
                  const SizedBox(height: 16),
                  const ErrorTipsCard(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                children: [
                  YellowButton(
                    label: 'Try another link',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: AppColors.green,
                      textStyle: AppTextStyles.button,
                    ),
                    onPressed: () => showSampleMessage(
                      context,
                      'Updating the downloader comes later.',
                    ),
                    child: const Text('Update downloader'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
