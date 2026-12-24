import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:u_download/core/theme/theme_cubit.dart';

void main() {
  Future<ThemeCubit> open([Map<String, Object> saved = const {}]) async {
    SharedPreferences.setMockInitialValues(saved);
    final cubit = ThemeCubit(await SharedPreferences.getInstance());
    addTearDown(cubit.close);
    return cubit;
  }

  test('follows the phone when nothing valid is saved', () async {
    expect((await open()).state, ThemeMode.system);
    expect(
      (await open({ThemeCubit.storageKey: 'pink'})).state,
      ThemeMode.system,
    );
  });

  test('switches to the opposite of what is on screen', () async {
    final cubit = await open();
    await cubit.toggle(Brightness.dark);
    expect(cubit.state, ThemeMode.light);
    await cubit.toggle(Brightness.light);
    expect(cubit.state, ThemeMode.dark);
  });

  test('keeps the choice after a restart', () async {
    final cubit = await open();
    await cubit.toggle(Brightness.light);

    final restarted = ThemeCubit(await SharedPreferences.getInstance());
    addTearDown(restarted.close);
    expect(restarted.state, ThemeMode.dark);
  });
}
