import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Text(
            'UDownload',
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.green,
            ),
          ),
        ),
        IconButton(
          tooltip: 'About',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          style: IconButton.styleFrom(
            backgroundColor: AppColors.card,
            foregroundColor: AppColors.text,
            fixedSize: const Size(44, 44),
            side: const BorderSide(color: AppColors.track),
          ),
          icon: const Icon(Icons.info_outline_rounded, size: 22),
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.about),
        ),
      ],
    );
  }
}
