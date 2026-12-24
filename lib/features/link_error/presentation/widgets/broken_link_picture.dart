import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_style.dart';
import '../../../../core/theme/app_theme.dart';

class BrokenLinkPicture extends StatelessWidget {
  const BrokenLinkPicture({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Broken link',
      child: Container(
        height: 190,
        decoration: BoxDecoration(
          color: context.style.track,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.link_off_rounded, size: 96, color: context.style.accent),
            const Positioned(
              top: 44,
              right: 120,
              child: Icon(
                Icons.flash_on_rounded,
                size: 28,
                color: AppStyle.yellow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
