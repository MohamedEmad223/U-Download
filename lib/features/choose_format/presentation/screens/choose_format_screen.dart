import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/link_error_args.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_message.dart';
import '../../../../core/widgets/round_back_button.dart';
import '../../../../core/widgets/yellow_button.dart';
import '../../../main_shell/presentation/bloc/main_shell_cubit.dart';
import '../bloc/choose_format_cubit.dart';
import '../bloc/choose_format_state.dart';
import '../widgets/format_options_card.dart';
import '../widgets/kind_switch.dart';
import '../widgets/video_summary.dart';

class ChooseFormatScreen extends StatelessWidget {
  const ChooseFormatScreen({super.key, required this.link});

  final String link;

  void _onChange(BuildContext context, ChooseFormatState state) {
    switch (state) {
      case ChooseFormatStarted():
        context.read<MainShellCubit>().selectTab(MainShellCubit.downloadsTab);
        Navigator.of(context).popUntil((route) => route.isFirst);
      case ChooseFormatError(:final message):
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.linkError,
          arguments: LinkErrorArgs(link: link, message: message),
        );
      case ChooseFormatLoaded(:final notice?):
        showAppMessage(context, notice);
      case ChooseFormatLoading() || ChooseFormatLoaded():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChooseFormatCubit, ChooseFormatState>(
      listener: _onChange,
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Save as'),
            leading: const RoundBackButton(),
          ),
          body: SafeArea(
            child: switch (state) {
              ChooseFormatLoaded() => _Content(state: state),
              _ => const _Reading(),
            },
          ),
        );
      },
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Reading the link...', style: AppTextStyles.muted),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});

  final ChooseFormatLoaded state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChooseFormatCubit>();
    final size = state.option.sizeLabel;
    final kind = state.isAudio ? 'audio' : 'video';
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.pagePadding),
            children: [
              VideoSummary(info: state.info),
              const SizedBox(height: 20),
              if (state.info.hasVideo) ...[
                KindSwitch(
                  isAudio: state.isAudio,
                  onChanged: (value) => cubit.selectKind(isAudio: value),
                ),
                const SizedBox(height: 16),
              ],
              FormatOptionsCard(
                options: state.options,
                selected: state.selected,
                onSelected: cubit.selectOption,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: YellowButton(
            label: size == null ? 'Download $kind' : 'Download $kind, $size',
            icon: Icons.download_rounded,
            onPressed: cubit.startDownload,
          ),
        ),
      ],
    );
  }
}
