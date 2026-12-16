import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:yas_martix/admin/admin_app.dart';
import 'package:yas_martix/admin/admin_dependencies.dart';
import 'package:yas_martix/firebase_options.dart';

/// The admin panel's entry point:
/// `flutter run -d chrome -t lib/main_admin.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Clean browser paths: /dashboard instead of /#/dashboard (video 59).
  usePathUrlStrategy();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(AdminApp(dependencies: AdminDependencies.firebase()));
}
