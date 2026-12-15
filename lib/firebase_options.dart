// Firebase configuration for project "yas-martix" (Spark, no-cost plan).
// These values identify the app to Firebase; they are not secrets.
// Access to data is protected by Firestore Security Rules (firestore.rules).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => web, // Windows / desktop use the web app registration.
    };
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBgL3Y4b1yM-3gf-s0hFwMHHYNzEDKUTkY',
    appId: '1:774010655018:web:0de9578a16c1844f314e53',
    messagingSenderId: '774010655018',
    projectId: 'yas-martix',
    authDomain: 'yas-martix.firebaseapp.com',
    storageBucket: 'yas-martix.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCtXFXXG11_PcnChstPjCfu0SCHO1Cn_iA',
    appId: '1:774010655018:android:ac2d6414a6c89582314e53',
    messagingSenderId: '774010655018',
    projectId: 'yas-martix',
    storageBucket: 'yas-martix.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDkkXnGouLm_4Z9AIS3O2Ec3juy7E-knaE',
    appId: '1:774010655018:ios:6f82da51f6211df6314e53',
    messagingSenderId: '774010655018',
    projectId: 'yas-martix',
    storageBucket: 'yas-martix.firebasestorage.app',
    iosBundleId: 'com.example.yasMartix',
  );
}
