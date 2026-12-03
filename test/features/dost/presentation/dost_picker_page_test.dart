import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:rasa/features/dost/domain/repositories/dost_repository.dart';
import 'package:rasa/features/dost/presentation/bloc/dost_status_bloc.dart';
import 'package:rasa/features/dost/presentation/chat/pages/dost_chat_page.dart';
import 'package:rasa/features/dost/presentation/picker/pages/dost_picker_page.dart';

import '../../../helpers/fake_dost.dart';
import '../../../helpers/fake_safety.dart';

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

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: BlocProvider(
          create: (_) => sl<DostStatusBloc>()..add(const DostStatusRequested()),
          child: const DostPickerPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('one card per persona, in the server’s order', (tester) async {
    await pump(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Kisse baat karni hai?'), findsOneWidget);
    final tops = [
      for (final p in kDostPersonas)
        tester.getTopLeft(find.byKey(Key('dost_persona_${p.id}'))).dy,
    ];
    expect(tops, [...tops]..sort(), reason: 'meera, kabir, maa, aanya, dost');
    expect(find.text('Meera · didi vibe'), findsOneWidget);
    expect(find.text('Aanya · girlfriend vibe'), findsOneWidget);
    expect(find.text(kMaa.greeting), findsOneWidget, reason: 'the preview');
  });

  testWidgets('a tap opens that persona’s chat', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(const Key('dost_persona_kabir')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(DostChatPage), findsOneWidget);
    expect(find.text('Kabir'), findsOneWidget);
    expect(find.text(kKabir.greeting), findsOneWidget);
  });

  testWidgets('no personas: a friendly note instead of an empty page', (
    tester,
  ) async {
    repo.statusAnswer = const DostStatus(enabled: true);
    await pump(tester);

    expect(find.byKey(const Key('dost_noPersonas')), findsOneWidget);
  });
}
