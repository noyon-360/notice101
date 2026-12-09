import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/core/storage/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<LocalStore> createStore([
    Map<String, Object> initial = const {},
  ]) async {
    SharedPreferences.setMockInitialValues(initial);
    return LocalStore(await SharedPreferences.getInstance());
  }

  test('starts empty', () async {
    expect((await createStore()).readFlags(), isEmpty);
  });

  test('saves read and unread flags and reads them back', () async {
    final store = await createStore();

    await store.saveReadFlags(['n01', 'n02'], isRead: true);
    await store.saveReadFlags(['n02'], isRead: false);

    expect(store.readFlags(), {'n01': true, 'n02': false});
  });

  test('flags survive a new store on the same preferences (restart)', () async {
    final store = await createStore();
    await store.saveReadFlags(['n05'], isRead: true);

    final afterRestart = LocalStore(await SharedPreferences.getInstance());

    expect(afterRestart.readFlags(), {'n05': true});
  });
}
