import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/thumbnail_box.dart';

class FinishedItemTile extends StatelessWidget {
  const FinishedItemTile({
    super.key,
    required this.item,
    required this.onDelete,
  });

  final DownloadItemEntity item;
  final VoidCallback onDelete;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this file?'),
        content: Text('"${item.title}" will be removed from your downloads.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) onDelete();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ThumbnailBox(
          seed: item.thumbnailSeed,
          isAudio: item.isAudio,
          width: 64,
          height: 56,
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
                style: AppTextStyles.itemTitle.copyWith(color: AppColors.green),
              ),
              const SizedBox(height: 2),
              Text(item.detailsLabel, style: AppTextStyles.muted),
            ],
          ),
        ),
        PopupMenuButton<String>(
          tooltip: 'More options',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: const Icon(Icons.more_vert_rounded),
          onSelected: (_) => _confirmDelete(context),
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'delete', height: 48, child: Text('Delete')),
          ],
        ),
      ],
    );
  }
}
