import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      if (kIsWeb) {
        // Skip Firebase initialization on web for now (requires proper config)
        debugPrint('Firebase initialization skipped on web (requires configuration)');
        _initialized = true;
        return;
      }
      
      await Firebase.initializeApp(
        options: kIsWeb
            ? const FirebaseOptions(
                apiKey: 'YOUR_WEB_API_KEY',
                appId: 'YOUR_WEB_APP_ID',
                messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
                projectId: 'YOUR_PROJECT_ID',
                authDomain: 'YOUR_AUTH_DOMAIN',
                storageBucket: 'YOUR_STORAGE_BUCKET',
              )
            : null,
      );
      _initialized = true;
      debugPrint('Firebase initialized successfully');
    } catch (e) {
      debugPrint('Firebase initialization error: $e');
      // Don't rethrow - allow app to continue without Firebase
      _initialized = true;
    }
  }
}
