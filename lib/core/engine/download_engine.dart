import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

/// The one door to the Android download engine. It only moves plain data
/// over the channels. Features turn that data into their own models.
class DownloadEngine {
  DownloadEngine({MethodChannel? actions, EventChannel? events})
    : _actions = actions ?? const MethodChannel('udownload/actions'),
      _events = events ?? const EventChannel('udownload/items');

  final MethodChannel _actions;
  final EventChannel _events;

  /// The live list of downloads. A new list arrives on every change.
  Stream<List<Map<String, dynamic>>> items() {
    return _events.receiveBroadcastStream().map((event) {
      final list = jsonDecode(event as String) as List<dynamic>;
      return [for (final item in list) item as Map<String, dynamic>];
    });
  }

  /// Reads the details of a link, including all its formats.
  Future<Map<String, dynamic>> lookup(String url) async {
    final text = await _actions.invokeMethod<String>('lookup', {'url': url});
    return jsonDecode(text!) as Map<String, dynamic>;
  }

  Future<void> add({
    required String url,
    required String title,
    required String thumbnail,
    required bool audio,
    required String label,
    required int quality,
    required int seconds,
    required int size,
  }) {
    return _actions.invokeMethod<void>('add', {
      'url': url,
      'title': title,
      'thumbnail': thumbnail,
      'audio': audio,
      'label': label,
      'quality': quality,
      'seconds': seconds,
      'size': size,
    });
  }

  Future<void> pause(String id) => _send('pause', {'id': id});
  Future<void> resume(String id) => _send('resume', {'id': id});
  Future<void> delete(String id) => _send('delete', {'id': id});
  Future<void> update() => _send('update');

  Future<void> open(String uri, String mime) {
    return _send('open', {'uri': uri, 'mime': mime});
  }

  Future<void> share(String uri, String mime) {
    return _send('share', {'uri': uri, 'mime': mime});
  }

  /// Text that other apps share to UDownload. The text that opened the app
  /// comes first. Listen to this stream once.
  Stream<String> sharedTexts() {
    late final StreamController<String> controller;
    controller = StreamController<String>(
      onListen: () async {
        _actions.setMethodCallHandler((call) async {
          final text = call.arguments;
          if (call.method == 'shared' && text is String) controller.add(text);
        });
        try {
          final first = await _actions.invokeMethod<String>('takeShared');
          if (first != null && !controller.isClosed) controller.add(first);
        } catch (error, stack) {
          if (!controller.isClosed) controller.addError(error, stack);
        }
      },
      onCancel: () => _actions.setMethodCallHandler(null),
    );
    return controller.stream;
  }

  Future<void> _send(String method, [Map<String, Object?>? arguments]) {
    return _actions.invokeMethod<void>(method, arguments);
  }
}
