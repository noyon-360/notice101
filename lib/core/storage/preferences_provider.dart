import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'preferences_provider.g.dart';

/// The app's SharedPreferences. Loading it is async, so `main.dart` loads it
/// once before the app starts and overrides this provider with it.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError('sharedPreferencesProvider is set in main.dart');
}
