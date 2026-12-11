import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ignore: unused_import — used from Task 4c
import '../../../core/network/app_exception.dart';
import '../data/summariser_provider.dart';
import '../domain/summary.dart';

/// Summarises a note and shows the result with its disclosure.
///
/// Three rules the UI enforces:
///  1. nothing is sent anywhere without asking, when the summariser
///     sends data off the device;
///  2. the result is always labelled as machine-produced;
///  3. the result never silently replaces the user's own text — they
///     copy it in if they want it.
class SummarySheet extends ConsumerStatefulWidget {
  const SummarySheet({required this.noteText, super.key});

  final String noteText;

  static Future<void> show(BuildContext context, String noteText) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SummarySheet(noteText: noteText),
    );
  }

  @override
  ConsumerState<SummarySheet> createState() => _SummarySheetState();
}

class _SummarySheetState extends ConsumerState<SummarySheet> {
  Summary? _summary;
  String? _error;
  bool _busy = false;

  /// Set once the user has agreed to send text off the device.
  // ignore: prefer_final_fields, unused_field — used from Task 4a
  bool _consented = false;

  // TODO(lab): Task 4a — when the summariser sends data off the device
  // and the user has not consented yet, show _askConsent() first and
  // stop unless they agree. Nothing may be sent before that.
  Future<void> _run() async {
    final summariser = ref.read(summariserProvider);

    setState(() {
      _busy = true;
      _error = null;
    });
    // TODO(lab): Task 4c — a model can be slow, busy or down. When
    // summarise throws an AppException, the sheet shows its message (the
    // build method already shows _error) and nothing else changes. Write
    // the failure test in test/features/ai/summary_sheet_test.dart first.
    try {
      final summary = await summariser.summarise(widget.noteText);
      if (mounted) setState(() => _summary = summary);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ignore: unused_element — called from Task 4a
  Future<bool?> _askConsent() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send this note to a cloud model?'),
        content: const Text(
          'The text of this note will be sent to an external service to be '
          'summarised. Do not send anything private or anything about other '
          'people without their agreement.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = _summary;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Summary', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          if (_error != null)
            Text(_error!, style: TextStyle(color: theme.colorScheme.error))
          else if (summary == null)
            const Text('Nothing summarised yet.')
          else ...[
            SelectableText(
              summary.text.isEmpty ? 'The note is empty.' : summary.text,
              style: theme.textTheme.bodyLarge,
            ),
            // TODO(lab): Task 4b — show summary.disclosure under the text,
            // in a smaller, quieter style with an icon. Every
            // machine-produced text must be labelled.
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _busy ? null : _run,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(summary == null ? 'Summarise' : 'Summarise again'),
          ),
        ],
      ),
    );
  }
}
