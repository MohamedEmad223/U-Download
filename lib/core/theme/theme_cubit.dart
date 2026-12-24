import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../cubit/safe_emit.dart';

/// Which theme the app shows. Follows the phone until the user picks one,
/// then keeps that choice after a restart.
class ThemeCubit extends Cubit<ThemeMode> with SafeEmit {
  static const String storageKey = 'theme_mode';

  final SharedPreferences _prefs;

  ThemeCubit(this._prefs) : super(_read(_prefs));

  static ThemeMode _read(SharedPreferences prefs) =>
      switch (prefs.getString(storageKey)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  /// Switches to the opposite of [current], the brightness on screen now.
  Future<void> toggle(Brightness current) async {
    final mode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    safeEmit(mode);
    await _prefs.setString(storageKey, mode.name);
  }
}
