import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_style.dart';
import '../../../../core/widgets/yellow_button.dart';
import '../../domain/app_update_info.dart';

Future<void> showUpdateDialog(BuildContext context, AppUpdateInfo info) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: context.style.card,
      title: Text('Update available', style: context.style.screenTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version ${info.version} is ready to download.'),
            if (info.notes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                info.notes,
                style: TextStyle(color: context.style.mutedText),
              ),
            ],
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        YellowButton(
          label: 'Update',
          icon: Icons.download_rounded,
          onPressed: () {
            launchUrl(
              Uri.parse(info.url),
              mode: LaunchMode.externalApplication,
            );
            Navigator.of(dialogContext).pop();
          },
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Later'),
        ),
      ],
    ),
  );
}
