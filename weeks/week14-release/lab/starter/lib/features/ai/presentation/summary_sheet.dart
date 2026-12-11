import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  bool _consented = false;

  Future<void> _run() async {
    final summariser = ref.read(summariserProvider);
    if (summariser.sendsDataOffDevice && !_consented) {
      final agreed = await _askConsent();
      if (agreed != true) return;
      setState(() => _consented = true);
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final summary = await summariser.summarise(widget.noteText);
      if (mounted) setState(() => _summary = summary);
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_outlined,
                  size: 16,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    summary.disclosure,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ),
              ],
            ),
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
