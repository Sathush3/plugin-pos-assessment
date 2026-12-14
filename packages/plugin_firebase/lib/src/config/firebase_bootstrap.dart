import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Initializes Firebase from configuration supplied at build time.
///
/// Nothing project-specific is committed. Provide your own Firebase project
/// values with `--dart-define` (or a JSON file via
/// `--dart-define-from-file`):
///
/// ```bash
/// flutter run --dart-define-from-file=dart_defines.json
/// ```
///
/// See each app's `dart_defines.example.json` for the expected keys.
///
/// When no values are supplied, initialization falls back to
/// `Firebase.initializeApp()`, which reads the platform configuration files
/// (`google-services.json` on Android, `GoogleService-Info.plist` on Apple
/// platforms). Web has no platform files, so a web build without the defines
/// fails with a descriptive [StateError] instead.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const _authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');

  /// The supplied configuration, or `null` when it is incomplete.
  static FirebaseOptions? get options {
    if (_apiKey.isEmpty || _appId.isEmpty || _projectId.isEmpty) {
      return null;
    }

    return FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: _messagingSenderId,
      projectId: _projectId,
      storageBucket: _storageBucket.isEmpty ? null : _storageBucket,
      authDomain: _authDomain.isEmpty ? null : _authDomain,
    );
  }

  /// Initializes Firebase exactly once for the app process.
  static Future<void> initialize() async {
    final options = FirebaseBootstrap.options;
    if (options == null) {
      if (kIsWeb) {
        throw StateError(
          'Web builds need Firebase configuration: pass '
          '--dart-define-from-file=dart_defines.json (see '
          'dart_defines.example.json).',
        );
      }
      await Firebase.initializeApp();
      return;
    }

    await Firebase.initializeApp(options: options);
  }
}
