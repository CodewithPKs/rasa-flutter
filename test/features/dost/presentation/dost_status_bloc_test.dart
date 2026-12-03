import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/dost/domain/entities/dost_entities.dart';
import 'package:rasa/features/dost/domain/usecases/dost_usecases.dart';
import 'package:rasa/features/dost/presentation/bloc/dost_status_bloc.dart';

import '../../../helpers/fake_dost.dart';

void main() {
  late FakeDostRepository repo;
  DostStatusBloc build() => DostStatusBloc(
    getStatus: GetDostStatus(repo),
    getConsent: GetDostConsent(repo),
    setConsent: SetDostConsent(repo),
  );

  setUp(() => repo = FakeDostRepository());

  test('on: the card shows, with the personas and the consent flag', () async {
    repo.consented = true;
    final bloc = build()..add(const DostStatusRequested());

    final s = await bloc.stream.firstWhere(
      (s) => s.phase == DostStatusPhase.ready,
    );

    expect(s.showCard, isTrue);
    expect(s.status.personas, kDostPersonas);
    expect(s.consented, isTrue);
    await bloc.close();
  });

  test('switched off: no card', () async {
    repo.statusAnswer = const DostStatus(
      enabled: false,
      personas: kDostPersonas,
    );
    final bloc = build()..add(const DostStatusRequested());

    final s = await bloc.stream.firstWhere(
      (s) => s.phase == DostStatusPhase.ready,
    );

    expect(s.showCard, isFalse);
    await bloc.close();
  });

  test('an error hides the card quietly, and can be asked again', () async {
    repo.statusFailure = NetworkFailure();
    final bloc = build()..add(const DostStatusRequested());

    var s = await bloc.stream.firstWhere(
      (s) => s.phase == DostStatusPhase.failure,
    );
    expect(s.showCard, isFalse);
    expect(s.failure, isA<NetworkFailure>());

    repo.statusFailure = null;
    bloc.add(const DostStatusRequested());
    s = await bloc.stream.firstWhere((s) => s.phase == DostStatusPhase.ready);
    expect(s.showCard, isTrue);
    expect(s.failure, isNull);
    await bloc.close();
  });

  test('accepting the consent remembers it', () async {
    final bloc = build()..add(const DostStatusRequested());
    await bloc.stream.firstWhere((s) => s.phase == DostStatusPhase.ready);
    expect(bloc.state.consented, isFalse);

    bloc.add(const DostConsentAccepted());
    await bloc.stream.firstWhere((s) => s.consented);
    await Future<void>.delayed(Duration.zero);

    expect(repo.consented, isTrue);
    await bloc.close();
  });
}
