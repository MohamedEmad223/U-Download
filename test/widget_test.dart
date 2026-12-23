import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:u_download/main.dart';

void main() {
  testWidgets('enter a link, start a download, pause and resume it', (
    tester,
  ) async {
    await tester.pumpWidget(const UDownloadApp());

    await tester.enterText(
      find.byType(TextField),
      'https://example.com/watch?v=123',
    );
    await tester.tap(find.text('Paste and continue'));
    await tester.pumpAndSettle();

    expect(find.text('Save as'), findsOneWidget);
    expect(find.text('Download video, 76 MB'), findsOneWidget);

    await tester.tap(find.text('Download video, 76 MB'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('Pause'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Pause'));
    await tester.pump();

    final pausedText = find.textContaining('Paused at');
    expect(pausedText, findsOneWidget);
    final percent = tester.widget<Text>(pausedText).data;

    await tester.pump(const Duration(seconds: 2));
    expect(tester.widget<Text>(pausedText).data, percent);

    await tester.tap(find.text('Resume'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pause'), findsOneWidget);
    expect(find.textContaining('Paused at'), findsNothing);

    // Remove the app so the fake progress timer is cancelled.
    await tester.pumpWidget(const SizedBox());
  });
}
