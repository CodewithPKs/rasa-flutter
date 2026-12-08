import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_language.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/utils/string_constants.dart';
import 'package:rasa/features/language/data/datasources/language_local_data_source.dart';
import 'package:rasa/features/language/data/repositories/language_repository_impl.dart';
import 'package:rasa/features/language/domain/usecases/language_usecases.dart';
import 'package:rasa/features/language/presentation/bloc/language_bloc.dart';
import 'package:rasa/features/language/presentation/widgets/language_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../profile/look.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PrefUtils prefs;
  late LanguageLocalDataSourceImpl local;

  LanguageBloc newBloc() {
    final repository = LanguageRepositoryImpl(local: local);
    return LanguageBloc(
      getLanguage: GetAppLanguage(repository),
      setLanguage: SetAppLanguage(repository),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PrefUtils();
    await prefs.init();
    await prefs.clearAll();
    local = LanguageLocalDataSourceImpl(prefs: prefs);
  });

  group('AppLanguage', () {
    test('unknown or missing codes read as English', () {
      expect(AppLanguage.fromCode(null), AppLanguage.english);
      expect(AppLanguage.fromCode('fr'), AppLanguage.english);
      expect(AppLanguage.fromCode('hinglish'), AppLanguage.hinglish);
    });
  });

  group('LanguageLocalDataSource', () {
    test('is English until the user picks another', () {
      expect(local.read(), AppLanguage.english);
    });

    test('saves the choice under app.language', () async {
      expect(await local.save(AppLanguage.hinglish), isTrue);
      expect(prefs.getString(key: StringConstants.appLanguage), 'hinglish');
      expect(local.read(), AppLanguage.hinglish);
    });
  });

  group('LanguageBloc', () {
    test('starts in English and loads the saved language', () async {
      await local.save(AppLanguage.hinglish);
      final bloc = newBloc();
      expect(bloc.state.language, AppLanguage.english);

      bloc.add(const LanguageStarted());
      await expectLater(
        bloc.stream,
        emits(const LanguageState(language: AppLanguage.hinglish)),
      );
      await bloc.close();
    });

    test('a change applies at once and is saved', () async {
      final bloc = newBloc()..add(const LanguageChanged(AppLanguage.hinglish));
      await expectLater(
        bloc.stream,
        emits(const LanguageState(language: AppLanguage.hinglish)),
      );
      await bloc.close();
      expect(local.read(), AppLanguage.hinglish);
    });
  });

  group('AppStrings', () {
    test('each language picks its own words', () {
      expect(AppStrings.of(AppLanguage.english).common.retry, 'Retry');
      expect(
        AppStrings.of(AppLanguage.hinglish).common.retry,
        'Dobara try karo',
      );
      expect(AppStrings.english.language, AppLanguage.english);
    });

    testWidgets('a widget with no scope above it reads English', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(builder: (context) => Text(context.l10n.common.retry)),
        ),
      );
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  testWidgets('picking Hinglish in the sheet switches every screen', (
    tester,
  ) async {
    final bloc = newBloc();
    addTearDown(bloc.close);

    // The same wiring as `App`: the bloc above MaterialApp, the scope in its
    // builder, so sheets and routes follow the language too.
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: BlocBuilder<LanguageBloc, LanguageState>(
          builder: (context, state) => MaterialApp(
            theme: AppTheme.dark,
            builder: (context, child) => AppStringsScope(
              strings: AppStrings.of(state.language),
              child: child!,
            ),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => LanguageSheet.show(context),
                  child: Text(context.l10n.languagePicker.rowLabel),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Language'), findsOneWidget);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(find.text('App language'), findsOneWidget);
    expect(find.text("What's the plan today? 😎"), findsOneWidget);

    await tester.tap(find.byKey(LanguageSheet.optionKey(AppLanguage.hinglish)));
    await tester.pumpAndSettle();

    expect(find.text('Bhasha'), findsOneWidget);
    expect(find.text('App language'), findsNothing);
    expect(local.read(), AppLanguage.hinglish);
  });

  lookTest(
    'language_sheet',
    () => Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => LanguageSheet.show(context),
          child: const Text('open'),
        ),
      ),
    ),
    wrap: (app) => BlocProvider(create: (_) => newBloc(), child: app),
    act: (tester, _) async {
      await tester.tap(find.text('open'));
      await settle(tester);
    },
  );
}
