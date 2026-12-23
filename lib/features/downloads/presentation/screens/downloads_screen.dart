import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_message.dart';
import '../bloc/downloads_cubit.dart';
import '../bloc/downloads_state.dart';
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
    final cubit = context.read<DownloadsCubit>();
    return BlocBuilder<DownloadsCubit, DownloadsState>(
      builder: (context, state) {
        final active = state is DownloadsLoaded
            ? state.active
            : const <DownloadItemEntity>[];
        final finished = state is DownloadsLoaded
            ? state.finished.where(_matches).toList()
            : const <DownloadItemEntity>[];
        return ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding).copyWith(
            bottom: AppTheme.pagePadding + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            const Text('Downloads', style: AppTextStyles.screenTitle),
            const SizedBox(height: 16),
            if (state is DownloadsError) ...[
              Text(state.message, style: AppTextStyles.muted),
              const SizedBox(height: 16),
            ],
            for (final item in active) ...[
              ActiveDownloadCard(
                item: item,
                onPauseResume: () => showErrorIfAny(
                  context,
                  item.isPaused || item.isFailed
                      ? cubit.resume(item.id)
                      : cubit.pause(item.id),
                ),
                onCancel: () => showErrorIfAny(context, cubit.delete(item.id)),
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
                  onPlay: () => showErrorIfAny(context, cubit.play(item)),
                  onShare: () => showErrorIfAny(context, cubit.share(item)),
                  onDelete: () =>
                      showErrorIfAny(context, cubit.delete(item.id)),
                ),
                const SizedBox(height: 12),
              ],
          ],
        );
      },
    );
  }
}
