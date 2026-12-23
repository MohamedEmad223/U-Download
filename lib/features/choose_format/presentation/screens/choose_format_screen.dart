import 'package:material_ui/material_ui.dart';

import '../../../../core/sample/sample_data.dart';
import '../../../../core/sample/sample_scope.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/round_back_button.dart';
import '../../../../core/widgets/yellow_button.dart';
import '../widgets/format_options_card.dart';
import '../widgets/kind_switch.dart';
import '../widgets/video_summary.dart';

class ChooseFormatScreen extends StatefulWidget {
  const ChooseFormatScreen({super.key, required this.link});

  final String link;

  @override
  State<ChooseFormatScreen> createState() => _ChooseFormatScreenState();
}

class _ChooseFormatScreenState extends State<ChooseFormatScreen> {
  bool _isAudio = false;
  int _selected = 1; // Balanced

  List<SampleFormatOption> get _options =>
      _isAudio ? SampleData.audioOptions : SampleData.videoOptions;

  void _startDownload() {
    final scope = SampleScope.of(context);
    scope.store.start(isAudio: _isAudio, option: _options[_selected]);
    scope.tabIndex.value = 1;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final option = _options[_selected];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Save as'),
        leading: const RoundBackButton(),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding),
                children: [
                  const VideoSummary(),
                  const SizedBox(height: 20),
                  KindSwitch(
                    isAudio: _isAudio,
                    onChanged: (value) => setState(() => _isAudio = value),
                  ),
                  const SizedBox(height: 16),
                  FormatOptionsCard(
                    options: _options,
                    selected: _selected,
                    onSelected: (i) => setState(() => _selected = i),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: YellowButton(
                label:
                    'Download ${_isAudio ? 'audio' : 'video'}, '
                    '${option.sizeMb} MB',
                icon: Icons.download_rounded,
                onPressed: _startDownload,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
