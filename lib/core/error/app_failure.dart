/// Typed failures the UI can understand. Each one points to a translation key,
/// so the user sees a kind sentence and never a raw exception text.
sealed class AppFailure implements Exception {
  const AppFailure();

  /// Key in assets/translations/*.json, e.g. `'errors.network'.tr()`.
  String get messageKey;
}

/// No internet or the server could not be reached.
final class NetworkFailure extends AppFailure {
  const NetworkFailure();

  @override
  String get messageKey => 'errors.network';
}

/// The server answered with an error (e.g. 500 / 503).
final class ServerFailure extends AppFailure {
  const ServerFailure();

  @override
  String get messageKey => 'errors.server';
}

/// Anything we did not expect (bad data, a bug).
final class UnknownFailure extends AppFailure {
  const UnknownFailure();

  @override
  String get messageKey => 'errors.unknown';
}
