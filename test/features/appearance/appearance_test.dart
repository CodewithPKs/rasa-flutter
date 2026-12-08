import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/l10n/app_strings.dart';
import 'package:rasa/core/services/pref_utils.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/utils/string_constants.dart';
import 'package:rasa/features/appearance/data/datasources/appearance_local_data_source.dart';
import 'package:rasa/features/appearance/data/repositories/appearance_repository_impl.dart';
import 'package:rasa/features/appearance/domain/entities/app_appearance.dart';
import 'package:rasa/features/appearance/domain/usecases/appearance_usecases.dart';
import 'package:rasa/features/appearance/presentation/bloc/appearance_bloc.dart';
import 'package:rasa/features/appearance/presentation/widgets/appearance_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../profile/look.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PrefUtils prefs;
  late AppearanceLocalDataSourceImpl local;

  AppearanceBloc newBloc() {
    final repository = AppearanceRepositoryImpl(local: local);
    return AppearanceBloc(
      getAppearance: GetAppearance(repository),
      setAppearance: SetAppearance(repository),
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PrefUtils();
    await prefs.init();
    await prefs.clearAll();
    local = AppearanceLocalDataSourceImpl(prefs: prefs);
  });

  group('AppAppearance', () {
    test('unknown or missing codes follow the phone', () {
      expect(AppAppearance.fromCode(null), AppAppearance.dark);
      expect(AppAppearance.fromCode('sepia'), AppAppearance.dark);
      expect(AppAppearance.fromCode('dark'), AppAppearance.dark);
    });
  });

  group('AppearanceLocalDataSource', () {
    test('follows the phone until the user picks a look', () {
      expect(local.read(), AppAppearance.dark);
    });

    test('saves the choice under app.appearance', () async {
      expect(await local.save(AppAppearance.dark), isTrue);
      expect(prefs.getString(key: StringConstants.appAppearance), 'dark');
      expect(local.read(), AppAppearance.dark);
    });
  });

  group('AppearanceBloc', () {
    test('starts dark and loads the saved look', () async {
      await local.save(AppAppearance.light);
      final bloc = newBloc();
      expect(bloc.state.appearance, AppAppearance.dark);

      bloc.add(const AppearanceStarted());
      await expectLater(
        bloc.stream,
        emits(const AppearanceState(appearance: AppAppearance.light)),
      );
      await bloc.close();
    });

    test('a change applies at once and is saved', () async {
      final bloc = newBloc()..add(const AppearanceChanged(AppAppearance.light));
      await expectLater(
        bloc.stream,
        emits(const AppearanceState(appearance: AppAppearance.light)),
      );
      await bloc.close();
      expect(local.read(), AppAppearance.light);
    });
  });

  testWidgets('picking Light in the sheet applies at once and is saved', (
    tester,
  ) async {
    final bloc = newBloc();
    addTearDown(bloc.close);
    final words = AppStrings.english.appearance;

    // The same wiring as `App`: the bloc above MaterialApp picks the theme.
    await tester.pumpWidget(
      BlocProvider.value(
        value: bloc,
        child: BlocBuilder<AppearanceBloc, AppearanceState>(
          builder: (context, state) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: switch (state.appearance) {
              AppAppearance.system => ThemeMode.system,
              AppAppearance.light => ThemeMode.light,
              AppAppearance.dark => ThemeMode.dark,
            },
            home: const Scaffold(body: _Opener()),
          ),
        ),
      ),
    );
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(_Opener))).brightness;
    expect(brightness(), Brightness.dark);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(words.title), findsOneWidget);
    for (final a in AppAppearance.values) {
      expect(find.text(words.nameOf(a.code)), findsOneWidget);
    }

    await tester.tap(
      find.byKey(AppearanceSheet.optionKey(AppAppearance.light)),
    );
    await tester.pumpAndSettle();

    expect(find.text(words.title), findsNothing);
    expect(brightness(), Brightness.light);
    expect(local.read(), AppAppearance.light);
  });

  lookTest(
    'appearance_sheet',
    () => const Scaffold(body: _Opener()),
    wrap: (app) => BlocProvider(create: (_) => newBloc(), child: app),
    act: (tester, _) async {
      await tester.tap(find.text('open'));
      await settle(tester);
    },
  );
}

class _Opener extends StatelessWidget {
  const _Opener();

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => AppearanceSheet.show(context),
    child: const Text('open'),
  );
}
