import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/entities/download_item_entity.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../downloads/presentation/bloc/downloads_cubit.dart';
import '../../../downloads/presentation/bloc/downloads_state.dart';
import '../../../main_shell/presentation/bloc/main_shell_cubit.dart';
import 'recent_item_tile.dart';

List<DownloadItemEntity> _recent(DownloadsState state) =>
    state is DownloadsLoaded ? state.finished.take(3).toList() : const [];

class RecentSection extends StatelessWidget {
  const RecentSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DownloadsCubit, DownloadsState>(
      // Home stays alive behind the Downloads tab, so without this it would
      // rebuild on every progress tick for a list that did not change.
      buildWhen: (a, b) => !listEquals(_recent(a), _recent(b)),
      builder: (context, state) {
        final items = _recent(state);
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
                  onPressed: () => context.read<MainShellCubit>().selectTab(
                    MainShellCubit.downloadsTab,
                  ),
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
