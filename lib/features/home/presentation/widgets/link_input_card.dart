import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/link_finder.dart';
import '../../../../core/widgets/yellow_button.dart';

class LinkInputCard extends StatefulWidget {
  const LinkInputCard({super.key});

  @override
  State<LinkInputCard> createState() => _LinkInputCardState();
}

class _LinkInputCardState extends State<LinkInputCard> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    var text = _controller.text.trim();
    if (text.isEmpty) {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      text = data?.text ?? '';
    }
    if (!mounted) return;

    final link = LinkFinder.firstLink(text);
    if (link == null) {
      setState(() {
        _errorText =
            'This is not a link. Paste one that starts with http:// or '
            'https://';
      });
      return;
    }

    _controller.text = link;
    setState(() => _errorText = null);
    final route = LinkFinder.isSampleFailure(link)
        ? AppRoutes.linkError
        : AppRoutes.chooseFormat;
    Navigator.of(context).pushNamed(route, arguments: link);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Video or audio link', style: AppTextStyles.muted),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: 'https://',
                errorText: _errorText,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 16),
            YellowButton(
              label: 'Paste and continue',
              icon: Icons.content_paste_rounded,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
