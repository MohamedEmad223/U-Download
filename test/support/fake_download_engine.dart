import 'dart:async';

import 'package:flutter/services.dart';
import 'package:u_download/core/engine/download_engine.dart';

const int mb = 1024 * 1024;

/// A download engine that lives in memory, so tests need no phone.
/// It keeps a list like the real one and tells listeners about changes.
class FakeDownloadEngine implements DownloadEngine {
  final List<Map<String, dynamic>> _items = [];
  final StreamController<List<Map<String, dynamic>>> _changes =
      StreamController.broadcast();
  final StreamController<String> _shared = StreamController<String>();
  int _nextId = 0;

  /// Details returned for a link. Replace to test other kinds of links.
  Map<String, dynamic> info = videoInfo();

  /// Links that contain this text fail with [lookupError].
  String? failingText = 'fail';
  String lookupError = 'ERROR: Unsupported URL: https://example.com/fail';

  final List<String> calls = [];
  int updateCount = 0;

  static Map<String, dynamic> videoInfo({bool live = false}) => {
    'title': 'A quiet walk by the sea',
    'thumbnail': '',
    'duration': 492,
    'is_live': live,
    'formats': [
      _video(1080, 100 * mb),
      _video(720, 50 * mb),
      _video(360, 10 * mb),
      {'vcodec': 'none', 'acodec': 'mp4a.40.2', 'tbr': 128, 'filesize': 4 * mb},
    ],
  };

  static Map<String, dynamic> audioOnlyInfo() => {
    'title': 'Morning podcast',
    'thumbnail': '',
    'duration': 600,
    'formats': [
      {'vcodec': 'none', 'acodec': 'mp4a.40.2', 'tbr': 128},
    ],
  };

  static Map<String, dynamic> _video(int height, int size) => {
    'vcodec': 'avc1.640028',
    'acodec': 'none',
    'width': height * 16 ~/ 9,
    'height': height,
    'filesize': size,
  };

  List<Map<String, dynamic>> get list => List.unmodifiable(_items);

  Map<String, dynamic> item(String id) =>
      _items.firstWhere((item) => item['id'] == id);

  void _emit() => _changes.add([for (final i in _items) Map.of(i)]);

  /// Changes one download, as the real engine would.
  void change(String id, Map<String, dynamic> values) {
    item(id).addAll(values);
    _emit();
  }

  void finish(String id) => change(id, {
    'status': 'done',
    'percent': 100.0,
    'finishing': false,
    'size': 54 * mb,
    'uri': 'content://media/$id',
    'mime': 'video/mp4',
  });

  /// Pretends another app shared [text] to UDownload.
  void receiveShare(String text) => _shared.add(text);

  Future<void> close() async {
    await _changes.close();
    await _shared.close();
  }

  @override
  Stream<List<Map<String, dynamic>>> items() {
    // Like the real engine: the current list first, then every change.
    return Stream.multi((controller) {
      controller.add([for (final i in _items) Map.of(i)]);
      final sub = _changes.stream.listen(controller.add);
      controller.onCancel = sub.cancel;
    });
  }

  @override
  Stream<String> sharedTexts() => _shared.stream;

  @override
  Future<Map<String, dynamic>> lookup(String url) async {
    calls.add('lookup');
    if (failingText != null && url.contains(failingText!)) {
      throw PlatformException(code: 'lookup', message: lookupError);
    }
    return info;
  }

  @override
  Future<void> add({
    required String url,
    required String title,
    required String thumbnail,
    required bool audio,
    required String label,
    required int quality,
    required int seconds,
    required int size,
  }) async {
    calls.add('add');
    _items.insert(0, {
      'id': 'id-${_nextId++}',
      'url': url,
      'title': title,
      'thumbnail': thumbnail,
      'audio': audio,
      'label': label,
      'quality': quality,
      'seconds': seconds,
      'size': size,
      'status': 'queued',
      'percent': 0.0,
      'eta': -1,
      'finishing': false,
      'uri': '',
      'mime': '',
      'error': '',
    });
    _emit();
  }

  @override
  Future<void> pause(String id) async {
    calls.add('pause');
    change(id, {'status': 'paused', 'eta': -1});
  }

  @override
  Future<void> resume(String id) async {
    calls.add('resume');
    change(id, {'status': 'queued', 'error': ''});
  }

  @override
  Future<void> delete(String id) async {
    calls.add('delete');
    _items.removeWhere((item) => item['id'] == id);
    _emit();
  }

  @override
  Future<void> update() async {
    calls.add('update');
    updateCount++;
    // A newer downloader can read the link that failed before.
    failingText = null;
  }

  @override
  Future<void> open(String uri, String mime) async => calls.add('open');

  @override
  Future<void> share(String uri, String mime) async => calls.add('share');
}
