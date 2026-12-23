import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/about_info.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        child: Column(
          children: [
            _InfoRow(label: 'Email', value: AboutInfo.email),
            Divider(height: 1, color: AppColors.track),
            _InfoRow(label: 'Website', value: AboutInfo.website),
            Divider(height: 1, color: AppColors.track),
            _InfoRow(label: 'Version', value: AboutInfo.version),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Text(
            label,
            style: AppTextStyles.itemTitle.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTextStyles.muted,
            ),
          ),
        ],
      ),
    );
  }
}
