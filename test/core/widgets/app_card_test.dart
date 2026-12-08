import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/app_card.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, Widget card) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(body: Center(child: card)),
      ),
    );
  }

  Material surfaceOf(WidgetTester tester) => tester.widget<Material>(
    find
        .descendant(of: find.byType(AppCard), matching: find.byType(Material))
        .first,
  );

  Color outlineOf(WidgetTester tester) =>
      (surfaceOf(tester).shape! as RoundedRectangleBorder).side.color;

  EdgeInsetsGeometry paddingOf(WidgetTester tester) => tester
      .widget<Padding>(
        find
            .descendant(
              of: find.byType(AppCard),
              matching: find.byType(Padding),
            )
            .first,
      )
      .padding;

  testWidgets('shows its child on the theme surface with the default '
      'padding', (tester) async {
    await pumpCard(tester, const AppCard(child: Text('Joined')));

    expect(find.text('Joined'), findsOneWidget);
    expect(
      surfaceOf(tester).color,
      AppTheme.dark.colorScheme.surfaceContainerLow,
    );
    expect(paddingOf(tester), const EdgeInsets.all(20));
  });

  testWidgets('padding: zero lets rows reach the edges', (tester) async {
    await pumpCard(
      tester,
      Builder(
        builder: (context) => AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('One'),
              AppCard.divider(context),
              const Text('Two'),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(Divider), findsOneWidget);
    expect(paddingOf(tester), EdgeInsets.zero);
  });

  testWidgets('a title opens the card with a tappable header row', (
    tester,
  ) async {
    var taps = 0;
    await pumpCard(
      tester,
      AppCard(
        title: 'Items (1)',
        icon: Icons.shopping_bag_outlined,
        trailing: const Text('Hide'),
        headerKey: const Key('header'),
        onHeaderTap: () => taps++,
        child: const Text('Seaweed'),
      ),
    );

    expect(find.text('Items (1)'), findsOneWidget);
    expect(find.text('Hide'), findsOneWidget);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Seaweed')).dy,
      greaterThan(tester.getBottomLeft(find.text('Items (1)')).dy),
    );

    await tester.tap(find.byKey(const Key('header')));
    expect(taps, 1);
  });

  testWidgets('an accent colours the outline and a strip on the left', (
    tester,
  ) async {
    const accent = Color(0xFFE57373);
    await pumpCard(
      tester,
      const AppCard(accent: accent, child: Text('Cancelled')),
    );

    expect(outlineOf(tester), accent.withValues(alpha: 0.4));
    expect(
      find.byWidgetPredicate((w) => w is ColoredBox && w.color == accent),
      findsOneWidget,
    );
  });

  testWidgets('onTap makes the whole card tappable', (tester) async {
    var taps = 0;
    await pumpCard(
      tester,
      AppCard(onTap: () => taps++, child: const Text('Open')),
    );
    await tester.tap(find.byType(AppCard));
    expect(taps, 1);
  });
}
