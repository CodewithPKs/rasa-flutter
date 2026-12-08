import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/buttons/circle_icon_button.dart';
import 'package:rasa/core/widgets/secure_screen.dart';
import 'package:rasa/core/widgets/sheets/app_info_sheet.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:rasa/features/dost/domain/failures/dost_failures.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';
import 'package:rasa/features/dost/domain/utils/dost_chat_rules.dart';
import 'package:rasa/features/dost/presentation/chat/pages/dost_chat_page.dart';

import '../../../helpers/fake_dost.dart';
import '../../../helpers/fake_safety.dart';

void main() {
  late FakeDostRepository repo;
  late FakeExternalActions actions;
  final words = AppStrings.english.dost;

  setUp(() {
    repo = FakeDostRepository();
    actions = FakeExternalActions();
    sl
      ..registerSingleton<DostRepository>(repo)
      ..registerSingleton<ExternalActions>(actions);
    registerDostFeature();
  });
  tearDown(sl.reset);

  void phoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  /// English unless [strings] is given.
  Future<void> openChat(
    WidgetTester tester, {
    DostPersona persona = kMeera,
    bool plus = false,
    AppStrings? strings,
  }) async {
    phoneSize(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        builder: strings == null
            ? null
            : (context, child) =>
                  AppStringsScope(strings: strings, child: child!),
        home: DostChatPage(persona: persona, plus: plus),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  final input = find.descendant(
    of: find.byKey(const Key('dost_input')),
    matching: find.byType(TextField),
  );

  Future<void> typeAndSend(WidgetTester tester, String text) async {
    await tester.enterText(input, text);
    await tester.tap(find.byKey(const Key('dost_send')));
    await tester.pump();
  }

  /// Lets Dost "type" every bubble of the reply.
  Future<void> revealAll(WidgetTester tester) async {
    for (var i = 0; i < kDostMaxBubbles; i++) {
      await tester.pump(const Duration(milliseconds: 1600));
    }
  }

  testWidgets('opens with the greeting, an AI tag, screenshots blocked', (
    tester,
  ) async {
    await openChat(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(SecureScreen), findsOneWidget);
    expect(find.text('Meera'), findsOneWidget);
    expect(find.byKey(const Key('dost_aiTag')), findsOneWidget);
    expect(find.byKey(const Key('dost_privacyNote')), findsOneWidget);
    expect(find.text(words.privacyNote), findsOneWidget);
    expect(find.byKey(const Key('dost_greeting')), findsOneWidget);
    expect(find.text(kMeera.greeting), findsOneWidget);
    expect(
      tester.widget<TextField>(input).decoration?.hintText,
      words.inputHint,
    );
    expect(repo.sent, isEmpty, reason: 'the greeting is local only');
  });

  testWidgets('the saved chat shows, a reply split into its bubbles', (
    tester,
  ) async {
    repo.chats['meera'] = [
      dostTurn(DostRole.user, 'kal exam hai'),
      dostTurn(DostRole.assistant, 'Arre wah!\n\nKiska exam hai?'),
    ];
    await openChat(tester);

    expect(find.text('kal exam hai'), findsOneWidget);
    expect(find.text('Arre wah!'), findsOneWidget);
    expect(find.text('Kiska exam hai?'), findsOneWidget);
  });

  testWidgets('send: Meera types, then her bubbles arrive one by one', (
    tester,
  ) async {
    await openChat(tester);

    await typeAndSend(tester, 'aaj mood off hai');

    expect(find.text('aaj mood off hai'), findsOneWidget);
    expect(tester.widget<TextField>(input).controller!.text, isEmpty);
    expect(find.text(words.typing('Meera')), findsOneWidget);
    expect(find.text('Aww, sun ke bura laga 🫶'), findsNothing);

    await tester.pump(dostTypingPause('Aww, sun ke bura laga 🫶'));
    expect(find.text('Aww, sun ke bura laga 🫶'), findsOneWidget);
    expect(find.text('Batao, kya hua aaj?'), findsNothing);
    expect(find.text(words.typing('Meera')), findsOneWidget);

    await tester.pump(dostTypingPause('Batao, kya hua aaj?'));
    expect(find.text('Batao, kya hua aaj?'), findsOneWidget);
    expect(find.text(words.typing('Meera')), findsNothing);

    expect(tester.takeException(), isNull);
    expect(repo.sent.single.text, 'aaj mood off hai');
    expect(repo.chats['meera']!.map((m) => m.text), [
      'aaj mood off hai',
      kDostReply.reply,
    ]);
  });

  testWidgets('a crisis reply brings the helplines card, with call buttons', (
    tester,
  ) async {
    repo.reply = kDostCrisisReply;
    await openChat(tester);

    await typeAndSend(tester, 'sab khatam karna hai');
    expect(find.byKey(const Key('dost_crisis')), findsNothing);
    await revealAll(tester);

    expect(find.byKey(const Key('dost_crisis')), findsOneWidget);
    expect(find.text(words.crisisTitle), findsOneWidget);
    expect(find.text(words.crisisBody), findsOneWidget);
    expect(find.text(words.callTeleManas), findsOneWidget);
    expect(find.text(words.call112), findsOneWidget);

    await tester.tap(find.byKey(const Key('dost_call_14416')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('dost_call_112')));
    await tester.pump();

    expect(actions.calls, ['14416', '112']);
    expect(repo.chats['meera']!.last.crisis, isTrue);
  });

  testWidgets('the crisis card is still there when the chat is reopened', (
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
    await openChat(tester);

    expect(find.byKey(const Key('dost_crisis')), findsOneWidget);
  });

  testWidgets('in Hinglish: the crisis card in plain words, same helplines', (
    tester,
  ) async {
    final hi = AppStrings.hinglish.dost;
    repo.chats['meera'] = [
      dostTurn(DostRole.user, 'bahut bura lag raha hai'),
      dostTurn(
        DostRole.assistant,
        'Main yahin hoon.\nKya tum abhi safe ho?',
        crisis: true,
      ),
    ];
    await openChat(tester, strings: AppStrings.hinglish);

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('dost_crisis')), findsOneWidget);
    expect(find.text(hi.crisisTitle), findsOneWidget);
    expect(
      find.text(
        'Abhi kisi se baat karo. Tele-MANAS free hai, 24×7. Khatre mein ho to '
        '112 pe call karo.',
      ),
      findsOneWidget,
    );
    expect(find.text(hi.callTeleManas), findsOneWidget);
    expect(find.text(hi.call112), findsOneWidget);
    expect(find.text(hi.aiLabel), findsOneWidget);
    expect(find.text(words.crisisBody), findsNothing);

    await tester.tap(find.byKey(const Key('dost_call_14416')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('dost_call_112')));
    await tester.pump();
    expect(actions.calls, ['14416', '112']);

    // The privacy line opens the chat, above the card.
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(find.text(hi.privacyNote), findsOneWidget);
  });

  testWidgets('the daily limit: banner, Plus line, input off, text kept', (
    tester,
  ) async {
    repo.sendFailure = DostLimitFailure(
      message: 'That’s all 20 messages for today. They reset at midnight 🌙',
    );
    await openChat(tester);

    await typeAndSend(tester, 'ek aur baat');
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('dost_limit')), findsOneWidget);
    expect(
      find.text('That’s all 20 messages for today. They reset at midnight 🌙'),
      findsOneWidget,
      reason: 'the server’s words, as they are',
    );
    expect(find.text(words.plusMoreMessages), findsOneWidget);
    expect(find.text(words.limitHelpline), findsOneWidget);
    expect(find.byKey(const Key('dost_msg_0')), findsNothing);
    final field = tester.widget<TextField>(input);
    expect(field.enabled, isFalse);
    expect(field.decoration?.hintText, words.inputHintLocked);
    expect(field.controller!.text, 'ek aur baat');
    final send = tester.widget<CircleIconButton>(
      find.byKey(const Key('dost_send')),
    );
    expect(send.onPressed, isNull);

    // Help is never limited.
    await tester.tap(find.byKey(const Key('dost_limit_call')));
    await tester.pump();
    expect(actions.calls, ['14416']);
  });

  testWidgets('in Hinglish: the limit with no server words, the app’s own', (
    tester,
  ) async {
    final hi = AppStrings.hinglish.dost;
    repo.sendFailure = DostLimitFailure();
    await openChat(tester, strings: AppStrings.hinglish);

    await typeAndSend(tester, 'ek aur baat');
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('dost_limit')), findsOneWidget);
    expect(
      find.text('Aaj ke messages ho gaye — raat 12 baje reset honge 🌙'),
      findsOneWidget,
    );
    expect(find.text(hi.plusMoreMessages), findsOneWidget);
    expect(find.text(hi.limitHelpline), findsOneWidget);
    expect(
      tester.widget<TextField>(input).decoration?.hintText,
      hi.inputHintLocked,
    );

    await tester.tap(find.byKey(const Key('dost_limit_call')));
    await tester.pump();
    expect(actions.calls, ['14416']);
  });

  testWidgets('switched off with no server words: the app’s own, in English', (
    tester,
  ) async {
    repo.sendFailure = DostOffFailure();
    await openChat(tester);

    await typeAndSend(tester, 'hello?');
    await tester.pump();

    expect(find.byKey(const Key('dost_limit')), findsOneWidget);
    expect(find.text(words.switchedOff), findsOneWidget);
    expect(find.byKey(const Key('dost_limit_plus')), findsNothing);
  });

  testWidgets('a Plus member at the limit isn’t offered Plus', (tester) async {
    repo.sendFailure = DostLimitFailure(
      message: 'That’s all 100 messages for today. They reset at midnight 🌙',
    );
    await openChat(tester, plus: true);

    await typeAndSend(tester, 'hi');
    await tester.pump();

    expect(find.byKey(const Key('dost_limit')), findsOneWidget);
    expect(find.byKey(const Key('dost_limit_plus')), findsNothing);
  });

  testWidgets('resting: the server’s words, and the text back to retry', (
    tester,
  ) async {
    repo.sendFailure = DostBusyFailure(
      message: 'Dost abhi thoda aaram kar raha hai — thodi der baad try karo',
    );
    await openChat(tester);

    await typeAndSend(tester, 'suno na');
    await tester.pump();

    expect(
      find.text('Dost abhi thoda aaram kar raha hai — thodi der baad try karo'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('dost_msg_0')), findsNothing);
    expect(find.byKey(const Key('dost_limit')), findsNothing);
    final field = tester.widget<TextField>(input);
    expect(field.controller!.text, 'suno na');
    expect(field.enabled, isTrue);
    expect(repo.chats['meera'], isNull);
  });

  testWidgets('offline: the app’s own words, and the text back', (
    tester,
  ) async {
    repo.sendFailure = NetworkFailure();
    await openChat(tester);

    await typeAndSend(tester, 'suno na');
    await tester.pump();

    expect(find.text(words.offline), findsOneWidget);
    expect(tester.widget<TextField>(input).controller!.text, 'suno na');
  });

  testWidgets('long-press a reply → report → thanks', (tester) async {
    repo.chats['meera'] = [
      dostTurn(DostRole.user, 'hi'),
      dostTurn(DostRole.assistant, 'Hello ji'),
    ];
    await openChat(tester);

    // The greeting and the person's own messages can't be reported.
    await tester.longPress(find.byKey(const Key('dost_greeting')));
    await tester.pumpAndSettle();
    expect(find.text(words.reportThisReply), findsNothing);

    await tester.longPress(find.text('Hello ji'));
    await tester.pumpAndSettle();
    expect(find.text(words.reportTitle), findsOneWidget);
    expect(find.text(words.reportThisReply), findsOneWidget);
    expect(find.text(words.reportNote(kDostReportContext)), findsOneWidget);
    await tester.tap(find.byKey(const Key('dost_report')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(words.reported), findsOneWidget);
    final report = repo.reports.single;
    expect(report.personaId, 'meera');
    expect(report.turns.map((m) => m.text), ['hi', 'Hello ji']);
  });

  testWidgets('"Clear chat" asks first, then leaves only the greeting', (
    tester,
  ) async {
    repo.chats['meera'] = [
      dostTurn(DostRole.user, 'purani baat'),
      dostTurn(DostRole.assistant, 'Haan yaad hai'),
    ];
    await openChat(tester);
    expect(find.text('purani baat'), findsOneWidget);

    await tester.tap(find.byKey(const Key('dost_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(words.clearChat));
    await tester.pumpAndSettle();
    expect(find.text(words.clearChatQuestion), findsOneWidget);
    expect(find.text(words.clearChatWarning('Meera')), findsOneWidget);
    await tester.tap(find.byKey(AppInfoSheet.actionKey));
    await tester.pumpAndSettle();

    expect(find.text('purani baat'), findsNothing);
    expect(find.text('Haan yaad hai'), findsNothing);
    expect(find.byKey(const Key('dost_greeting')), findsOneWidget);
    expect(repo.cleared, ['meera']);
  });

  testWidgets('"Switch Dost" goes back to the picker', (tester) async {
    phoneSize(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DostChatPage(persona: kAanya),
                  ),
                ),
                child: const Text('picker'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('picker'));
    await tester.pumpAndSettle();
    expect(find.byType(DostChatPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('dost_menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(words.switchDost));
    await tester.pumpAndSettle();

    expect(find.byType(DostChatPage), findsNothing);
    expect(find.text('picker'), findsOneWidget);
  });
}
