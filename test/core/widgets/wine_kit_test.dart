import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/art/deco_pattern.dart';
import 'package:rasa/core/widgets/art/heat_pattern.dart';
import 'package:rasa/core/widgets/choice_grid.dart';
import 'package:rasa/core/widgets/fire_tile.dart';
import 'package:rasa/core/widgets/ticket_border.dart';
import 'package:rasa/core/widgets/wine_panel.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(child: SizedBox(width: 320, child: child)),
      ),
    ),
  );

  testWidgets('WinePanel: each kind has its own texture', (tester) async {
    late Brightness inside;
    final child = Builder(
      builder: (context) {
        inside = Theme.of(context).brightness;
        return const Text('Inside');
      },
    );
    await pump(tester, WinePanel(child: child));
    expect(find.byType(HeatPattern), findsOneWidget);
    expect(inside, Brightness.dark);

    await pump(tester, WinePanel.fans(hot: true, child: child));
    expect(find.byType(DecoPattern), findsOneWidget);

    await pump(tester, WinePanel.rings(lit: 0.5, child: child));
    expect(find.byType(HeatPattern), findsNothing);
    expect(find.byType(DecoPattern), findsNothing);
    expect(find.text('Inside'), findsOneWidget);
  });

  testWidgets('FireTile shows an icon or a number; FireFact reports taps', (
    tester,
  ) async {
    var taps = 0;
    await pump(
      tester,
      Column(
        children: [
          const FireTile(number: 3),
          const FireHeading(icon: Icons.home_rounded, title: 'Basics'),
          FireFact(
            icon: Icons.place_rounded,
            title: 'Address',
            subtitle: 'Arera Colony',
            onTap: () => taps++,
          ),
        ],
      ),
    );
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Basics'), findsOneWidget);
    await tester.tap(find.text('Address'));
    expect(taps, 1);
  });

  testWidgets('ChoiceGrid: two in a row, an odd last one is wide', (
    tester,
  ) async {
    String? picked;
    await pump(
      tester,
      ChoiceGrid(
        children: [
          for (final name in ['A', 'B', 'C'])
            ChoiceTile(
              key: Key(name),
              icon: Icons.circle,
              label: name,
              selected: name == 'A',
              onTap: () => picked = name,
            ),
        ],
      ),
    );
    expect(tester.getSize(find.byKey(const Key('A'))).width, 155);
    expect(tester.getSize(find.byKey(const Key('C'))).width, 320);
    await tester.tap(find.text('B'));
    expect(picked, 'B');
  });

  test('TicketHalfBorder bites the corners where the halves meet', () {
    const box = Rect.fromLTWH(0, 0, 200, 100);
    final upper = const TicketHalfBorder(upper: true).getOuterPath(box);
    final lower = const TicketHalfBorder(upper: false).getOuterPath(box);
    expect(upper.contains(const Offset(3, 97)), isFalse);
    expect(lower.contains(const Offset(3, 3)), isFalse);
    expect(upper.contains(const Offset(100, 99)), isTrue);
    expect(lower.contains(const Offset(100, 1)), isTrue);
  });
}
