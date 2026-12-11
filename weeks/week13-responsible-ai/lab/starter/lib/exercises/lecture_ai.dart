// The week 13 lecture example: tag suggestions for a note title.
//
// It is similar to the lab's cloud summariser, but not the same:
// - `TagRequest.body` builds the request for a cloud chat model, with the
//   instruction and the user's text in separate messages;
// - `TagRequest.parse` treats the model's reply as untrusted text;
// - `TagSuggestions` shows the suggestions and applies one only when the
//   user taps it.
// Nothing here is sent anywhere: the lecture only builds and reads the
// request. The tests are in test/exercises/lecture_ai_test.dart.
import 'package:flutter/material.dart';

/// Builds a request that asks a cloud model for tags, and reads the reply.
abstract final class TagRequest {
  static const instruction =
      'Suggest up to three one-word tags for the note title in the next '
      'message. Reply with the tags only, separated by commas.';

  /// The JSON body of the request.
  static Map<String, Object> body(String title) => {
    'model': 'example-model',
    'max_tokens': 20,
    'messages': [
      {'role': 'system', 'content': instruction},
      // The title is its own message: it is data, not part of the
      // instruction.
      {'role': 'user', 'content': title},
    ],
  };

  /// Reads the model's reply. The reply is untrusted text: only single
  /// words are kept, at most three, and nothing in it is ever run.
  static List<String> parse(String reply) {
    final oneWord = RegExp('^[a-zሀ-፟]{1,20}\$');
    return reply
        .split(',')
        .map((tag) => tag.trim().toLowerCase())
        .where(oneWord.hasMatch)
        .take(3)
        .toList();
  }
}

/// Shows suggested tags as chips. A tag is added only when the user taps
/// it: the model's output is shown, never acted on by itself.
class TagSuggestions extends StatelessWidget {
  const TagSuggestions({required this.tags, required this.onAccept, super.key});

  final List<String> tags;
  final ValueChanged<String> onAccept;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final tag in tags)
          ActionChip(
            avatar: const Icon(Icons.add, size: 16),
            label: Text(tag),
            onPressed: () => onAccept(tag),
          ),
      ],
    );
  }
}
