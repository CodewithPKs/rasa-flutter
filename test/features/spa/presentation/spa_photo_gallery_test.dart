import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/art_image.dart';
import 'package:rasa/features/spa/presentation/widgets/spa_photo_gallery.dart';

void main() {
  Future<void> pump(WidgetTester tester, List<String> photos) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(body: SpaPhotoGallery(photos: photos)),
        ),
      );

  testWidgets('no photos shows the placeholder art and no pager', (
    tester,
  ) async {
    await pump(tester, const []);
    expect(find.byType(PageView), findsNothing);
    expect(find.byType(ArtImage), findsOneWidget);
    expect(find.byKey(const Key('spaGallery_dot_0')), findsNothing);
  });

  testWidgets('several photos get a pager and one dot each, first active', (
    tester,
  ) async {
    await pump(tester, const [
      'https://cdn.example.com/a.jpg',
      'https://cdn.example.com/b.jpg',
      'https://cdn.example.com/c.jpg',
    ]);
    expect(find.byType(PageView), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(Key('spaGallery_dot_$i')), findsOneWidget);
    }
    final first = tester.getSize(find.byKey(const Key('spaGallery_dot_0')));
    final second = tester.getSize(find.byKey(const Key('spaGallery_dot_1')));
    expect(first.width, greaterThan(second.width));
  });

  testWidgets('a single photo needs no dots', (tester) async {
    await pump(tester, const ['https://cdn.example.com/a.jpg']);
    expect(find.byType(PageView), findsOneWidget);
    expect(find.byKey(const Key('spaGallery_dot_0')), findsNothing);
  });
}
