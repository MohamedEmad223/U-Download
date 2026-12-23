/// Finds a web link inside text, such as text read from the clipboard.
class LinkFinder {
  const LinkFinder._();

  static final RegExp _linkPattern = RegExp(
    r'https?://[^\s]+',
    caseSensitive: false,
  );

  /// Returns the first valid http or https link in [text], or null.
  static String? firstLink(String text) {
    for (final match in _linkPattern.allMatches(text)) {
      final cleaned = match.group(0)!.replaceAll(RegExp(r'[.,;)\]]+$'), '');
      final uri = Uri.tryParse(cleaned);
      if (uri != null && uri.host.contains('.')) return cleaned;
    }
    return null;
  }

  /// For now, links with the word "fail" are treated as links that can't
  /// be saved. This is sample behaviour until a real downloader exists.
  static bool isSampleFailure(String link) {
    return link.toLowerCase().contains('fail');
  }
}
