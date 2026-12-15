import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_martix/app.dart';
import 'package:yas_martix/core/navigation/app_routes.dart';

import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:yas_martix/core/app/app_dependencies.dart';

import 'fake_backend.dart';

/// A screen size the app must support.
class TestDevice {
  final String name;
  final Size size;
  const TestDevice(this.name, this.size);

  @override
  String toString() => "$name ${size.width.toInt()}x${size.height.toInt()}";
}

/// From the smallest phone still in use to a desktop browser.
const devices = [
  TestDevice("small phone", Size(320, 568)),
  TestDevice("android phone", Size(360, 690)),
  TestDevice("iphone", Size(390, 844)),
  TestDevice("large phone", Size(430, 932)),
  TestDevice("phone landscape", Size(844, 390)),
  TestDevice("tablet", Size(768, 1024)),
  TestDevice("tablet landscape", Size(1024, 768)),
  TestDevice("desktop", Size(1440, 900)),
];

/// 1.0 = default, 1.3 = "large text" setting, 2.0 = largest accessibility size.
const textScales = [1.0, 1.3, 2.0];

/// How to reach one screen: a route name and, when needed, its argument.
class ScreenCase {
  final String name;
  final String route;

  /// Puts the app in the right state first (items in the cart, an order...).
  final void Function(BuildContext context)? prepare;

  /// Built from the app's loaded catalogue (a product, a brand...).
  final Object? Function(BuildContext context)? arguments;

  /// Extra taps after opening, e.g. switching a bottom-bar tab.
  final Future<void> Function(WidgetTester tester)? afterOpen;

  const ScreenCase(
    this.name,
    this.route, {
    this.prepare,
    this.arguments,
    this.afterOpen,
  });
}

/// Runs the real [App] at [device], [textScale] and [brightness],
/// opens [screen], and returns every Flutter error it reported
/// (overflow, layout and build errors), instead of stopping at the first.
Future<List<String>> pumpScreen(
  WidgetTester tester, {
  required ScreenCase screen,
  required TestDevice device,
  required double textScale,
  required Brightness brightness,
}) async {
  final errors = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString().split("\n").first;
    // Point at the widget in lib/ that caused it, e.g. "home_header.dart:31".
    final source = RegExp(
      r"lib/(\S+\.dart):(\d+)",
    ).firstMatch(details.toString());
    final where = source == null
        ? ""
        : " [${source.group(1)}:${source.group(2)}]";
    final entry = "$message$where";
    if (!errors.contains(entry)) errors.add(entry);
  };

  tester.view.physicalSize = device.size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;

  try {
    await pumpApp(tester);

    final context = tester.element(find.byType(Navigator).first);
    screen.prepare?.call(context);
    if (screen.route != AppRoutes.navigationMenu) {
      Navigator.of(
        context,
      ).pushNamed(screen.route, arguments: screen.arguments?.call(context));
    }
    await settle(tester);
    await screen.afterOpen?.call(tester);
    await settle(tester);

    final exception = tester.takeException();
    if (exception != null) errors.add(exception.toString().split("\n").first);
  } finally {
    // Remove the app so timers (carousel, animations) stop before the next run.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    FlutterError.onError = previous;
  }
  return errors;
}

/// Starts the real app (real router, cubits and themes) with the
/// bundled catalogue, on [initialRoute].
Future<void> pumpApp(
  WidgetTester tester, {
  String initialRoute = AppRoutes.navigationMenu,
  AppDependencies? dependencies,
}) async {
  // Every run starts on a fresh device: no saved cart, wishlist or email.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  await tester.pumpWidget(
    App(
      key: UniqueKey(),
      dependencies: dependencies ?? testDependencies(),
      initialRoute: initialRoute,
    ),
  );
  await settle(tester);
}

/// Lets loading, page transitions and image decoding finish without
/// waiting for endless animations (Lottie, carousel) to stop.
/// Use it instead of pumpAndSettle, which never ends on these screens.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pump(const Duration(milliseconds: 600));
}

void resetView(WidgetTester tester) {
  tester.view.reset();
  tester.platformDispatcher.clearAllTestValues();
}
