import 'dart:math';

import '../domain/summariser.dart';
import '../domain/summary.dart';

/// A summariser that runs offline with no model at all.
///
/// It takes the first sentence and the most frequent words. It is not
/// clever, and that is the point: the feature can be built, tested and
/// demonstrated in a lab with no internet, no account and no cost, and
/// the difference between this and a real model is a good discussion.
class StubSummariser implements Summariser {
  const StubSummariser({this.maxWords = 24});

  final int maxWords;

  @override
  bool get sendsDataOffDevice => false;

  @override
  Future<Summary> summarise(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return const Summary(
        text: '',
        source: SummarySource.stub,
        model: 'first-sentence',
      );
    }

    // A sentence ends at '.', '!' or '?' followed by a space, or at the
    // Ethiopic full stop '።' (used in Amharic), with or without a space.
    final firstSentence = trimmed
        .split(RegExp(r'(?<=[.!?])\s+|(?<=።)\s*'))
        .first;
    final words = firstSentence.split(RegExp(r'\s+'));
    final head = words.length <= maxWords
        ? firstSentence
        : '${words.take(maxWords).join(' ')}…';

    final keywords = _keywords(trimmed).take(3).toList();
    final summary = keywords.isEmpty
        ? head
        : '$head (about: ${keywords.join(', ')})';

    return Summary(
      text: summary,
      source: SummarySource.stub,
      model: 'first-sentence',
    );
  }

  /// Words that occur most often, ignoring very common ones.
  static List<String> _keywords(String text) {
    const stopWords = {
      'the',
      'a',
      'an',
      'and',
      'or',
      'but',
      'to',
      'of',
      'in',
      'on',
      'at',
      'for',
      'with',
      'is',
      'are',
      'was',
      'were',
      'be',
      'i',
      'we',
      'you',
      'it',
      'this',
      'that',
      'my',
      'me',
      'so',
      'if',
      'as',
      'by',
      'from',
    };
    final counts = <String, int>{};
    // Letters are a-z and the Ethiopic letters U+1200 to U+135F; Ethiopic
    // punctuation such as '።' (U+1362) separates words.
    final notALetter = RegExp('[^a-z\u1200-\u135F]+');
    for (final raw in text.toLowerCase().split(notALetter)) {
      if (raw.length < 4 || stopWords.contains(raw)) continue;
      counts.update(raw, (n) => n + 1, ifAbsent: () => 1);
    }
    final sorted = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });
    return sorted.take(max(0, 3)).toList();
  }
}
