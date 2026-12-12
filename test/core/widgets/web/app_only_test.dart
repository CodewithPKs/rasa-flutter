import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/core/widgets/web/app_only.dart';
import 'package:rasa/core/widgets/web/get_app_card.dart';
import 'package:rasa/core/widgets/web/web_gate_frame.dart';

import '../../../helpers/preview.dart';

const _link = 'https://jiifto.in/rasa/get';

/// Lets a page or sheet finish arriving.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

/// Remembers the links the app opened.
class _Links implements ExternalActions {
  final List<String> opened = [];

  @override
  Future<bool> openUrl(String url) async {
    opened.add(url);
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Links links;
  final web = AppStrings.english.web;

  setUp(() {
    links = _Links();
    sl.registerSingleton<ExternalActions>(links);
    dotenv.loadFromString(envString: 'APP_DOWNLOAD_URL=$_link');
  });
  tearDown(() async {
    dotenv.loadFromString(isOptional: true);
    await sl.reset();
  });

  /// [child] on the website ([inBrowser]) in a window [width] wide.
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    double width = 390,
    bool inBrowser = true,
    ThemeData? theme,
  }) async {
    usePhone(tester, width: width, height: 900, ratio: 1);
    await preparePreview(tester);
    await tester.pumpWidget(
      WebScope(
        inBrowser: inBrowser,
        child: MaterialApp(
          theme: theme ?? AppTheme.dark,
          debugShowCheckedModeBanner: false,
          home: child,
        ),
      ),
    );
    await settle(tester);
  }

  Widget panel(AppOnly feature) => Scaffold(
    body: SingleChildScrollView(child: AppOnlyPanel(feature: feature)),
  );

  testWidgets('each feature says what lives in the app, and why', (
    tester,
  ) async {
    for (final feature in AppOnly.values) {
      await pump(tester, panel(feature));
      final (title, body) = feature.words(web);
      expect(find.text(title), findsOneWidget, reason: feature.name);
      expect(find.text(body), findsOneWidget, reason: feature.name);
      expect(tester.takeException(), isNull, reason: feature.name);
    }
  });

  testWidgets('a phone browser gets a button to the app', (tester) async {
    await pump(tester, panel(AppOnly.spa));
    expect(find.byKey(const Key('getApp_qr')), findsNothing);
    await tester.tap(find.byKey(const Key('appOnly_getApp')));
    await tester.pump();
    expect(links.opened, [_link]);
    await shoot(tester, 'web_app_only_spa_phone');
  });

  testWidgets('a big screen gets the QR code to scan', (tester) async {
    for (final (name, theme) in [
      ('dark', AppTheme.dark),
      ('light', AppTheme.light),
    ]) {
      await pump(tester, panel(AppOnly.dating), width: 1200, theme: theme);
      expect(find.byKey(const Key('getApp_qr')), findsOneWidget);
      expect(find.text(web.scanHint), findsOneWidget);
      expect(find.byKey(const Key('appOnly_getApp')), findsNothing);
      await shoot(tester, 'web_app_only_dating_wide_$name');
    }
  });

  testWidgets('without a link it says to use the phone app', (tester) async {
    dotenv.loadFromString(isOptional: true);
    await pump(tester, panel(AppOnly.stays), width: 1200);
    expect(find.text(web.openOnPhone), findsOneWidget);
    expect(find.byKey(const Key('getApp_qr')), findsNothing);
    expect(find.byKey(const Key('appOnly_getApp')), findsNothing);
  });

  testWidgets('the page has a way back', (tester) async {
    await pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    const AppOnlyPage(feature: AppOnly.verification),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(find.byType(PageHeader), findsOneWidget);
    expect(find.text(web.verifyTitle), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.byType(AppOnlyPage), findsNothing);
  });

  Widget sheetButton(AppOnly feature) => Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => showAppOnlySheet(context, feature),
          child: const Text('pay'),
        ),
      ),
    ),
  );

  testWidgets('the sheet on a phone browser opens the app', (tester) async {
    await pump(tester, sheetButton(AppOnly.payment));
    await tester.tap(find.text('pay'));
    await settle(tester);
    expect(find.text(web.paymentTitle), findsOneWidget);
    expect(find.text(web.getTheApp), findsOneWidget);
    await shoot(tester, 'web_app_only_sheet_phone');

    await tester.tap(find.byKey(AppInfoSheet.actionKey));
    await settle(tester);
    expect(links.opened, [_link]);
  });

  testWidgets('the sheet on a big screen shows the QR code', (tester) async {
    await pump(tester, sheetButton(AppOnly.contacts), width: 1200);
    await tester.tap(find.text('pay'));
    await settle(tester);
    expect(find.text(web.contactsTitle), findsOneWidget);
    expect(find.byKey(const Key('getApp_qr')), findsOneWidget);
    await tester.tap(find.byKey(AppInfoSheet.actionKey));
    await settle(tester);
    expect(links.opened, isEmpty);
  });

  testWidgets('the card about the app', (tester) async {
    await pump(
      tester,
      const Scaffold(
        body: Center(child: SizedBox(width: 300, child: GetAppCard())),
      ),
      width: 1200,
    );
    expect(find.text(web.cardTitle), findsOneWidget);
    expect(find.byKey(const Key('getApp_qr')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('welcome frame', () {
    const page = Scaffold(body: Center(child: Text('sign in')));

    testWidgets('a big screen puts the welcome beside the page', (
      tester,
    ) async {
      for (final width in [800.0, 1440.0]) {
        await pump(tester, const WebGateFrame(child: page), width: width);
        expect(find.byKey(const Key('webGate_welcome')), findsOneWidget);
        expect(find.text(web.welcomeTitle), findsOneWidget);
        expect(tester.getSize(find.byType(Scaffold)).width, 480);
        expect(tester.takeException(), isNull, reason: '$width');
        await shoot(tester, 'web_welcome_${width.toInt()}');
      }
    });

    testWidgets('a phone, and the phone app, get the page alone', (
      tester,
    ) async {
      await pump(tester, const WebGateFrame(child: page));
      expect(find.byKey(const Key('webGate_welcome')), findsNothing);
      await pump(
        tester,
        const WebGateFrame(child: page),
        width: 1440,
        inBrowser: false,
      );
      expect(find.byKey(const Key('webGate_welcome')), findsNothing);
      expect(tester.getSize(find.byType(Scaffold)).width, 1440);
    });
  });
}
