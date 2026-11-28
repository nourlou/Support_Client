import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DefaultFirebaseOptions {
  // Android (valeurs de google-services.json)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCk0mKrVHxsoxbjk2PKmgkCd27QYSzNRSk',
    appId: '1:832625686691:android:a58e83835d136a34562716',
    messagingSenderId: '832625686691',
    projectId: 'devmob-supportclient-cb66c',
    storageBucket: 'devmob-supportclient-cb66c.firebasestorage.app',
  );

  // Web / Chrome (valeurs de l'application Web)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBX46oGfTsHbuuvULKGsShLiz8EnXXCev8',
    appId: '1:832625686691:web:eee870ba94e715b8562716',
    messagingSenderId: '832625686691',
    projectId: 'devmob-supportclient-cb66c',
    authDomain: 'devmob-supportclient-cb66c.firebaseapp.com',
    storageBucket: 'devmob-supportclient-cb66c.firebasestorage.app',
    measurementId: 'G-KE5QQCWKT7',
  );

  static FirebaseOptions get currentPlatform => kIsWeb ? web : android;
}