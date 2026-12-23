import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/link_error_args.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/round_back_button.dart';
import '../../../../core/widgets/yellow_button.dart';
import '../bloc/link_error_cubit.dart';
import '../bloc/link_error_state.dart';
import '../widgets/broken_link_picture.dart';
import '../widgets/error_tips_card.dart';

class LinkErrorScreen extends StatelessWidget {
  const LinkErrorScreen({super.key, required this.args});

  final LinkErrorArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LinkErrorCubit, LinkErrorState>(
      // After an update, read the same link again.
      listener: (context, state) {
        if (state is LinkErrorUpdated) {
          Navigator.of(
            context,
          ).pushReplacementNamed(AppRoutes.chooseFormat, arguments: args.link);
        }
      },
      builder: (context, state) {
        final updating =
            state is LinkErrorUpdating || state is LinkErrorUpdated;
        final updateFailure = state is LinkErrorIdle
            ? state.updateFailure
            : null;
        return Scaffold(
          appBar: AppBar(leading: const RoundBackButton()),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppTheme.pagePadding),
                    children: [
                      const BrokenLinkPicture(),
                      const SizedBox(height: 20),
                      const Text(
                        "This link can't be saved",
                        style: AppTextStyles.heading,
                      ),
                      const SizedBox(height: 6),
                      Text(args.message, style: AppTextStyles.muted),
                      if (updateFailure != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Could not update: $updateFailure',
                          style: AppTextStyles.muted.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      const ErrorTipsCard(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Column(
                    children: [
                      if (updating) ...[
                        const LinearProgressIndicator(),
                        const SizedBox(height: 12),
                      ],
                      YellowButton(
                        label: 'Try another link',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(height: 4),
                      TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: AppColors.green,
                          textStyle: AppTextStyles.button,
                        ),
                        onPressed: updating
                            ? null
                            : context.read<LinkErrorCubit>().updateDownloader,
                        child: Text(
                          updating ? 'Updating...' : 'Update downloader',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
