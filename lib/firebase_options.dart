import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }


  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCapy2_tqDgwcJvPFrTcG8YcycA6O_j5Vg',
    appId: '1:299553984998:android:e5b2a686951aa77b4f4627',
    messagingSenderId: '299553984998',
    projectId: 'agarwal-store-6bb9d',
    storageBucket: 'agarwal-store-6bb9d.firebasestorage.app',
  );

}