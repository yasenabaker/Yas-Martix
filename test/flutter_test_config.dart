import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Runs before every test file: loads the app's real Inter font, so text
/// widths (and overflow checks) match what users see instead of the
/// wider default test font.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final inter = FontLoader("Inter");
  for (final file in Directory("assets/fonts").listSync()) {
    if (file.path.endsWith(".ttf")) {
      final bytes = File(file.path).readAsBytesSync();
      inter.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
  }
  await inter.load();

  // Device storage lives in memory during tests.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  await testMain();
}
