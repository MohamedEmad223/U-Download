import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/theme/app_style.dart';
import '../../../../core/theme/app_theme.dart';
import 'failed_download_card.dart';

class ActiveDownloadCard extends StatelessWidget {
  const ActiveDownloadCard({
    super.key,
    required this.item,
    required this.onPauseResume,
    required this.onCancel,
  });

  final DownloadItemEntity item;
  final VoidCallback onPauseResume;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    if (item.isFailed) {
      return FailedDownloadCard(
        item: item,
        onRetry: onPauseResume,
        onCancel: onCancel,
      );
    }
    final stopped = item.isPaused;
    const onGreen = TextStyle(
      fontFamily: AppStyle.fontFamily,
      color: AppStyle.onGreen,
    );
    return Card(
      color: AppStyle.brandGreen,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: onGreen.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.statusText,
              style: onGreen.copyWith(
                fontSize: 14,
                color: AppStyle.onGreenMuted,
              ),
            ),
            const SizedBox(height: 12),
            // Own layer: a progress tick repaints just the bar, not the card.
            RepaintBoundary(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: item.isFinishing ? null : item.progress,
                  minHeight: 10,
                  backgroundColor: AppStyle.trackOnGreen,
                  color: stopped ? AppStyle.pausedBar : AppStyle.yellow,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _CardButton(
                    label: stopped ? 'Resume' : 'Pause',
                    icon: stopped
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    background: AppStyle.onGreen,
                    foreground: AppStyle.darkGreen,
                    onPressed: item.isFinishing ? null : onPauseResume,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CardButton(
                    label: 'Cancel',
                    background: AppStyle.darkGreen,
                    foreground: AppStyle.onGreen,
                    onPressed: onCancel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: icon == null ? null : Icon(icon, size: 20),
      label: Text(label),
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: background,
        foregroundColor: foreground,
        textStyle: context.style.button,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
