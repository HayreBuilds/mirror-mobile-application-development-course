// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dio_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One configured HTTP client for the whole app.
///
/// Interceptors run on every request and response: here a debug logger.
/// Real apps add an auth interceptor that attaches a token and refreshes
/// it on 401 (week 10 shows the Firebase variant).

@ProviderFor(dio)
final dioProvider = DioProvider._();

/// One configured HTTP client for the whole app.
///
/// Interceptors run on every request and response: here a debug logger.
/// Real apps add an auth interceptor that attaches a token and refreshes
/// it on 401 (week 10 shows the Firebase variant).

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// One configured HTTP client for the whole app.
  ///
  /// Interceptors run on every request and response: here a debug logger.
  /// Real apps add an auth interceptor that attaches a token and refreshes
  /// it on 401 (week 10 shows the Firebase variant).
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'bada4c5f16b0efa8e2cc3b4f5ede8ca61266138f';
