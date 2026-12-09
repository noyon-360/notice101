// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the notices screen state and every action the user can take.
/// Depends only on the abstract [NoticeRepository] from domain.
///
/// While loading the first time the value is `AsyncLoading` (skeleton);
/// if that fails it is `AsyncError` (error view with Retry).
/// Actions that can fail return the [AppFailure] (or null on success) so the
/// screen can show a snackbar.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Holds the notices screen state and every action the user can take.
/// Depends only on the abstract [NoticeRepository] from domain.
///
/// While loading the first time the value is `AsyncLoading` (skeleton);
/// if that fails it is `AsyncError` (error view with Retry).
/// Actions that can fail return the [AppFailure] (or null on success) so the
/// screen can show a snackbar.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesState> {
  /// Holds the notices screen state and every action the user can take.
  /// Depends only on the abstract [NoticeRepository] from domain.
  ///
  /// While loading the first time the value is `AsyncLoading` (skeleton);
  /// if that fails it is `AsyncError` (error view with Retry).
  /// Actions that can fail return the [AppFailure] (or null on success) so the
  /// screen can show a snackbar.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'b692d4bd16c20da4035562fd154a663bf599ff39';

/// Holds the notices screen state and every action the user can take.
/// Depends only on the abstract [NoticeRepository] from domain.
///
/// While loading the first time the value is `AsyncLoading` (skeleton);
/// if that fails it is `AsyncError` (error view with Retry).
/// Actions that can fail return the [AppFailure] (or null on success) so the
/// screen can show a snackbar.

abstract class _$NoticesController extends $AsyncNotifier<NoticesState> {
  FutureOr<NoticesState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesState>, NoticesState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesState>, NoticesState>,
              AsyncValue<NoticesState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
