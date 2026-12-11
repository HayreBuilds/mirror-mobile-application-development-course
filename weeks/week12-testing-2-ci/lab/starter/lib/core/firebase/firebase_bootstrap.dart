import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';

/// Set to true to use the local Firebase Emulator Suite instead of the
/// real project:
///   flutter run --dart-define=USE_FIREBASE_EMULATOR=true
const useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');

/// The computer that runs the emulators, as seen from the device. Leave it
/// empty on the Android emulator, the iOS simulator and Chrome. On a
/// physical phone on the same Wi-Fi, pass the computer's address:
///   --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.20
const emulatorHostOverride = String.fromEnvironment('FIREBASE_EMULATOR_HOST');

/// Firestore uses 8081 so that it does not clash with the course REST
/// backend on 8080. Keep it in step with `firebase.json`.
const firestoreEmulatorPort = 8081;

/// Starts Firebase and, when asked, points the SDKs at the emulators.
Future<void> initialiseFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!useEmulator) return;

  // The Android emulator reaches the host machine at 10.0.2.2.
  final host = emulatorHostOverride.isNotEmpty
      ? emulatorHostOverride
      : !kIsWeb && Platform.isAndroid
      ? '10.0.2.2'
      : 'localhost';
  await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(host, firestoreEmulatorPort);
  await FirebaseStorage.instance.useStorageEmulator(host, 9199);
  debugPrint('Using the Firebase emulators on $host');
}
