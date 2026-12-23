import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/thumbnail_box.dart';

enum _FinishedAction { play, share, delete }

class FinishedItemTile extends StatelessWidget {
  const FinishedItemTile({
    super.key,
    required this.item,
    required this.onPlay,
    required this.onShare,
    required this.onDelete,
  });

  final DownloadItemEntity item;
  final VoidCallback onPlay;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this file?'),
        content: Text('"${item.title}" will be removed from your phone.'),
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

  void _onSelected(BuildContext context, _FinishedAction action) {
    switch (action) {
      case _FinishedAction.play:
        onPlay();
      case _FinishedAction.share:
        onShare();
      case _FinishedAction.delete:
        _confirmDelete(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPlay,
      child: Row(
        children: [
          ThumbnailBox(
            seed: item.thumbnailSeed,
            isAudio: item.isAudio,
            imageUrl: item.thumbnailUrl,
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
                  style: AppTextStyles.itemTitle.copyWith(
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(height: 2),
                Text(item.detailsLabel, style: AppTextStyles.muted),
              ],
            ),
          ),
          PopupMenuButton<_FinishedAction>(
            tooltip: 'More options',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (action) => _onSelected(context, action),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _FinishedAction.play,
                height: 48,
                child: Text('Play'),
              ),
              PopupMenuItem(
                value: _FinishedAction.share,
                height: 48,
                child: Text('Share'),
              ),
              PopupMenuItem(
                value: _FinishedAction.delete,
                height: 48,
                child: Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
