import 'dart:convert';

import '../domain/note.dart';

/// Export and import notes as a JSON document:
/// `{"version": 1, "notes": [ {...}, {...} ]}`.
abstract final class NotesJson {
  static const version = 1;

  static String encode(List<Note> notes) {
    final document = {
      'version': version,
      'notes': [for (final n in notes) n.toJson()],
    };
    // JsonEncoder.withIndent makes the output readable for humans.
    return const JsonEncoder.withIndent('  ').convert(document);
  }

  /// Parses a document produced by [encode]. Throws [FormatException] for
  /// malformed JSON or an unsupported version.
  static List<Note> decode(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }
    if (decoded['version'] != version) {
      throw FormatException('Unsupported version: ${decoded['version']}');
    }
    final items = decoded['notes'];
    if (items is! List) {
      throw const FormatException('Expected "notes" to be a list');
    }
    return [
      for (final item in items) Note.fromJson(item as Map<String, dynamic>),
    ];
  }
}
