import 'package:material_ui/material_ui.dart';

import '../theme/app_style.dart';

/// White round back button used on pushed screens.
class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton(
        tooltip: 'Back',
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        style: IconButton.styleFrom(
          backgroundColor: context.style.card,
          foregroundColor: context.style.text,
          fixedSize: const Size(44, 44),
        ),
        icon: const Icon(Icons.chevron_left_rounded, size: 28),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}
