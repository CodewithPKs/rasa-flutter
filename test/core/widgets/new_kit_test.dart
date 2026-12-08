import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/app_avatar.dart';
import 'package:rasa/core/widgets/app_card.dart';
import 'package:rasa/core/widgets/app_network_image.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/buttons/secondary_button.dart';
import 'package:rasa/core/widgets/chips/filter_chip_button.dart';
import 'package:rasa/core/widgets/chips/info_chip.dart';
import 'package:rasa/core/widgets/empty_state.dart';
import 'package:rasa/core/widgets/photo_gallery.dart';
import 'package:rasa/core/widgets/section_header.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/core/widgets/value_row.dart';

import '../../helpers/preview.dart';

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('the kit fits a small phone with large text: $name', (
      tester,
    ) async {
      usePhone(tester, width: 360, height: 1500);
      await preparePreview(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: Scaffold(
            bottomNavigationBar: StickyActionBar(
              title: '₹2,499',
              caption: '60 min · GST included',
              action: PrimaryButton(label: 'Book now', onPressed: () {}),
            ),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'After hours,\nin good taste',
                    style: theme.textTheme.displaySmall,
                  ),
                  SectionHeader(
                    title: 'Spas near you',
                    actionLabel: 'See all',
                    onAction: () {},
                  ),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      InfoChip(label: 'Wi-Fi', tone: InfoChipTone.neutral),
                      InfoChip(label: 'Checked', tone: InfoChipTone.success),
                      InfoChip(label: 'Waiting', tone: InfoChipTone.warning),
                      InfoChip(label: 'Cancelled', tone: InfoChipTone.danger),
                      InfoChip(label: 'On photo', tone: InfoChipTone.dark),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilterChipButton(
                    label: 'A very long filter name that will not fit on it',
                    selected: true,
                    fillWhenSelected: true,
                    onPressed: () {},
                  ),
                  const SizedBox(height: 16),
                  const AppCard(
                    child: Column(
                      children: [
                        ValueRow(label: 'Swedish massage', value: '₹2,118'),
                        ValueRow(label: 'GST (18%)', value: '₹381'),
                        ValueRow(label: 'Total', value: '₹2,499', strong: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: [
                      AppAvatar(name: 'asha', size: 64),
                      SizedBox(width: 12),
                      AppAvatar(name: '', size: 64, ring: true),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SecondaryButton(label: 'Maybe later', onPressed: () {}),
                  EmptyState(
                    title: 'Quiet here, for now',
                    message: 'New places open in your city soon.',
                    photoAsset: AppAssets.spaPhoto,
                    actionLabel: 'Change city',
                    onAction: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await shoot(tester, 'kit_$name');
      expect(tester.takeException(), isNull);
      expect(find.text('A'), findsOneWidget, reason: 'the initial');
      expect(find.text('₹2,499'), findsNWidgets(2));
    });
  }

  testWidgets('EmptyState runs its action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: EmptyState(
            title: 'Nothing',
            icon: Icons.spa_outlined,
            actionLabel: 'Go',
            onAction: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    expect(taps, 1);
  });

  testWidgets('PhotoGallery counts photos and opens them full screen', (
    tester,
  ) async {
    AppNetworkImage.debugProvider = (_) => const AssetImage(AppAssets.spaPhoto);
    addTearDown(() => AppNetworkImage.debugProvider = null);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: PhotoGallery(photos: ['a', 'b'])),
      ),
    );
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-700, 0));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    await tester.tap(find.byType(PhotoGallery));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewerPage), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('photoViewer_close')));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewerPage), findsNothing);
  });
}
