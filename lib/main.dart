import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:yas_martix/app.dart';
import 'package:yas_martix/core/app/app_dependencies.dart';
import 'package:yas_martix/firebase_options.dart';

/// Only initialises; the UI starts in [App].
Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // The native splash is for Android and iOS only (`web: false` in
  // pubspec.yaml); on the web the call would throw (APP-37).
  if (!kIsWeb) FlutterNativeSplash.preserve(widgetsBinding: binding);

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final dependencies = AppDependencies.firebase();
  final initialRoute = await dependencies.initialRoute();

  runApp(App(dependencies: dependencies, initialRoute: initialRoute));
  if (!kIsWeb) FlutterNativeSplash.remove();
}
