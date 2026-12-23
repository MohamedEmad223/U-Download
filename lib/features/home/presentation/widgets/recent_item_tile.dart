import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_message.dart';
import '../../../../core/widgets/thumbnail_box.dart';
import '../../../downloads/presentation/bloc/downloads_cubit.dart';

class RecentItemTile extends StatelessWidget {
  const RecentItemTile({super.key, required this.item});

  final DownloadItemEntity item;

  @override
  Widget build(BuildContext context) {
    return Row(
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
                style: AppTextStyles.itemTitle.copyWith(color: AppColors.green),
              ),
              const SizedBox(height: 2),
              Text(
                item.shortDetails,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.muted,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Play',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.mint,
            foregroundColor: AppColors.darkGreen,
            fixedSize: const Size(44, 44),
          ),
          icon: const Icon(Icons.play_arrow_rounded),
          onPressed: () => showErrorIfAny(
            context,
            context.read<DownloadsCubit>().play(item),
          ),
        ),
      ],
    );
  }
}
