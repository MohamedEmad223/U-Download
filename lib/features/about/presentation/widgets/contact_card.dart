import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/about_info.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({super.key});

  @override
  Widget build(BuildContext context) {
    final whatsapp = AboutInfo.phone.replaceAll(RegExp(r'[^0-9]'), '');
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        child: Column(
          children: [
            _InfoRow(
              label: 'Email',
              value: AboutInfo.email,
              uri: Uri(scheme: 'mailto', path: AboutInfo.email),
            ),
            const _RowDivider(),
            _InfoRow(
              label: 'WhatsApp',
              value: AboutInfo.phone,
              uri: Uri.parse('https://wa.me/$whatsapp'),
            ),
            const _RowDivider(),
            _InfoRow(
              label: 'GitHub',
              value: 'MohamedEmad223',
              uri: Uri.parse(AboutInfo.github),
            ),
            const _RowDivider(),
            _InfoRow(
              label: 'LinkedIn',
              value: 'mohamed-emad22',
              uri: Uri.parse(AboutInfo.linkedin),
            ),
            const _RowDivider(),
            _InfoRow(
              label: 'Facebook',
              value: 'Mohamed Emad',
              uri: Uri.parse(AboutInfo.facebook),
            ),
            const _RowDivider(),
            _InfoRow(
              label: 'Instagram',
              value: '@mohamedemadx22',
              uri: Uri.parse(AboutInfo.instagram),
            ),
            const _RowDivider(),
            const _InfoRow(label: 'Version', value: AboutInfo.version),
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, color: AppColors.track);
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.uri});

  final String label;
  final String value;
  final Uri? uri;

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(uri!, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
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
              style: uri == null
                  ? AppTextStyles.muted
                  : AppTextStyles.muted.copyWith(color: AppColors.green),
            ),
          ),
        ],
      ),
    );
    if (uri == null) return row;
    return InkWell(onTap: () => _open(context), child: row);
  }
}
