import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/router.dart';
import '../data/notes_notifier.dart';
import '../domain/note.dart';
import 'widgets/drop_zones.dart';
import 'widgets/note_tile.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  void _delete(BuildContext context, WidgetRef ref, Note note) {
    final notes = ref.read(notesProvider.notifier);
    notes.remove(note.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Deleted "${note.title.isEmpty ? 'untitled' : note.title}"',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => notes.restore(note),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(sortedNotesProvider);
    final notifier = ref.read(notesProvider.notifier);

    return Scaffold(
      body: Column(
        children: [
          if (notes.isNotEmpty)
            NoteDropZones(
              onPin: (note) => notifier.togglePinned(note.id),
              onDelete: (note) => _delete(context, ref, note),
            ),
          Expanded(
            // AnimatedSwitcher cross-fades between the empty state and the
            // list when the child *type or key* changes.
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: notes.isEmpty
                  ? const Center(
                      key: ValueKey('empty'),
                      child: Text('No notes yet. Tap + to add one.'),
                    )
                  : ListView.builder(
                      key: const ValueKey('list'),
                      itemCount: notes.length,
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        return NoteTile(
                          note: note,
                          onTap: () => context.push(Routes.noteFor(note.id)),
                          onTogglePinned: () => notifier.togglePinned(note.id),
                          onDismissed: () => _delete(context, ref, note),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        // The tabs are built side by side, so each tab's button needs
        // its own hero tag (two equal tags fail when a page opens).
        heroTag: 'new-note',
        onPressed: () => context.push(Routes.newNote),
        tooltip: 'New note',
        child: const Icon(Icons.add),
      ),
    );
  }
}
