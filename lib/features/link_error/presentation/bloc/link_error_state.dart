sealed class LinkErrorState {
  const LinkErrorState();
}

class LinkErrorIdle extends LinkErrorState {
  /// Why the downloader could not be updated. Null before the first try.
  final String? updateFailure;
  const LinkErrorIdle({this.updateFailure});
}

/// The downloader is being updated.
class LinkErrorUpdating extends LinkErrorState {
  const LinkErrorUpdating();
}

/// The downloader is new. The same link can be tried again.
class LinkErrorUpdated extends LinkErrorState {
  const LinkErrorUpdated();
}
