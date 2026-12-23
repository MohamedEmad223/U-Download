import 'package:material_ui/material_ui.dart';

import '../../../../core/sample/sample_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'recent_item_tile.dart';

class RecentSection extends StatelessWidget {
  const RecentSection({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = SampleScope.of(context);
    return ListenableBuilder(
      listenable: scope.store,
      builder: (context, _) {
        final items = scope.store.finished.take(3).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Recent', style: AppTextStyles.heading),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: AppColors.green,
                    textStyle: AppTextStyles.button,
                  ),
                  onPressed: () => scope.tabIndex.value = 1,
                  child: const Text('See all'),
                ),
              ],
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Files you save will show up here.',
                  style: AppTextStyles.muted,
                ),
              )
            else
              for (final item in items) ...[
                RecentItemTile(item: item),
                const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
  }
}
