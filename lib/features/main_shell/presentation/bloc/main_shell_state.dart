class MainShellState {
  /// 0 is Home, 1 is Downloads.
  final int tabIndex;

  /// A link shared from another app that is waiting to be opened.
  final String? sharedLink;

  const MainShellState({this.tabIndex = 0, this.sharedLink});
}
