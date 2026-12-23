import 'package:flutter/services.dart';

import '../result/api_failure.dart';

/// Turns errors from the download engine into short messages for people.
class ApiErrorHandler {
  const ApiErrorHandler._();

  static const String generic = 'Something went wrong. Please try again.';

  static ApiFailure handle(Object error) {
    if (error is ApiFailure) return error;
    if (error is PlatformException) {
      return ApiFailure(messageFor(error.message ?? ''));
    }
    if (error is MissingPluginException) {
      return const ApiFailure('Downloading works only on Android.');
    }
    return const ApiFailure(generic);
  }

  /// Explains a raw message from the engine. Messages that are not known
  /// are shown as they are, when they are short enough to read.
  static String messageFor(String raw) {
    final text = raw.trim();
    final lower = text.toLowerCase();
    bool has(List<String> words) => words.any(lower.contains);

    if (has(['spotify']) && has(['drm', 'protected', 'unsupported url'])) {
      return "Spotify audio is protected, so it can't be saved here. "
          'Use Spotify Premium offline mode instead.';
    }
    if (has(['drm'])) {
      return "This video is copy-protected, so it can't be saved.";
    }
    if (has([
      'sign in',
      'log in',
      'login',
      'cookies',
      'private video',
      'members-only',
      'members only',
      'confirm your age',
      'age-restricted',
    ])) {
      return 'This video is private or needs you to sign in, '
          "so it can't be saved.";
    }
    if (has(['premium', 'paid', 'purchase', 'rent', 'subscri'])) {
      return "This is paid content, so it can't be saved.";
    }
    if (has(['unsupported url'])) {
      return "This link isn't supported.";
    }
    if (has(['not a web link'])) {
      return "This isn't a web link.";
    }
    if (has(['country', 'geo-restrict', 'geo restrict'])) {
      return "This video isn't available in your country.";
    }
    if (has([
      'unavailable',
      'removed',
      'been deleted',
      'does not exist',
      'not found',
      '404',
    ])) {
      return "This video isn't available any more. It may have been removed.";
    }
    if (has(['429', 'too many requests'])) {
      return 'The site is busy. Wait a little and try again.';
    }
    if (has([
      'unable to download',
      'timed out',
      'timeout',
      'connection',
      'network',
      'resolve',
      'unreachable',
      'ssl',
    ])) {
      return "Can't reach the site. Check your internet and try again.";
    }
    if (has(['no space', 'enospc'])) {
      return 'Your phone is out of space.';
    }
    // Programming errors from inside the downloader mean nothing to people.
    if (has(['nonetype', 'attribute', 'traceback', 'errno', 'exception'])) {
      return generic;
    }
    if (text.isEmpty || text.length > 140) return generic;
    return text;
  }
}
