import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/error/api_error_handler.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/yellow_button.dart';

/// A download that stopped. It says what happened in plain words and
/// offers to try again.
class FailedDownloadCard extends StatelessWidget {
  const FailedDownloadCard({
    super.key,
    required this.item,
    required this.onRetry,
    required this.onCancel,
  });

  final DownloadItemEntity item;
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  String get _headline => item.percent >= 100
      ? "This file couldn't be saved"
      : 'Stopped at ${item.percent}%';

  String get _reason {
    final message = item.errorMessage;
    if (message.isEmpty || message == ApiErrorHandler.generic) {
      return 'Something interrupted the download. Your progress is kept, '
          'so you can pick up where it stopped.';
    }
    return message;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.itemTitle.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _headline,
                        style: AppTextStyles.muted.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(_reason, style: AppTextStyles.muted),
            const SizedBox(height: 16),
            YellowButton(
              label: 'Try again',
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: AppColors.mutedText,
                  textStyle: AppTextStyles.button,
                ),
                onPressed: onCancel,
                child: const Text('Remove'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
