// Placeholder configuration.
//
// Generate the real file for your own Firebase project:
//   dart pub global activate flutterfire_cli
//   flutterfire configure
// which writes lib/firebase_options.dart. Move it here (or update the
// import) and never commit an options file for a project you do not own.
//
// The values below are not secret — they identify the project to
// Firebase's servers; access is controlled by the security rules in
// firebase/firestore.rules. They are placeholders and will not work
// until you run `flutterfire configure`.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'This course configures Android, iOS and web. Run `flutterfire '
          'configure` to add another platform.',
        );
    }
  }

  static const android = FirebaseOptions(
    apiKey: 'REPLACE_WITH_YOUR_ANDROID_API_KEY',
    appId: 'REPLACE_WITH_YOUR_ANDROID_APP_ID',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'campus-companion-demo',
    storageBucket: 'campus-companion-demo.appspot.com',
  );

  static const ios = FirebaseOptions(
    apiKey: 'REPLACE_WITH_YOUR_IOS_API_KEY',
    appId: 'REPLACE_WITH_YOUR_IOS_APP_ID',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'campus-companion-demo',
    storageBucket: 'campus-companion-demo.appspot.com',
    iosBundleId: 'et.edu.aau.campusCompanion',
  );

  static const web = FirebaseOptions(
    apiKey: 'REPLACE_WITH_YOUR_WEB_API_KEY',
    appId: 'REPLACE_WITH_YOUR_WEB_APP_ID',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'campus-companion-demo',
    storageBucket: 'campus-companion-demo.appspot.com',
  );
}
