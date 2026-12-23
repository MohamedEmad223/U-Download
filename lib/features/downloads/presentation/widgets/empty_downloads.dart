import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'download_filter_bar.dart';

class EmptyDownloads extends StatelessWidget {
  const EmptyDownloads({super.key, required this.filter});

  final DownloadFilter filter;

  @override
  Widget build(BuildContext context) {
    final message = filter == DownloadFilter.all
        ? 'Nothing saved yet. Paste a link on the Home tab to get started.'
        : 'No ${filter.label.toLowerCase()} files yet.';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 56, color: AppColors.green),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.muted.copyWith(fontSize: 16),
          ),
        ],
      ),
    );
  }
}
