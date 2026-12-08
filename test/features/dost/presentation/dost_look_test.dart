import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:rasa/features/dost/domain/failures/dost_failures.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';
import 'package:rasa/features/dost/presentation/bloc/dost_status_bloc.dart';
import 'package:rasa/features/dost/presentation/chat/pages/dost_chat_page.dart';
import 'package:rasa/features/dost/presentation/chat/widgets/dost_report_sheet.dart';
import 'package:rasa/features/dost/presentation/consent/widgets/dost_consent_sheet.dart';
import 'package:rasa/features/dost/presentation/picker/pages/dost_picker_page.dart';

import '../../../helpers/fake_dost.dart';
import '../../../helpers/fake_safety.dart';
import '../../../helpers/preview.dart';

void main() {
  late FakeDostRepository repo;

  setUp(() {
    repo = FakeDostRepository();
    sl
      ..registerSingleton<DostRepository>(repo)
      ..registerSingleton<ExternalActions>(FakeExternalActions());
    registerDostFeature();
  });
  tearDown(sl.reset);

  for (final (mode, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    for (final (size, width, scale, strings) in [
      ('', 390.0, 1.0, AppStrings.english),
      ('_small', 360.0, 1.3, AppStrings.hinglish),
    ]) {
      Future<void> pump(WidgetTester tester, Widget home) async {
        usePhone(tester, width: width);
        await preparePreview(tester);
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: theme,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: AppStringsScope(strings: strings, child: child!),
            ),
            home: home,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }

      Future<void> shot(WidgetTester tester, String name) async {
        expect(tester.takeException(), isNull);
        await shoot(tester, 'dost_$name${size}_$mode');
      }

      Widget opener(Future<bool> Function(BuildContext) open) => Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => open(context),
              child: const Text('open'),
            ),
          ),
        ),
      );

      Future<void> openSheet(WidgetTester tester) async {
        await tester.tap(find.text('open'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      }

      group('$mode$size', () {
        testWidgets('picker', (tester) async {
          await pump(
            tester,
            BlocProvider(
              create: (_) =>
                  sl<DostStatusBloc>()..add(const DostStatusRequested()),
              child: const DostPickerPage(),
            ),
          );
          await shot(tester, 'picker');
        });

        testWidgets('consent sheet', (tester) async {
          await pump(tester, opener(DostConsentSheet.show));
          await openSheet(tester);
          await shot(tester, 'consent');
        });

        testWidgets('report sheet', (tester) async {
          await pump(tester, opener(DostReportSheet.show));
          await openSheet(tester);
          await shot(tester, 'report');
        });

        testWidgets('chat', (tester) async {
          repo.chats['meera'] = [
            dostTurn(DostRole.user, 'aaj mood off hai'),
            dostTurn(
              DostRole.assistant,
              'Aww, sun ke bura laga 🫶\n\nBatao, kya hua aaj?',
            ),
            dostTurn(DostRole.user, 'kaam pe bahut pressure hai yaar'),
          ];
          await pump(tester, const DostChatPage(persona: kMeera));
          await shot(tester, 'chat');
        });

        testWidgets('chat at the daily limit', (tester) async {
          repo.sendFailure = DostLimitFailure();
          await pump(tester, const DostChatPage(persona: kMeera));
          await tester.enterText(find.byType(TextField), 'ek aur baat');
          await tester.tap(find.byKey(const Key('dost_send')));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(find.byKey(const Key('dost_limit')), findsOneWidget);
          await shot(tester, 'limit');
        });

        testWidgets('crisis card: the numbers are never cut short', (
          tester,
        ) async {
          repo.chats['meera'] = [
            dostTurn(DostRole.user, 'bahut bura lag raha hai'),
            dostTurn(
              DostRole.assistant,
              'Main yahin hoon.\nKya tum abhi safe ho?',
              crisis: true,
            ),
          ];
          await pump(tester, const DostChatPage(persona: kMeera));
          for (final label in [
            strings.dost.callTeleManas,
            strings.dost.call112,
          ]) {
            final text = tester.widget<Text>(find.text(label));
            expect(text.maxLines, isNull);
            expect(text.overflow, isNull);
            expect(find.text(label).hitTestable(), findsOneWidget);
          }
          expect(
            find.text(strings.dost.aiLabel),
            findsOneWidget,
            reason: 'the AI label stays on screen',
          );
          await shot(tester, 'crisis');
        });
      });
    }
  }
}
