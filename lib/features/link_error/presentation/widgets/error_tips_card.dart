import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';

class ErrorTipsCard extends StatelessWidget {
  const ErrorTipsCard({super.key});

  static const List<String> _tips = [
    'Open the link and check that it plays',
    'Copy the link again from the Share button',
    'Update the downloader if it still fails',
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pagePadding),
        child: Column(
          children: [
            for (final tip in _tips)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 8, right: 12),
                      child: CircleAvatar(
                        radius: 3,
                        backgroundColor: AppColors.green,
                      ),
                    ),
                    Expanded(child: Text(tip, style: AppTextStyles.body)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
