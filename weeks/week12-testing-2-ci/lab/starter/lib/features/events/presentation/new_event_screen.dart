import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/network/app_exception.dart';
import '../data/events_providers.dart';
import '../domain/event.dart';

/// Creates an event on the server (POST /events).
class NewEventScreen extends ConsumerStatefulWidget {
  const NewEventScreen({super.key});

  @override
  ConsumerState<NewEventScreen> createState() => _NewEventScreenState();
}

class _NewEventScreenState extends ConsumerState<NewEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  Venue _venue = Venue.mainCampus;
  // The `now` provider, not DateTime.now(), so tests can fix the clock.
  late DateTime _start = ref.read(nowProvider).add(const Duration(days: 1));
  bool _isFree = true;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: ref.read(nowProvider).subtract(const Duration(days: 365)),
      lastDate: ref.read(nowProvider).add(const Duration(days: 365 * 2)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null) return;
    setState(() {
      _start = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final draft = Event(
      id: '', // assigned by the server
      title: _title.text.trim(),
      start: _start,
      venue: _venue,
      description: _description.text.trim(),
      isFree: _isFree,
    );
    try {
      await ref.read(eventsProvider.notifier).create(draft);
      if (!mounted) return;
      context.pop();
    } on AppException catch (e) {
      // The sealed type lets the UI say something specific per case.
      final text = switch (e) {
        ValidationException() => 'The server rejected the event: ${e.message}',
        NetworkException() =>
          'Could not reach the server. Check the connection and try again.',
        ServerException() ||
        NotFoundException() ||
        ParseException() => e.message,
      };
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New event'),
        actions: [
          IconButton(
            tooltip: 'Save',
            icon: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'A title is required' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<Venue>(
              initialValue: _venue,
              decoration: const InputDecoration(labelText: 'Venue'),
              items: [
                for (final v in Venue.values)
                  DropdownMenuItem(value: v, child: Text(v.label)),
              ],
              onChanged: (v) => setState(() => _venue = v ?? _venue),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(DateFormat.yMMMd().add_jm().format(_start)),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _pickStart,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Free'),
              value: _isFree,
              onChanged: (v) => setState(() => _isFree = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
          ],
        ),
      ),
    );
  }
}
