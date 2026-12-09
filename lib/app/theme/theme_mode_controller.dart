import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/storage/preferences_provider.dart';

part 'theme_mode_controller.g.dart';

/// Light / dark choice. Starts by following the phone (system); once the
/// user taps the sun/moon button, their choice is saved and kept.
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_key);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  /// Switches to the opposite of what is on screen right now.
  Future<void> toggle(Brightness current) async {
    state = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    await ref.read(sharedPreferencesProvider).setString(_key, state.name);
  }
}
