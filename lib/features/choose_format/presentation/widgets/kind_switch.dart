import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Video / Audio switch.
class KindSwitch extends StatelessWidget {
  const KindSwitch({super.key, required this.isAudio, required this.onChanged});

  final bool isAudio;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: false, label: Text('Video')),
          ButtonSegment(value: true, label: Text('Audio')),
        ],
        selected: {isAudio},
        onSelectionChanged: (value) => onChanged(value.first),
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: AppColors.track,
          foregroundColor: AppColors.mutedText,
          selectedBackgroundColor: AppColors.card,
          selectedForegroundColor: AppColors.text,
          side: BorderSide.none,
          textStyle: AppTextStyles.button,
        ),
      ),
    );
  }
}
