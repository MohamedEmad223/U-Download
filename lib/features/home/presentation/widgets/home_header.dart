import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/about_info.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_style.dart';
import '../../../../core/theme/theme_cubit.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(
          child: Text(
            'UDownload',
            style: TextStyle(
              fontFamily: AppStyle.fontFamily,
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: context.style.accent,
            ),
          ),
        ),
        IconButton(
          tooltip: isDark ? 'Light theme' : 'Dark theme',
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          color: context.style.accent,
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          onPressed: () => context.read<ThemeCubit>().toggle(brightness),
        ),
        const SizedBox(width: 4),
        Tooltip(
          message: 'About',
          child: InkResponse(
            radius: 28,
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: context.style.mint,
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
