import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyBpvZBOktlfLYVslwqFdx5e5nsBRe5bFo8',
        appId: '1:246322838827:web:80c8b36877db0be32f4165',
        messagingSenderId: '246322838827',
        projectId: 'resq-on',
        authDomain: 'resq-on.firebaseapp.com',
        storageBucket: 'resq-on.firebasestorage.app',
        measurementId: 'G-T3T6W2NS08',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: 'AIzaSyBpvZBOktlfLYVslwqFdx5e5nsBRe5bFo8',
          appId: '1:246322838827:android:17b4ef4d2a42548818d96e',
          messagingSenderId: '246322838827',
          projectId: 'resq-on',
          storageBucket: 'resq-on.firebasestorage.app',
          databaseURL: 'https://resq-on-default-rtdb.firebaseio.com',
        );

      case TargetPlatform.iOS:
        return const FirebaseOptions(
          apiKey: 'AIzaSyBpvZBOktlfLYVslwqFdx5e5nsBRe5bFo8',
          appId: '1:246322838827:ios:XXXXXXXXXXXX',
          messagingSenderId: '246322838827',
          projectId: 'resq-on',
          storageBucket: 'resq-on.firebasestorage.app',
          iosBundleId: 'com.example.iotAccidentAlert',
        );
      case TargetPlatform.macOS:
        return const FirebaseOptions(
          apiKey: 'AIzaSyBpvZBOktlfLYVslwqFdx5e5nsBRe5bFo8',
          appId: '1:246322838827:ios:XXXXXXXXXXXX',
          messagingSenderId: '246322838827',
          projectId: 'resq-on',
          storageBucket: 'resq-on.firebasestorage.app',
          iosBundleId: 'com.example.iotAccidentAlert',
        );
      case TargetPlatform.windows:
        return const FirebaseOptions(
          apiKey: 'AIzaSyBpvZBOktlfLYVslwqFdx5e5nsBRe5bFo8',
          appId: '1:246322838827:web:80c8b36877db0be32f4165',
          messagingSenderId: '246322838827',
          projectId: 'resq-on',
          authDomain: 'resq-on.firebaseapp.com',
          storageBucket: 'resq-on.firebasestorage.app',
          databaseURL: 'https://resq-on-default-rtdb.firebaseio.com',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }
}
