import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:rasa/core/app/failure.dart';
import 'package:rasa/features/payments/domain/repositories/payment_repository.dart';
import 'package:rasa/features/payments/domain/services/payment_flow.dart';
import 'package:rasa/features/spa/domain/entities/booking.dart';
import 'package:rasa/features/spa/domain/entities/spa.dart';
import 'package:rasa/features/spa/domain/entities/spa_detail.dart';
import 'package:rasa/features/spa/domain/repositories/spa_detail_repository.dart';
import 'package:rasa/features/spa/domain/usecases/spa_booking_usecases.dart';
import 'package:rasa/features/spa/presentation/bloc/spa_detail_bloc.dart';

import '../../../helpers/fake_payment_gateway.dart';

const _detail = SpaDetail(
  spa: Spa(
    id: 's1',
    name: 'Opal Spa',
    description: '',
    city: 'Bhopal',
    area: '',
    addressLine: '',
    photos: [],
    homeVisitAvailable: true,
    coupleFriendly: false,
    ratingAvg: 0,
    ratingCount: 0,
    licenceNo: 'L',
  ),
  services: [
    SpaService(
      id: 'svc1',
      name: 'Swedish Massage',
      category: 'massage',
      durationMin: 60,
      priceMinor: 100000,
      homeVisitAvailable: true,
    ),
  ],
  therapists: [],
);

BookingQuote _quote(int total) => BookingQuote(
  serviceName: 'Swedish Massage',
  durationMin: 60,
  price: PriceBreakdown(
    base: total,
    homeVisitFee: 0,
    plusDiscount: 0,
    coinsUsed: 0,
    taxable: total,
    gst: 0,
    total: total,
    gstPercent: 0,
  ),
);

/// Quotes and slots answer only when a test completes them.
class _SlowRepository implements SpaDetailRepository {
  final quotes = <(String, Completer<Either<Failure, BookingQuote>>)>[];
  final slots = <Completer<Either<Failure, List<SlotInfo>>>>[];

  @override
  Future<Either<Failure, SpaDetail>> getDetail(String spaId) async =>
      const Right(_detail);

  @override
  Future<Either<Failure, List<SlotInfo>>> availability({
    required String spaId,
    required String dateIso,
    required String serviceId,
  }) {
    slots.add(Completer());
    return slots.last.future;
  }

  @override
  Future<Either<Failure, BookingQuote>> quote({
    required String spaId,
    required String serviceId,
    required String mode,
  }) {
    quotes.add((mode, Completer()));
    return quotes.last.$2.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoPayments implements PaymentRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _SlowRepository repo;
  late SpaDetailBloc bloc;

  setUp(() async {
    repo = _SlowRepository();
    bloc = SpaDetailBloc(
      getDetail: GetSpaDetail(repo),
      getAvailability: GetAvailability(repo),
      quoteBooking: QuoteBooking(repo),
      createBooking: CreateBooking(repo),
      paymentFlow: PaymentFlow(
        repository: _NoPayments(),
        gateway: FakePaymentGateway(),
      ),
    )..add(const SpaDetailRequested('s1'));
    await pumpEventQueue();
  });
  tearDown(() => bloc.close());

  test(
    'a late price for the other place never replaces the right one',
    () async {
      repo.slots.single.complete(const Right([]));
      await pumpEventQueue();
      bloc.add(const SpaModeSelected('at_home'));
      await pumpEventQueue();
      expect([for (final q in repo.quotes) q.$1], ['at_spa', 'at_home']);

      repo.quotes[1].$2.complete(Right(_quote(150000)));
      await pumpEventQueue();
      repo.quotes[0].$2.complete(Right(_quote(100000)));
      await pumpEventQueue();
      expect(bloc.state.quote?.price.total, 150000);
      expect(bloc.state.quoteLoading, isFalse);
    },
  );

  test('late times of another day are ignored', () async {
    bloc.add(const SpaDaySelected(1));
    await pumpEventQueue();
    repo.slots[1].complete(
      const Right([SlotInfo(time: '11:00', available: true)]),
    );
    await pumpEventQueue();
    repo.slots[0].complete(
      const Right([SlotInfo(time: '10:00', available: true)]),
    );
    await pumpEventQueue();
    expect([for (final s in bloc.state.slots) s.time], ['11:00']);
  });

  test('a failed price clears the old one, so nothing can be paid', () async {
    repo.slots.single.complete(const Right([]));
    await pumpEventQueue();
    repo.quotes[0].$2.complete(Right(_quote(100000)));
    bloc.add(const SpaSlotSelected('10:00'));
    await pumpEventQueue();
    expect(bloc.state.canBook, isTrue);

    bloc.add(const SpaModeSelected('at_home'));
    await pumpEventQueue();
    repo.quotes[1].$2.complete(Left(NetworkFailure()));
    await pumpEventQueue();
    expect(bloc.state.quote, isNull);
    expect(bloc.state.canBook, isFalse);
  });
}
