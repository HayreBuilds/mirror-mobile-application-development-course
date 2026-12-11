import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/firebase/firebase_bootstrap.dart';

Future<void> main() async {
  // Platform channels must be ready before Firebase starts.
  WidgetsFlutterBinding.ensureInitialized();
  await initialiseFirebase();

  runApp(const ProviderScope(child: CampusCompanionApp()));
}
