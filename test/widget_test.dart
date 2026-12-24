import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:u_download/core/di/injection.dart';
import 'package:u_download/main.dart';

import 'support/fake_download_engine.dart';

void main() {
  late FakeDownloadEngine engine;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    engine = FakeDownloadEngine();
    await configureDependencies(engine: engine);
  });

  tearDown(() => engine.close());

  Future<void> openApp(WidgetTester tester) async {
    // A phone-sized screen, so the whole list is on screen.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const UDownloadApp());
    await tester.pumpAndSettle();
  }

  Future<void> submitLink(WidgetTester tester, String link) async {
    await tester.enterText(find.byType(TextField), link);
    await tester.tap(find.text('Paste and continue'));
    await tester.pumpAndSettle();
  }

  /// Chooses the default format and goes back to the Downloads tab.
  Future<String> startDownload(WidgetTester tester) async {
    await submitLink(tester, 'https://example.com/watch?v=123');
    await tester.tap(find.text('Download video, 54 MB'));
    await tester.pumpAndSettle();
    return engine.list.first['id'] as String;
  }

  /// Lets a change from the engine reach the screen.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  Future<void> closeApp(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  testWidgets('shows the real title, length, qualities and sizes', (
    tester,
  ) async {
    await openApp(tester);
    await submitLink(tester, 'https://example.com/watch?v=123');

    expect(find.text('Save as'), findsOneWidget);
    expect(find.text('A quiet walk by the sea'), findsOneWidget);
    expect(find.text('8 min 12 sec'), findsOneWidget);
    expect(find.text('1080p, for big screens'), findsOneWidget);
    expect(find.text('104 MB'), findsOneWidget);
    expect(find.text('Download video, 54 MB'), findsOneWidget);

    await tester.tap(find.text('Audio'));
    await settle(tester);
    expect(find.text('Download audio, 11 MB'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('clears the link field after the link is submitted', (
    tester,
  ) async {
    await openApp(tester);
    await submitLink(tester, 'https://example.com/watch?v=123');
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(TextField, 'https://example.com/watch?v=123'),
      findsNothing,
    );
    await closeApp(tester);
  });

  testWidgets('choose a format, start, pause and resume', (tester) async {
    await openApp(tester);
    final id = await startDownload(tester);

    expect(engine.list.single['label'], '720p');
    expect(engine.list.single['seconds'], 492);
    expect(engine.list.single['size'], 54 * mb);
    expect(find.text('Waiting for its turn'), findsOneWidget);

    engine.change(id, {'status': 'running', 'percent': 40.0, 'eta': 90});
    await settle(tester);
    expect(find.text('40%, about 2 min left'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await settle(tester);
    expect(find.text('Paused at 40%'), findsOneWidget);
    expect(engine.item(id)['percent'], 40.0);

    await tester.tap(find.text('Resume'));
    await settle(tester);
    expect(engine.calls, containsAllInOrder(['pause', 'resume']));
    expect(find.text('Waiting for its turn'), findsOneWidget);

    engine.change(id, {
      'status': 'running',
      'percent': 95.0,
      'finishing': true,
    });
    await settle(tester);
    expect(find.text('Finishing'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a finished file can be played, shared and deleted', (
    tester,
  ) async {
    await openApp(tester);
    final id = await startDownload(tester);
    engine.finish(id);
    await tester.pumpAndSettle();

    expect(find.text('Video, 720p, 54 MB'), findsOneWidget);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();
    expect(engine.calls, containsAll(['share', 'open']));

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(engine.list, isEmpty);
    expect(find.textContaining('Nothing saved yet'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('a finished file can be played from Home', (tester) async {
    await openApp(tester);
    final id = await startDownload(tester);
    engine.finish(id);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Play'));
    await tester.pumpAndSettle();
    expect(engine.calls, contains('open'));
    await closeApp(tester);
  });

  testWidgets('a failed download shows Try again and continues', (
    tester,
  ) async {
    await openApp(tester);
    final id = await startDownload(tester);
    engine.change(id, {
      'status': 'failed',
      'percent': 30.0,
      'error': 'ERROR: Unable to download webpage',
    });
    await settle(tester);

    expect(find.text('Stopped at 30%'), findsOneWidget);
    expect(
      find.text("Can't reach the site. Check your internet and try again."),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(engine.calls, contains('resume'));
    expect(find.text('Try again'), findsNothing);
    await closeApp(tester);
  });

  testWidgets('cancelling a download removes it', (tester) async {
    await openApp(tester);
    await startDownload(tester);

    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(engine.list, isEmpty);
    await closeApp(tester);
  });

  testWidgets('a failed link shows the reason, then updates and retries', (
    tester,
  ) async {
    await openApp(tester);
    await submitLink(tester, 'https://example.com/fail');

    expect(find.text("This link can't be saved"), findsOneWidget);
    expect(find.text("This link isn't supported."), findsOneWidget);

    await tester.tap(find.text('Update downloader'));
    await tester.pumpAndSettle();

    expect(engine.updateCount, 1);
    expect(find.text('Save as'), findsOneWidget);
    expect(find.text('A quiet walk by the sea'), findsOneWidget);
    expect(engine.calls.where((c) => c == 'lookup'), hasLength(2));
    await closeApp(tester);
  });

  testWidgets('does not allow live streams', (tester) async {
    engine.info = FakeDownloadEngine.videoInfo(live: true);
    await openApp(tester);
    await submitLink(tester, 'https://example.com/live');

    expect(find.text("Live streams can't be saved."), findsOneWidget);
    expect(engine.calls, isNot(contains('add')));
    await closeApp(tester);
  });

  testWidgets('hides Video when the link has only sound', (tester) async {
    engine.info = FakeDownloadEngine.audioOnlyInfo();
    await openApp(tester);
    await submitLink(tester, 'https://example.com/podcast');

    expect(find.text('Video'), findsNothing);
    expect(find.textContaining('MP3, 320 kbps'), findsOneWidget);
    await tester.tap(find.textContaining('Download audio'));
    await tester.pumpAndSettle();
    expect(engine.list.single['audio'], true);
    await closeApp(tester);
  });

  testWidgets('a link shared from another app opens Choose format', (
    tester,
  ) async {
    await openApp(tester);
    engine.receiveShare('Look at this https://example.com/watch?v=9 wow');
    await tester.pumpAndSettle();

    expect(find.text('Save as'), findsOneWidget);
    expect(find.text('A quiet walk by the sea'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('the Home button switches between dark and light', (
    tester,
  ) async {
    await openApp(tester);
    Brightness shown() =>
        Theme.of(tester.element(find.byType(TextField))).brightness;
    expect(shown(), Brightness.light);

    await tester.tap(find.byTooltip('Dark theme'));
    await tester.pumpAndSettle();
    expect(shown(), Brightness.dark);

    await tester.tap(find.byTooltip('Light theme'));
    await tester.pumpAndSettle();
    expect(shown(), Brightness.light);
    await closeApp(tester);
  });
}
