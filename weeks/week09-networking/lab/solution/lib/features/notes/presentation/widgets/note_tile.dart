import 'package:flutter/material.dart';

import '../../domain/note.dart';

/// One note in the list.
///
/// - Swipe left to delete (Dismissible); the parent shows an Undo snackbar.
/// - Long-press and drag onto a drop zone (LongPressDraggable).
/// - The pinned background colour animates (AnimatedContainer).
class NoteTile extends StatelessWidget {
  const NoteTile({
    required this.note,
    required this.onTap,
    required this.onTogglePinned,
    required this.onDismissed,
    super.key,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onTogglePinned;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final tile = AnimatedContainer(
      // Implicit animation: when `color` changes, the widget animates from
      // the old value to the new one over `duration`.
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      color: note.isPinned
          ? colors.primaryContainer.withValues(alpha: 0.4)
          : null,
      // ListTile paints its ink splash on the nearest Material. A transparent
      // Material between the coloured box and the tile keeps the splash
      // visible on top of the colour.
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Icon(
            note.isPinned ? Icons.push_pin : Icons.notes,
            color: note.isPinned ? colors.primary : null,
          ),
          title: Text(
            note.title.isEmpty ? '(untitled)' : note.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            note.preview(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            tooltip: note.isPinned ? 'Unpin' : 'Pin',
            icon: Icon(
              note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            ),
            onPressed: onTogglePinned,
          ),
          onTap: onTap,
        ),
      ),
    );

    return Dismissible(
      // Dismissible needs a Key that identifies the item, not its position;
      // otherwise the wrong tile disappears after the list changes.
      key: ValueKey('note-${note.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: colors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete, color: colors.onError),
      ),
      onDismissed: (_) => onDismissed(),
      child: LongPressDraggable<Note>(
        data: note,
        // What follows the finger while dragging.
        feedback: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 280,
            child: ListTile(
              leading: const Icon(Icons.notes),
              title: Text(note.title.isEmpty ? '(untitled)' : note.title),
            ),
          ),
        ),
        // What stays in place, faded, while dragging.
        childWhenDragging: Opacity(opacity: 0.3, child: tile),
        child: tile,
      ),
    );
  }
}
