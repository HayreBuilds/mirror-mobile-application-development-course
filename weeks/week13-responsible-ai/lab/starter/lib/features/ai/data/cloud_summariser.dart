import 'package:dio/dio.dart';

import '../../../core/network/app_exception.dart';
import '../domain/summariser.dart';
import '../domain/summary.dart';

/// Sends the text to a cloud model over HTTP.
///
/// **This implementation is not wired into the app by default.** Using it
/// means the user's note leaves the device, which requires the user's
/// consent (see [sendsDataOffDevice] and the switch in Settings) and an
/// API key that must never be committed or shipped in a client.
///
/// The shape below matches an OpenAI-compatible chat endpoint, which
/// several providers implement; the point of the exercise is the
/// boundary, not the vendor.
class CloudSummariser implements Summariser {
  CloudSummariser({
    required this._dio,
    required this.endpoint,
    required this.model,
    required this.apiKey,
  });

  final Dio _dio;
  final String endpoint;
  final String model;
  final String apiKey;

  @override
  bool get sendsDataOffDevice => true;

  /// The instruction sent with every request. Keeping it here, in code,
  /// rather than building it from user text avoids prompt injection
  /// changing what the model is asked to do.
  // ignore: unused_field — used from Task 3
  static const _instruction =
      'Summarise the following note in at most two sentences. '
      'Do not add information that is not in the note. '
      'If the note is too short to summarise, repeat it unchanged.';

  @override
  Future<Summary> summarise(String text) async {
    if (text.trim().isEmpty) {
      return Summary(text: '', source: SummarySource.cloud, model: model);
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        endpoint,
        options: Options(headers: {'authorization': 'Bearer $apiKey'}),
        // TODO(lab): Task 3 — send TWO messages: a 'system' message
        // containing _instruction, and a 'user' message containing the
        // note text unchanged. Never concatenate them: text from a user
        // must stay data, or a note could rewrite the instruction
        // (prompt injection).
        data: {
          'model': model,
          'messages': <Map<String, String>>[],
          'max_tokens': 150,
          'temperature': 0.2,
        },
      );
      final choices = response.data?['choices'];
      if (choices is! List || choices.isEmpty) {
        throw const ParseException('The model returned no choices');
      }
      final content = (choices.first as Map)['message']?['content'];
      if (content is! String) {
        throw const ParseException('Unexpected response shape');
      }
      return Summary(
        text: content.trim(),
        source: SummarySource.cloud,
        model: model,
      );
    } on DioException catch (e) {
      throw AppException.fromDio(e);
    }
  }
}
