import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/heat_banner.dart';
import 'package:rasa/core/widgets/heat_ribbon.dart';
import 'package:rasa/core/widgets/heat_ring.dart';
import 'package:rasa/core/widgets/motion/press_scale.dart';
import 'package:rasa/core/widgets/motion/reveal.dart';
import 'package:rasa/core/widgets/photo_card.dart';
import 'package:rasa/core/widgets/poster_deck.dart';
import 'package:rasa/core/widgets/ticket_border.dart';

Future<void> _pump(WidgetTester tester, Widget child, {bool still = false}) =>
    tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Scaffold(body: child),
        ),
      ),
    );

void main() {
  testWidgets('Reveal fades its child in and then rests', (tester) async {
    await _pump(tester, const Reveal(order: 2, child: Text('hi')));
    double opacity() => tester
        .widget<Opacity>(
          find.ancestor(of: find.text('hi'), matching: find.byType(Opacity)),
        )
        .opacity;
    expect(opacity(), 0);
    await tester.pumpAndSettle();
    expect(opacity(), 1);
  });

  testWidgets('Reveal shows its child at once with less motion', (
    tester,
  ) async {
    await _pump(tester, const Reveal(child: Text('hi')), still: true);
    expect(find.byType(Opacity), findsNothing);
    expect(find.text('hi'), findsOneWidget);
  });

  testWidgets('PressScale gives under the finger and lets the tap through', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      Center(
        child: PressScale(
          child: TextButton(onPressed: () => taps++, child: const Text('go')),
        ),
      ),
    );
    double scale() =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;
    final touch = await tester.startGesture(tester.getCenter(find.text('go')));
    await tester.pump();
    expect(scale(), lessThan(1));
    await touch.up();
    await tester.pumpAndSettle();
    expect(scale(), 1);
    expect(taps, 1);
  });

  testWidgets('PhotoCard: the card and its button are tapped apart', (
    tester,
  ) async {
    final taps = <String>[];
    await _pump(
      tester,
      Center(
        child: SizedBox(
          width: 180,
          height: 240,
          child: PhotoCard(
            url: null,
            title: 'Saffron Room',
            caption: 'Vijay Nagar',
            topLeft: const PhotoTag(label: '4.8', icon: Icons.star_rounded),
            topRight: IconButton(
              onPressed: () => taps.add('heart'),
              icon: const Icon(Icons.favorite),
            ),
            onTap: () => taps.add('card'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Saffron Room'), warnIfMissed: false);
    await tester.tap(find.byIcon(Icons.favorite));
    expect(taps, ['card', 'heart']);
    expect(find.text('4.8'), findsOneWidget);
  });

  testWidgets('PosterDeck swipes to the next poster', (tester) async {
    await _pump(
      tester,
      PosterDeck(
        count: 3,
        height: 300,
        builder: (_, i, turn) => Center(child: Text('$i ${turn.round()}')),
      ),
    );
    expect(find.text('0 0'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(find.text('1 0'), findsOneWidget);
  });

  testWidgets('HeatBanner, HeatRing and HeatRibbon build and settle', (
    tester,
  ) async {
    var taps = 0;
    await _pump(
      tester,
      ListView(
        children: [
          HeatBanner(
            title: 'Host',
            body: 'For nine',
            icon: Icons.celebration,
            onTap: () => taps++,
          ),
          const HeatRibbon(text: 'Own the night.'),
          const Center(
            child: HeatRing(value: 0.6, size: 80, child: Text('60%')),
          ),
          const SizedBox(height: 900),
        ],
      ),
    );
    await tester.tap(find.text('Host'));
    await tester.drag(find.byType(ListView), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  test('TicketBorder bites the edge where the stub tears off', () {
    const box = Rect.fromLTWH(0, 0, 300, 100);
    final path = const TicketBorder(stub: 80).getOuterPath(box);
    expect(path.contains(const Offset(80, 4)), isFalse);
    expect(path.contains(const Offset(80, 96)), isFalse);
    expect(path.contains(const Offset(80, 50)), isTrue);
    expect(path.contains(const Offset(150, 4)), isTrue);
  });
}
