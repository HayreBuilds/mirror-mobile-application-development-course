import 'package:freezed_annotation/freezed_annotation.dart';

part 'summary.freezed.dart';

/// Where a summary came from. Shown to the user: people have a right to
/// know when text was produced by a machine.
enum SummarySource {
  /// Produced on the device, without sending anything anywhere.
  onDevice('On this device'),

  /// Produced by a cloud model. The note's text left the phone.
  cloud('Cloud model'),

  /// Produced by the offline stand-in used in the labs and tests.
  stub('Offline stub');

  const SummarySource(this.label);
  final String label;
}

@freezed
abstract class Summary with _$Summary {
  const factory Summary({
    required String text,
    required SummarySource source,

    /// The model that produced it, for the disclosure line.
    @Default('') String model,
  }) = _Summary;

  const Summary._();

  /// The sentence shown under every summary.
  String get disclosure =>
      'Summarised automatically (${source.label}${model.isEmpty ? '' : ', $model'}). '
      'Check it against the note.';
}
