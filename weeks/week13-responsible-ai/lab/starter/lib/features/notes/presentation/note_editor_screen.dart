import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../ai/presentation/summary_sheet.dart';
import '../data/notes_notifier.dart';

/// Creates a note (no [noteId]) or edits an existing one.
///
/// A Form with validation: the title is required and limited in length;
/// Save is disabled until the form is valid. Enter in the title moves
/// focus to the body.
class NoteEditorScreen extends ConsumerStatefulWidget {
  const NoteEditorScreen({this.noteId, super.key});

  final String? noteId;

  bool get isNew => noteId == null;

  static const maxTitleLength = 60;

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _body;
  final _bodyFocus = FocusNode();
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.isNew
        ? null
        : ref.read(noteByIdProvider(widget.noteId!));
    _title = TextEditingController(text: existing?.title ?? '');
    _body = TextEditingController(text: existing?.body ?? '');
    _isValid = _validateTitle(_title.text) == null;
    _title.addListener(_revalidate);
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  /// Validators return an error message, or null when the value is valid.
  static String? _validateTitle(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'A title is required';
    if (text.length > NoteEditorScreen.maxTitleLength) {
      return 'Keep the title under ${NoteEditorScreen.maxTitleLength} characters';
    }
    return null;
  }

  void _revalidate() {
    final valid = _validateTitle(_title.text) == null;
    if (valid != _isValid) setState(() => _isValid = valid);
  }

  void _save() {
    // validate() runs every field's validator and shows the messages.
    if (!_formKey.currentState!.validate()) return;
    final notes = ref.read(notesProvider.notifier);
    if (widget.isNew) {
      notes.add(title: _title.text.trim(), body: _body.text.trim());
    } else {
      final existing = ref.read(noteByIdProvider(widget.noteId!));
      if (existing != null) {
        notes.updateNote(
          existing.copyWith(title: _title.text.trim(), body: _body.text.trim()),
        );
      }
    }
    context.pop();
  }

  void _delete() {
    ref.read(notesProvider.notifier).remove(widget.noteId!);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? 'New note' : 'Edit note'),
        actions: [
          if (!widget.isNew)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          IconButton(
            tooltip: 'Summarise',
            icon: const Icon(Icons.auto_awesome_outlined),
            onPressed: () => SummarySheet.show(context, _body.text),
          ),
          IconButton(
            tooltip: 'Save',
            icon: const Icon(Icons.check),
            onPressed: _isValid ? _save : null, // disabled until valid
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        // Validate as the user types, but only after they interacted.
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                controller: _title,
                autofocus: widget.isNew,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: NoteEditorScreen.maxTitleLength,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: _validateTitle,
                // Enter/Next moves focus to the body field.
                onFieldSubmitted: (_) => _bodyFocus.requestFocus(),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextFormField(
                  controller: _body,
                  focusNode: _bodyFocus,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Note',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
