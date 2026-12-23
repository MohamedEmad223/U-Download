import 'package:material_ui/material_ui.dart';

import '../../../../core/sample/sample_data.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/thumbnail_box.dart';

class VideoSummary extends StatelessWidget {
  const VideoSummary({super.key});

  @override
  Widget build(BuildContext context) {
    const minutes = SampleData.videoSeconds ~/ 60;
    const seconds = SampleData.videoSeconds % 60;
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ThumbnailBox(seed: 2, isAudio: false, radius: 20),
        ),
        SizedBox(height: 12),
        Text(SampleData.videoTitle, style: AppTextStyles.itemTitle),
        SizedBox(height: 2),
        Text('$minutes min $seconds sec', style: AppTextStyles.muted),
      ],
    );
  }
}
