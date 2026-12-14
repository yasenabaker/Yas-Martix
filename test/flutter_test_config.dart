import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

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
  await testMain();
}
