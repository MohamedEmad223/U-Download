/// A newer release of the app that the user can download.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.notes,
    required this.url,
  });

  final String version;
  final String notes;
  final String url;
}

/// True when [latest] (like `v1.0.2`) is newer than [current] (like `1.0.1`).
bool isNewerVersion(String latest, String current) {
  final a = _parts(latest);
  final b = _parts(current);
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

List<int> _parts(String version) {
  final core = version
      .replaceFirst(RegExp(r'^[vV]'), '')
      .split(RegExp(r'[+-]'));
  final numbers = core.first.split('.');
  return List.generate(
    3,
    (i) => i < numbers.length ? int.tryParse(numbers[i]) ?? 0 : 0,
  );
}
