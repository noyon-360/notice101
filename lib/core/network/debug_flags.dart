import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'debug_flags.g.dart';

/// Switches for demoing failures with the mock API (debug builds only).
/// Each switch fails exactly one request, then turns itself off.
/// No random errors, so every demo is repeatable.
class DebugFlags {
  bool failNextLoad = false;
  bool failNextSave = false;

  /// Returns true once if a load failure was requested, then resets.
  bool takeLoadFailure() {
    final fail = failNextLoad;
    failNextLoad = false;
    return fail;
  }

  /// Returns true once if a save failure was requested, then resets.
  bool takeSaveFailure() {
    final fail = failNextSave;
    failNextSave = false;
    return fail;
  }
}

/// One shared instance: the debug menu sets the flags, the mock API reads them.
@Riverpod(keepAlive: true)
DebugFlags debugFlags(Ref ref) => DebugFlags();
