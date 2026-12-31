// Generated Firebase configuration entry point.
// Recommended setup:
//   dart pub global activate flutterfire_cli
//   flutterfire configure
// FlutterFire will generate platform-specific Firebase options for your project.
// Replace this file with the generated firebase_options.dart before enabling Firebase.
//
// The app intentionally remains runnable in local demo mode until Firebase is
// configured. Never commit private service-account keys.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'Firebase is not configured. Run `flutterfire configure` and replace '
      'lib/firebase_options.dart with the generated file.',
    );
  }
  static bool get isConfigured => false;
  static String get setupHint => kIsWeb
      ? 'Configure Firebase for Web with FlutterFire CLI.'
      : 'Add generated Firebase options and google-services.json, then configure FlutterFire.';
}
