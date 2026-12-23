import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:u_download/core/error/api_error_handler.dart';

void main() {
  String say(String raw) => ApiErrorHandler.messageFor(raw);

  test('explains protected, private and paid content', () {
    expect(
      say('ERROR: This video is DRM protected'),
      contains('copy-protected'),
    );
    expect(
      say('ERROR: [spotify] abc: This track is DRM protected'),
      contains('Spotify Premium offline mode'),
    );
    expect(say('ERROR: Sign in to confirm your age'), contains('sign in'));
    expect(say('ERROR: This video is premium content'), contains('paid'));
  });

  test('explains missing videos and bad connections', () {
    expect(say('ERROR: Video unavailable'), contains("isn't available"));
    expect(say('ERROR: Unable to download webpage'), contains('internet'));
    expect(say('Unsupported URL: https://a.b'), "This link isn't supported.");
  });

  test('keeps short unknown messages and shortens long ones', () {
    expect(
      say('Wait for your downloads to finish, then update.'),
      'Wait for your downloads to finish, then update.',
    );
    expect(say(''), ApiErrorHandler.generic);
    expect(say('x' * 500), ApiErrorHandler.generic);
  });

  test('hides programming errors from the downloader', () {
    expect(
      say("'NoneType' object has no attribute 'lower'"),
      ApiErrorHandler.generic,
    );
  });

  test('turns platform errors into failures', () {
    final failure = ApiErrorHandler.handle(
      PlatformException(code: 'lookup', message: 'ERROR: Video unavailable'),
    );
    expect(failure.message, contains("isn't available"));
    expect(
      ApiErrorHandler.handle(StateError('x')).message,
      ApiErrorHandler.generic,
    );
  });
}
