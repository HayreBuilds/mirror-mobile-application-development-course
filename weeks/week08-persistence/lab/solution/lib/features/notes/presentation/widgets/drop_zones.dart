import 'package:flutter/material.dart';

import '../../domain/note.dart';

/// Two DragTargets shown above the notes list: drop a note on "Pin" or
/// "Delete". Each target highlights while a note hovers over it.
class NoteDropZones extends StatelessWidget {
  const NoteDropZones({required this.onPin, required this.onDelete, super.key});

  final ValueChanged<Note> onPin;
  final ValueChanged<Note> onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: _DropZone(
              label: 'Drop to pin / unpin',
              icon: Icons.push_pin_outlined,
              onAccept: onPin,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _DropZone(
              label: 'Drop to delete',
              icon: Icons.delete_outline,
              onAccept: onDelete,
              destructive: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _DropZone extends StatelessWidget {
  const _DropZone({
    required this.label,
    required this.icon,
    required this.onAccept,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final ValueChanged<Note> onAccept;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final base = destructive ? colors.error : colors.primary;

    return DragTarget<Note>(
      onAcceptWithDetails: (details) => onAccept(details.data),
      builder: (context, candidates, rejected) {
        // `candidates` is non-empty while a matching Draggable hovers.
        final hovering = candidates.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 56,
          decoration: BoxDecoration(
            color: hovering ? base.withValues(alpha: 0.15) : null,
            border: Border.all(
              color: hovering ? base : colors.outlineVariant,
              width: hovering ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: base),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
