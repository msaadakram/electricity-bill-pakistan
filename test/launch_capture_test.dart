import 'dart:io';
import 'dart:ui' as ui;

import 'package:billchecker/app.dart';
import 'package:billchecker/ui/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  const families = {
    'ArchivoBlack': ['assets/fonts/ArchivoBlack-400.ttf'],
    'PlusJakartaSans': [
      'assets/fonts/PlusJakartaSans-400.ttf',
      'assets/fonts/PlusJakartaSans-500.ttf',
      'assets/fonts/PlusJakartaSans-600.ttf',
      'assets/fonts/PlusJakartaSans-700.ttf',
      'assets/fonts/PlusJakartaSans-800.ttf',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await iconLoader.load();
}

void main() {
  testWidgets('capture launch reveal', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _loadFonts();

    AppMotion.launchOverride = true;
    addTearDown(() => AppMotion.launchOverride = null);

    Directory('/tmp/kilo').createSync(recursive: true);

    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(key: key, child: const BillCheckerApp()),
    );

    Future<void> capture(String name) async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('/tmp/kilo/$name.png')
            .writeAsBytesSync(data!.buffer.asUint8List());
      });
    }

    var elapsed = 0;
    for (final mark in [140, 300, 460, 640, 760, 900, 1200]) {
      await tester.pump(Duration(milliseconds: mark - elapsed));
      elapsed = mark;
      await tester.pump(const Duration(milliseconds: 16));
      await capture('reveal_$mark');
    }
    await tester.pumpAndSettle();
  });
}
