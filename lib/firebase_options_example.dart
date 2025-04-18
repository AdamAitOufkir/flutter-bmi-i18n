// filepath: c:\Users\Adam\Desktop\Projects\bmifirebase\lib\firebase_options_example.dart
// Example Firebase options file with placeholder values
// Copy this file to firebase_options.dart and replace with your actual values
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR-API-KEY-HERE',
    appId: 'YOUR-APP-ID-HERE',
    messagingSenderId: 'YOUR-SENDER-ID-HERE',
    projectId: 'YOUR-PROJECT-ID-HERE',
    authDomain: 'YOUR-AUTH-DOMAIN-HERE',
    storageBucket: 'YOUR-STORAGE-BUCKET-HERE',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR-API-KEY-HERE',
    appId: 'YOUR-APP-ID-HERE',
    messagingSenderId: 'YOUR-SENDER-ID-HERE',
    projectId: 'YOUR-PROJECT-ID-HERE',
    storageBucket: 'YOUR-STORAGE-BUCKET-HERE',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR-API-KEY-HERE',
    appId: 'YOUR-APP-ID-HERE',
    messagingSenderId: 'YOUR-SENDER-ID-HERE',
    projectId: 'YOUR-PROJECT-ID-HERE',
    storageBucket: 'YOUR-STORAGE-BUCKET-HERE',
    iosBundleId: 'YOUR-IOS-BUNDLE-ID-HERE',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'YOUR-API-KEY-HERE',
    appId: 'YOUR-APP-ID-HERE',
    messagingSenderId: 'YOUR-SENDER-ID-HERE',
    projectId: 'YOUR-PROJECT-ID-HERE',
    storageBucket: 'YOUR-STORAGE-BUCKET-HERE',
    iosBundleId: 'YOUR-IOS-BUNDLE-ID-HERE',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'YOUR-API-KEY-HERE',
    appId: 'YOUR-APP-ID-HERE',
    messagingSenderId: 'YOUR-SENDER-ID-HERE',
    projectId: 'YOUR-PROJECT-ID-HERE',
    authDomain: 'YOUR-AUTH-DOMAIN-HERE',
    storageBucket: 'YOUR-STORAGE-BUCKET-HERE',
  );
}
