import 'package:flutter/foundation.dart' show listEquals;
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

List<DownloadItemEntity> _activeOf(DownloadsState s) =>
    s is DownloadsLoaded ? s.active : const [];

List<DownloadItemEntity> _finishedOf(DownloadsState s) =>
    s is DownloadsLoaded ? s.finished : const [];

class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen> {
  DownloadFilter _filter = DownloadFilter.all;

  @override
  Widget build(BuildContext context) {
    final pad = AppTheme.pagePadding;
    // Slivers build only the rows that are on screen. The old ListView(children)
    // built every row, even the ones far below the screen.
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(pad, pad, pad, 0),
          sliver: const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text('Downloads', style: AppTextStyles.screenTitle),
            ),
          ),
        ),
        const _ErrorSliver(),
        const _ActiveSliver(),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          sliver: SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: DownloadFilterBar(
                selected: _filter,
                onChanged: (value) => setState(() => _filter = value),
              ),
            ),
          ),
        ),
        _FinishedSliver(filter: _filter),
        SliverToBoxAdapter(
          child: SizedBox(height: pad + MediaQuery.paddingOf(context).bottom),
        ),
      ],
    );
  }
}

/// Rebuilds only when the error message changes.
class _ErrorSliver extends StatelessWidget {
  const _ErrorSliver();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<DownloadsCubit, DownloadsState, String?>(
      selector: (state) => state is DownloadsError ? state.message : null,
      builder: (context, message) {
        if (message == null) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
          sliver: SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(message, style: AppTextStyles.muted),
            ),
          ),
        );
      },
    );
  }
}

/// Progress arrives here several times a second, so this is the only part
/// of the screen that rebuilds for it.
class _ActiveSliver extends StatelessWidget {
  const _ActiveSliver();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DownloadsCubit>();
    return BlocBuilder<DownloadsCubit, DownloadsState>(
      buildWhen: (a, b) => !listEquals(_activeOf(a), _activeOf(b)),
      builder: (context, state) {
        final active = _activeOf(state);
        if (active.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }
        return SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppTheme.pagePadding,
            0,
            AppTheme.pagePadding,
            8,
          ),
          sliver: SliverList.builder(
            itemCount: active.length,
            findChildIndexCallback: (key) {
              final id = (key as ValueKey<String>).value;
              final index = active.indexWhere((item) => item.id == id);
              return index < 0 ? null : index;
            },
            itemBuilder: (context, index) {
              final item = active[index];
              return Padding(
                key: ValueKey(item.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: ActiveDownloadCard(
                  item: item,
                  onPauseResume: () => showErrorIfAny(
                    context,
                    item.isPaused || item.isFailed
                        ? cubit.resume(item.id)
                        : cubit.pause(item.id),
                  ),
                  onCancel: () =>
                      showErrorIfAny(context, cubit.delete(item.id)),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

/// Finished files do not change while something else downloads, so this
/// list is left alone while progress ticks by.
class _FinishedSliver extends StatelessWidget {
  const _FinishedSliver({required this.filter});

  final DownloadFilter filter;

  bool _matches(DownloadItemEntity item) => switch (filter) {
    DownloadFilter.all => true,
    DownloadFilter.video => !item.isAudio,
    DownloadFilter.audio => item.isAudio,
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DownloadsCubit>();
    return BlocBuilder<DownloadsCubit, DownloadsState>(
      buildWhen: (a, b) => !listEquals(_finishedOf(a), _finishedOf(b)),
      builder: (context, state) {
        final finished = _finishedOf(state).where(_matches).toList();
        if (finished.isEmpty) {
          return SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
            sliver: SliverToBoxAdapter(child: EmptyDownloads(filter: filter)),
          );
        }
        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
          sliver: SliverList.builder(
            itemCount: finished.length,
            findChildIndexCallback: (key) {
              final id = (key as ValueKey<String>).value;
              final index = finished.indexWhere((item) => item.id == id);
              return index < 0 ? null : index;
            },
            itemBuilder: (context, index) {
              final item = finished[index];
              return Padding(
                key: ValueKey(item.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: FinishedItemTile(
                  item: item,
                  onPlay: () => showErrorIfAny(context, cubit.play(item)),
                  onShare: () => showErrorIfAny(context, cubit.share(item)),
                  onDelete: () =>
                      showErrorIfAny(context, cubit.delete(item.id)),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
