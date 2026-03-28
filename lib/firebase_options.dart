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
        return linux;
      default:
        throw UnsupportedError(
          'Нет конфигурации Firebase для этой платформы. Запустите: flutterfire configure',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAV5FHibM7mhIGd5w5PmujgqRDjhazCp4o',
    appId: '1:1043589552203:web:efb0b0b8c085a46d5f15ce',
    messagingSenderId: '1043589552203',
    projectId: 'prakt7rpm',
    authDomain: 'prakt7rpm.firebaseapp.com',
    storageBucket: 'prakt7rpm.firebasestorage.app',
    measurementId: 'G-S8R7N5GCCF',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyADfZ93jzu8U_OwLNpeb8CGkXQGULC4BnA',
    appId: '1:1043589552203:android:3663ede28b58ba6a5f15ce',
    messagingSenderId: '1043589552203',
    projectId: 'prakt7rpm',
    storageBucket: 'prakt7rpm.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDi27PuGr8Zw73P9kTqUTI0o460FAXcXHU',
    appId: '1:1043589552203:ios:6e0cb2157902954d5f15ce',
    messagingSenderId: '1043589552203',
    projectId: 'prakt7rpm',
    storageBucket: 'prakt7rpm.firebasestorage.app',
    iosBundleId: 'com.prakt8.prakt8Shop',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDi27PuGr8Zw73P9kTqUTI0o460FAXcXHU',
    appId: '1:1043589552203:ios:6e0cb2157902954d5f15ce',
    messagingSenderId: '1043589552203',
    projectId: 'prakt7rpm',
    storageBucket: 'prakt7rpm.firebasestorage.app',
    iosBundleId: 'com.prakt8.prakt8Shop',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAV5FHibM7mhIGd5w5PmujgqRDjhazCp4o',
    appId: '1:1043589552203:web:c0eaf88e97a745f15f15ce',
    messagingSenderId: '1043589552203',
    projectId: 'prakt7rpm',
    authDomain: 'prakt7rpm.firebaseapp.com',
    storageBucket: 'prakt7rpm.firebasestorage.app',
    measurementId: 'G-FGNTCC6P8D',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'AIzaSyPlaceholderReplaceWithFlutterFireConfigure',
    appId: '1:000000000000:web:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'prakt8-shop-placeholder',
    storageBucket: 'prakt8-shop-placeholder.appspot.com',
  );
}