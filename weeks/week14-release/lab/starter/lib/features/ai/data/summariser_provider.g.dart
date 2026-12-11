// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summariser_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The summariser the app uses.
///
/// The offline stub by default: no account, no cost, no data leaving the
/// device. Swapping in [CloudSummariser] is a one-line change here — and
/// a decision that must be disclosed to the user.

@ProviderFor(summariser)
final summariserProvider = SummariserProvider._();

/// The summariser the app uses.
///
/// The offline stub by default: no account, no cost, no data leaving the
/// device. Swapping in [CloudSummariser] is a one-line change here — and
/// a decision that must be disclosed to the user.

final class SummariserProvider
    extends $FunctionalProvider<Summariser, Summariser, Summariser>
    with $Provider<Summariser> {
  /// The summariser the app uses.
  ///
  /// The offline stub by default: no account, no cost, no data leaving the
  /// device. Swapping in [CloudSummariser] is a one-line change here — and
  /// a decision that must be disclosed to the user.
  SummariserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'summariserProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$summariserHash();

  @$internal
  @override
  $ProviderElement<Summariser> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Summariser create(Ref ref) {
    return summariser(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Summariser value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Summariser>(value),
    );
  }
}

String _$summariserHash() => r'f283d88a58e347ab7b98873e391b38f30637a03b';
