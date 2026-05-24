import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
    apiKey: 'AIzaSyCC3ocZbmqZyCo003MnBzOm9WDFB_lsLdc',
    appId: '1:634836105720:web:112c9fbc1d079b44743e0d',
    messagingSenderId: '634836105720',
    projectId: 'creator-mind-9e81d',
    authDomain: 'creator-mind-9e81d.firebaseapp.com',
    storageBucket: 'creator-mind-9e81d.firebasestorage.app',
    measurementId: 'G-VK4KCX4QGL',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDT9stOzWPXthieXe0vO4G-qTn2W5t10ws',
    appId: '1:634836105720:android:6cceeb3faa42325b743e0d',
    messagingSenderId: '634836105720',
    projectId: 'creator-mind-9e81d',
    storageBucket: 'creator-mind-9e81d.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA01w0Bb1I--epDwmNRi1GY6HaGUsUws-4',
    appId: '1:634836105720:ios:4d5b31061468d7ab743e0d',
    messagingSenderId: '634836105720',
    projectId: 'creator-mind-9e81d',
    storageBucket: 'creator-mind-9e81d.firebasestorage.app',
    iosBundleId: 'com.surewholesaller.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA01w0Bb1I--epDwmNRi1GY6HaGUsUws-4',
    appId: '1:634836105720:ios:4d5b31061468d7ab743e0d',
    messagingSenderId: '634836105720',
    projectId: 'creator-mind-9e81d',
    storageBucket: 'creator-mind-9e81d.firebasestorage.app',
    iosBundleId: 'com.surewholesaller.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyCC3ocZbmqZyCo003MnBzOm9WDFB_lsLdc',
    appId: '1:634836105720:web:5a1f62b3c9d0980c743e0d',
    messagingSenderId: '634836105720',
    projectId: 'creator-mind-9e81d',
    authDomain: 'creator-mind-9e81d.firebaseapp.com',
    storageBucket: 'creator-mind-9e81d.firebasestorage.app',
    measurementId: 'G-64L7Y3WQV4',
  );
}
