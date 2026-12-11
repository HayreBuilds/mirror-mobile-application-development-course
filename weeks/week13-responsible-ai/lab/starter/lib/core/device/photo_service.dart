import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/app_exception.dart';

part 'photo_service.g.dart';

/// Picks an image and uploads it to Firebase Storage.
abstract interface class PhotoService {
  /// Returns the chosen file, or null when the user cancelled.
  Future<File?> pick({required bool fromCamera});

  /// Uploads [file] under `lost_found/<uid>/` and returns its URL.
  Future<String> upload(File file, {required String uid});
}

class FirebasePhotoService implements PhotoService {
  FirebasePhotoService(this._picker, this._storage);

  final ImagePicker _picker;
  final FirebaseStorage _storage;

  @override
  Future<File?> pick({required bool fromCamera}) async {
    // image_picker asks for the camera permission itself; a refusal
    // arrives as a PlatformException.
    final picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      // Resize before upload: a modern phone photo is several megabytes.
      maxWidth: 1600,
      imageQuality: 85,
    );
    return picked == null ? null : File(picked.path);
  }

  @override
  Future<String> upload(File file, {required String uid}) async {
    try {
      final name = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      // The path must start with the uid: the Storage rules only allow a
      // user to write inside their own folder.
      final ref = _storage.ref('lost_found/$uid/$name');
      await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw switch (e.code) {
        'unauthorized' => const ValidationException(
          'You may only upload to your own folder',
        ),
        'canceled' => const ValidationException('Upload cancelled'),
        _ => ServerException(0, e.message ?? 'Upload failed (${e.code})'),
      };
    }
  }
}

@riverpod
PhotoService photoService(Ref ref) =>
    FirebasePhotoService(ImagePicker(), FirebaseStorage.instance);
