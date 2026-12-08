import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/widgets/app_network_image.dart';

/// Pictures of real pages with fake data, to look at while designing. They
/// are written to `build/previews/` only when asked for:
///
///     flutter test --dart-define=PREVIEW=true test/features/…_test.dart
///
/// Without the flag [shoot] does nothing, so tests may call it freely.
const bool previewsOn = bool.fromEnvironment('PREVIEW');

bool _ready = false;

/// Loads the app's fonts and icons and makes every network image show a
/// bundled photo. Call it before `pumpWidget` in a test that calls [shoot].
Future<void> preparePreview(WidgetTester tester) async {
  if (!previewsOn) return;
  await tester.runAsync(() async {
    if (!_ready) {
      _ready = true;
      Future<void> font(String family, List<String> files) async {
        final loader = FontLoader(family);
        for (final f in files) {
          loader.addFont(rootBundle.load(f));
        }
        await loader.load();
      }

      await font('Playfair Display', [
        for (final w in ['400', '500', '600', '400i', '800i'])
          'assets/fonts/PlayfairDisplay-$w.ttf',
      ]);
      await font('Plus Jakarta Sans', [
        for (final w in ['400', '500', '600', '700'])
          'assets/fonts/PlusJakartaSans-$w.ttf',
      ]);
      await font('MaterialIcons', ['fonts/MaterialIcons-Regular.otf']);
    }
  });
  const photos = [
    AppAssets.welcomePhoto,
    AppAssets.spaPhoto,
    AppAssets.eveningPhoto,
    AppAssets.staysPhoto,
    AppAssets.duskPhoto,
    AppAssets.rooftopPhoto,
  ];
  AppNetworkImage.debugProvider = (url) =>
      AssetImage(photos[url.hashCode.abs() % photos.length]);
  addTearDown(() => AppNetworkImage.debugProvider = null);
}

/// Writes what is on screen to `build/previews/<name>.png`.
Future<void> shoot(WidgetTester tester, String name) async {
  if (!previewsOn) return;
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pump(const Duration(milliseconds: 400));
  await tester.runAsync(() async {
    final view = tester.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    final image = await layer.toImage(
      Offset.zero & tester.view.physicalSize,
      pixelRatio: 1,
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/previews/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
}

/// A phone screen of [width] × [height] for this test. [ratio] 2 keeps
/// pictures sharp but small.
void usePhone(
  WidgetTester tester, {
  double width = 390,
  double height = 844,
  double ratio = 2,
}) {
  tester.view.physicalSize = Size(width * ratio, height * ratio);
  tester.view.devicePixelRatio = ratio;
  addTearDown(tester.view.reset);
}
