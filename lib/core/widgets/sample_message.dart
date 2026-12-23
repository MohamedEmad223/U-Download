import 'package:material_ui/material_ui.dart';

/// Shows a short note for buttons that have no real feature yet.
void showSampleMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}
