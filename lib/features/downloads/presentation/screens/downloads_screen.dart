import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/sample/sample_scope.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/active_download_card.dart';
import '../widgets/download_filter_bar.dart';
import '../widgets/empty_downloads.dart';
import '../widgets/finished_item_tile.dart';

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  DownloadFilter _filter = DownloadFilter.all;

  bool _matches(DownloadItemEntity item) => switch (_filter) {
    DownloadFilter.all => true,
    DownloadFilter.video => !item.isAudio,
    DownloadFilter.audio => item.isAudio,
  };

  @override
  Widget build(BuildContext context) {
    final store = SampleScope.of(context).store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final active = store.active;
        final finished = store.finished.where(_matches).toList();
        return ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding),
          children: [
            const Text('Downloads', style: AppTextStyles.screenTitle),
            const SizedBox(height: 16),
            for (final item in active) ...[
              ActiveDownloadCard(
                item: item,
                onPauseResume: () => item.isPaused
                    ? store.resume(item.id)
                    : store.pause(item.id),
                onCancel: () => store.cancel(item.id),
              ),
              const SizedBox(height: 12),
            ],
            if (active.isNotEmpty) const SizedBox(height: 8),
            DownloadFilterBar(
              selected: _filter,
              onChanged: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 16),
            if (finished.isEmpty)
              EmptyDownloads(filter: _filter)
            else
              for (final item in finished) ...[
                FinishedItemTile(
                  item: item,
                  onDelete: () => store.delete(item.id),
                ),
                const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
  }
}
