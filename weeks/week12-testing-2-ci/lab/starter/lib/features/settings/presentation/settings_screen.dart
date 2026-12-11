import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notes/data/notes_json.dart';
import '../../notes/data/notes_notifier.dart';
import '../data/settings_notifier.dart';
import '../domain/settings.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _exportNotes(BuildContext context, WidgetRef ref) async {
    final notes = ref.read(notesProvider).value ?? const [];
    await Clipboard.setData(ClipboardData(text: NotesJson.encode(notes)));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Copied ${notes.length} note(s) as JSON')),
    );
  }

  Future<void> _importNotes(BuildContext context, WidgetRef ref) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final notes = NotesJson.decode(data?.text ?? '');
      await ref.read(notesProvider.notifier).replaceAll(notes);
      messenger.showSnackBar(
        SnackBar(content: Text('Imported ${notes.length} note(s)')),
      );
    } on FormatException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Import failed: ${e.message}')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load settings: $e')),
        data: (settings) => ListView(
          children: [
            const ListTile(title: Text('Appearance')),
            RadioGroup<AppThemeMode>(
              groupValue: settings.themeMode,
              onChanged: (mode) {
                if (mode != null) notifier.setThemeMode(mode);
              },
              child: const Column(
                children: [
                  RadioListTile(
                    value: AppThemeMode.system,
                    title: Text('System'),
                  ),
                  RadioListTile(
                    value: AppThemeMode.light,
                    title: Text('Light'),
                  ),
                  RadioListTile(value: AppThemeMode.dark, title: Text('Dark')),
                ],
              ),
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Show past events'),
              value: settings.showPastEvents,
              onChanged: notifier.setShowPastEvents,
            ),
            const Divider(),
            const ListTile(title: Text('Notes backup')),
            ListTile(
              leading: const Icon(Icons.upload),
              title: const Text('Copy notes as JSON'),
              onTap: () => _exportNotes(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Import notes from clipboard'),
              subtitle: const Text('Replaces all current notes'),
              onTap: () => _importNotes(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
