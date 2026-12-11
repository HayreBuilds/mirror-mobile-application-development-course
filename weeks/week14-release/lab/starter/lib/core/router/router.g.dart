// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The router as a provider: screens can be given providers, and tests can
/// override the initial location.
///
/// Since week 10 it also redirects: the lost-and-found routes require a
/// signed-in user. `refreshListenable` is not needed — the provider is
/// rebuilt when the auth state changes, which rebuilds the router.

@ProviderFor(router)
final routerProvider = RouterProvider._();

/// The router as a provider: screens can be given providers, and tests can
/// override the initial location.
///
/// Since week 10 it also redirects: the lost-and-found routes require a
/// signed-in user. `refreshListenable` is not needed — the provider is
/// rebuilt when the auth state changes, which rebuilds the router.

final class RouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// The router as a provider: screens can be given providers, and tests can
  /// override the initial location.
  ///
  /// Since week 10 it also redirects: the lost-and-found routes require a
  /// signed-in user. `refreshListenable` is not needed — the provider is
  /// rebuilt when the auth state changes, which rebuilds the router.
  RouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return router(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$routerHash() => r'f1adeed720df9a564f42d44acdd38fdea9ff08f4';
