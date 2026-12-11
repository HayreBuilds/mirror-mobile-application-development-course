import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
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
      appBar: AppBar(title: Text(AppLocalizations.of(context).settingsTitle)),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load settings: $e')),
        data: (settings) => ListView(
          children: [
            ListTile(
              title: Text(AppLocalizations.of(context).settingsAppearance),
            ),
            RadioGroup<AppThemeMode>(
              groupValue: settings.themeMode,
              onChanged: (mode) {
                if (mode != null) notifier.setThemeMode(mode);
              },
              child: Column(
                children: [
                  RadioListTile(
                    value: AppThemeMode.system,
                    title: Text(
                      AppLocalizations.of(context).settingsThemeSystem,
                    ),
                  ),
                  RadioListTile(
                    value: AppThemeMode.light,
                    title: Text(
                      AppLocalizations.of(context).settingsThemeLight,
                    ),
                  ),
                  RadioListTile(
                    value: AppThemeMode.dark,
                    title: Text(AppLocalizations.of(context).settingsThemeDark),
                  ),
                ],
              ),
            ),
            const Divider(),
            SwitchListTile(
              title: Text(AppLocalizations.of(context).settingsShowPastEvents),
              value: settings.showPastEvents,
              onChanged: notifier.setShowPastEvents,
            ),
            const Divider(),
            ListTile(
              title: Text(AppLocalizations.of(context).settingsLanguage),
            ),
            RadioGroup<String?>(
              groupValue: settings.languageCode,
              onChanged: notifier.setLanguage,
              child: Column(
                children: [
                  RadioListTile<String?>(
                    value: null,
                    title: Text(
                      AppLocalizations.of(context).settingsLanguageSystem,
                    ),
                  ),
                  // Language names are written in their own language, so
                  // they are not translated.
                  const RadioListTile<String?>(
                    value: 'en',
                    title: Text('English'),
                  ),
                  const RadioListTile<String?>(
                    value: 'am',
                    title: Text('አማርኛ'),
                  ),
                ],
              ),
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
