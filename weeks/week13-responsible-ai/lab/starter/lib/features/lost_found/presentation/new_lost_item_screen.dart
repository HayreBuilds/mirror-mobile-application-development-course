import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/device/location_service.dart';
import '../../../core/device/permission_service.dart';
import '../../../core/device/photo_service.dart';
import '../../../core/network/app_exception.dart';
import '../data/lost_found_repository.dart';
import '../domain/lost_item.dart';

class NewLostItemScreen extends ConsumerStatefulWidget {
  const NewLostItemScreen({super.key});

  @override
  ConsumerState<NewLostItemScreen> createState() => _NewLostItemScreenState();
}

class _NewLostItemScreenState extends ConsumerState<NewLostItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  ItemStatus _status = ItemStatus.lost;
  bool _busy = false;
  File? _photo;
  Place? _place;
  bool _locating = false;

  Future<void> _addPhoto({required bool fromCamera}) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ref
          .read(photoServiceProvider)
          .pick(fromCamera: fromCamera);
      if (file != null && mounted) setState(() => _photo = file);
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      // image_picker reports a refused camera permission as a
      // PlatformException; the user can still choose from the gallery.
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Could not open the ${fromCamera ? 'camera' : 'gallery'}: $e',
          ),
        ),
      );
    }
  }

  Future<void> _addLocation() async {
    setState(() => _locating = true);
    final messenger = ScaffoldMessenger.of(context);
    final permissions = ref.read(permissionServiceProvider);
    try {
      final place = await ref.read(locationServiceProvider).current();
      if (mounted) setState(() => _place = place);
    } on PermissionBlockedException catch (e) {
      // Asking again would do nothing: only the settings screen helps.
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.message),
          action: SnackBarAction(
            label: 'Open settings',
            onPressed: () => permissions.openSettings(),
          ),
        ),
      );
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(lostFoundActionsProvider.notifier)
          .post(
            title: _title.text,
            description: _description.text,
            status: _status,
            photo: _photo,
            place: _place,
          );
      if (mounted) context.pop();
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New post'),
        actions: [
          IconButton(
            tooltip: 'Save',
            icon: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            onPressed: _busy ? null : _save,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<ItemStatus>(
              segments: [
                for (final s in [ItemStatus.lost, ItemStatus.found])
                  ButtonSegment(value: s, label: Text(s.label)),
              ],
              selected: {_status},
              onSelectionChanged: (s) => setState(() => _status = s.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'What is it?'),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'A title is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Where and when? Any details',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            if (_photo != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _photo!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _addPhoto(fromCamera: true),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Take a photo'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _addPhoto(fromCamera: false),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose a photo'),
                ),
                if (_photo != null)
                  TextButton.icon(
                    onPressed: () => setState(() => _photo = null),
                    icon: const Icon(Icons.close),
                    label: const Text('Remove photo'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place_outlined),
              title: Text(_place?.toString() ?? 'No location attached'),
              trailing: _locating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : TextButton(
                      onPressed: _addLocation,
                      child: Text(
                        _place == null ? 'Use my location' : 'Update',
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
