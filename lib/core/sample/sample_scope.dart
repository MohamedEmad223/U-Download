import 'package:material_ui/material_ui.dart';

import 'sample_downloads_store.dart';

/// Gives screens the sample downloads and the selected tab.
/// Temporary, until real state management is added.
class SampleScope extends InheritedWidget {
  const SampleScope({
    super.key,
    required this.store,
    required this.tabIndex,
    required super.child,
  });

  final SampleDownloadsStore store;
  final ValueNotifier<int> tabIndex;

  static SampleScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SampleScope>();
    assert(scope != null, 'No SampleScope found above this widget.');
    return scope!;
  }

  @override
  bool updateShouldNotify(SampleScope oldWidget) {
    return store != oldWidget.store || tabIndex != oldWidget.tabIndex;
  }
}
