import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return ios;
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCigQWWOqQjfs_Wx0WNdHDUNKhKQ3LPnUM',
    appId: '1:913399418731:android:acb2b558295196d38ac62e',
    messagingSenderId: '913399418731',
    projectId: 'backupfor-homestate-das-2c5tpr',
    storageBucket: 'backupfor-homestate-das-2c5tpr.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBb-a8aEX85TMMIx-kznH7IB-Q_s7zZYQs',
    appId: '1:913399418731:ios:ade105d5c39b573c8ac62e',
    messagingSenderId: '913399418731',
    projectId: 'backupfor-homestate-das-2c5tpr',
    storageBucket: 'backupfor-homestate-das-2c5tpr.firebasestorage.app',
    iosBundleId: 'com.beltechnologies.bos',
  );
}
