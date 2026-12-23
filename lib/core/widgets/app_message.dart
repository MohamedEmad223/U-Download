import 'package:material_ui/material_ui.dart';

/// Shows a short note at the bottom of the screen.
void showAppMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Waits for an action and shows its error, if it has one.
Future<void> showErrorIfAny(
  BuildContext context,
  Future<String?> action,
) async {
  final error = await action;
  if (error != null && context.mounted) showAppMessage(context, error);
}
