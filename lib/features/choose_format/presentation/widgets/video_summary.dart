import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_style.dart';
import '../../../../core/utils/size_format.dart';
import '../../../../core/widgets/thumbnail_box.dart';
import '../../domain/entities/media_info_entity.dart';

class VideoSummary extends StatelessWidget {
  const VideoSummary({super.key, required this.info});

  final MediaInfoEntity info;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ThumbnailBox(
            seed: 2,
            isAudio: false,
            imageUrl: info.thumbnailUrl,
            radius: 20,
          ),
        ),
        const SizedBox(height: 12),
        Text(info.title, style: context.style.itemTitle),
        if (info.seconds > 0) ...[
          const SizedBox(height: 2),
          Text(formatDuration(info.seconds), style: context.style.muted),
        ],
      ],
    );
  }
}
