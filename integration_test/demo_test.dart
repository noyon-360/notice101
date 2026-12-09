// Scripted walkthrough used to record docs/demo.mp4 on a simulator.
// Run: flutter test integration_test/demo_test.dart -d <device>
// It taps through the app like a user, with pauses so a viewer can follow.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:notice101/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Draw every frame, so animations look smooth in the recording.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> pause(WidgetTester tester, double seconds) async {
    final end = DateTime.now().add(
      Duration(milliseconds: (seconds * 1000).round()),
    );
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<void> tap(
    WidgetTester tester,
    Finder finder, [
    double after = 1.5,
  ]) async {
    await tester.tap(finder.first);
    await pause(tester, after);
  }

  final unreadChip = find.textContaining(RegExp(r'^Unread'));
  final allChip = find.text('All');
  final languagePill = find.textContaining(' | ', findRichText: true);

  testWidgets('demo walkthrough', (tester) async {
    // Start fresh: no read flags, English, light mode.
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await app.main();
    // Loading skeleton during the 5 s mock latency.
    await pause(tester, 6.5);

    // 1. Open an unread notice: expands in place, badge counts down.
    await tap(tester, find.text('Exam routine published'), 3);

    // 2. Filters: Unread only, then back to All.
    await tap(tester, unreadChip, 2);
    await tap(tester, allChip, 1.5);

    // 3. Save fails → rollback to unread + snackbar with Retry.
    await tester.longPress(find.text('Notices').first);
    await pause(tester, 1.2);
    await tap(tester, find.text('Fail next save'), 1.2);
    await tester.tapAt(const Offset(200, 120)); // close the debug sheet
    await pause(tester, 1);
    await tap(tester, find.text('New live class added'), 6.5);
    await tap(tester, find.text('RETRY'), 6.5);

    // 4. Mark all read, then the Unread filter is empty.
    await tap(tester, find.text('Mark all read'), 6.5);
    await tap(tester, unreadChip, 3);
    await tap(tester, allChip, 1);

    // 5. Dark mode, then Bangla, then back to light + English.
    await tap(tester, find.byIcon(Icons.dark_mode_outlined), 3);
    await tap(tester, languagePill, 3);
    await tap(tester, find.byIcon(Icons.light_mode_outlined), 1);
    await tap(tester, languagePill, 2);

    expect(find.text('Notices'), findsWidgets);
  });
}
