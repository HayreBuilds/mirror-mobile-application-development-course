import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/summariser.dart';
import 'stub_summariser.dart';

part 'summariser_provider.g.dart';

/// The summariser the app uses.
///
/// The offline stub by default: no account, no cost, no data leaving the
/// device. Swapping in [CloudSummariser] is a one-line change here — and
/// a decision that must be disclosed to the user.
@riverpod
Summariser summariser(Ref ref) => const StubSummariser();
