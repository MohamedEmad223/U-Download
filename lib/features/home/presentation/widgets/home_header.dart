import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/about_info.dart';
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
        Tooltip(
          message: 'About',
          child: InkResponse(
            radius: 28,
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.mint,
                // The photo is shown 44 px wide, so decode it at that size
                // instead of its full resolution.
                backgroundImage: ResizeImage(
                  const AssetImage(AboutInfo.photoAsset),
                  width: (44 * MediaQuery.devicePixelRatioOf(context)).round(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
