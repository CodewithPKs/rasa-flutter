import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/spa_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';

import '../../domain/utils/spa_info.dart';
import '../bloc/spa_detail_bloc.dart';
import '../utils/spa_format.dart';
import '../widgets/booking/place_step.dart';
import '../widgets/booking/review_step.dart';
import '../widgets/booking/service_step.dart';
import '../widgets/booking/step_rail.dart';
import '../widgets/booking/time_step.dart';
import 'spa_booking_confirmed_page.dart';

/// The steps of a booking, in order.
enum SpaBookingStep { service, place, time, review }

/// Books a visit one question at a time: the service, where and with whom,
/// the day and time, then the full price and the payment. Needs the spa
/// page's [SpaDetailBloc] above it, with the spa already loaded.
class SpaBookingPage extends StatefulWidget {
  const SpaBookingPage({super.key, this.firstStep = SpaBookingStep.service});

  final SpaBookingStep firstStep;

  @override
  State<SpaBookingPage> createState() => _SpaBookingPageState();
}

class _SpaBookingPageState extends State<SpaBookingPage> {
  late SpaBookingStep _step = widget.firstStep;

  /// Where the therapist comes, for a visit at home.
  String _address = '';

  bool _needsAddress(SpaDetailState state) =>
      state.mode == 'at_home' && _address.trim().length < kMinHomeAddress;

  /// Whether the last move went to a later step.
  bool _forward = true;

  void _goTo(int step) => setState(() {
    _forward = step > _step.index;
    _step = SpaBookingStep.values[step];
  });

  /// The next step comes in from the side it lies on, the old one leaves on
  /// the other.
  Widget _slide(Widget step, Animation<double> animation) {
    final incoming = step.key == ValueKey(_step);
    final side = incoming == _forward ? 0.25 : -0.25;
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(
          begin: Offset(side, 0),
          end: Offset.zero,
        ).animate(animation),
        child: step,
      ),
    );
  }

  void _back() {
    if (_step == SpaBookingStep.service) {
      Navigator.of(context).pop();
    } else {
      _goTo(_step.index - 1);
    }
  }

  void _next() => _goTo(_step.index + 1);

  void _pay() {
    final phone = context.read<AuthBloc>().state.user?.phone;
    context.read<SpaDetailBloc>().add(
      SpaBookPressed(
        contact: phone == null ? null : '+$phone',
        addressLine: _address.trim(),
        describePayment: context.l10n.spa.paymentDescription,
      ),
    );
  }

  void _onOutcome(BuildContext context, SpaDetailState state) {
    if (state.booking == BookingStage.confirmed && state.confirmed != null) {
      HapticFeedback.mediumImpact();
      final service = state.service!;
      final spa = state.detail!.spa;
      final navigator = Navigator.of(context);
      final route = ModalRoute.of(context);
      // Back from the confirmation leads to the list, not to the spa again.
      if (route != null && !route.isFirst) navigator.removeRouteBelow(route);
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => SpaBookingConfirmedPage(
            booking: state.confirmed!,
            spaName: spa.name,
            serviceName: service.name,
            durationMin: service.durationMin,
            whenLabel:
                '${dayLabel(state.days[state.dayIndex])}, '
                '${formatClock(state.slot!)}',
            whereLabel: state.mode == 'at_home'
                ? context.l10n.spa.yourHome
                : spa.area,
          ),
        ),
      );
    } else if (state.failure != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(paymentFailureMessage(state.failure!, context.l10n)),
          ),
        );
    }
  }

  static String _question(SpaStrings words, SpaBookingStep step) =>
      switch (step) {
        SpaBookingStep.service => words.askService,
        SpaBookingStep.place => words.askPlace,
        SpaBookingStep.time => words.askTime,
        SpaBookingStep.review => words.askReview,
      };

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.spa;
    return BlocConsumer<SpaDetailBloc, SpaDetailState>(
      listenWhen: (a, b) =>
          a.notificationId != b.notificationId ||
          (a.booking != b.booking && b.booking == BookingStage.confirmed),
      listener: _onOutcome,
      builder: (context, state) {
        final paying = state.booking == BookingStage.processing;
        final count = SpaBookingStep.values.length;
        return PopScope(
          canPop: _step == SpaBookingStep.service && !paying,
          onPopInvokedWithResult: (popped, _) {
            if (!popped && !paying) _back();
          },
          child: Scaffold(
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PageHeader(
                  title: state.detail!.spa.name,
                  subtitle: words.step(_step.index + 1, count),
                  backKey: const Key('spaBooking_back'),
                  onBack: paying ? null : _back,
                  bottom: StepRail(
                    step: _step.index,
                    icons: const [
                      Icons.spa_rounded,
                      Icons.place_rounded,
                      Icons.schedule_rounded,
                      Icons.receipt_long_rounded,
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.change),
                    switchInCurve: AppMotion.curve,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: _slide,
                    child: ListView(
                      key: ValueKey(_step),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.page,
                        AppSpace.lg,
                        AppSpace.page,
                        AppSpace.xxl,
                      ),
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            _question(words, _step),
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                        ),
                        const SizedBox(height: AppSpace.lg),
                        switch (_step) {
                          SpaBookingStep.service => ServiceStep(state: state),
                          SpaBookingStep.place => PlaceStep(
                            state: state,
                            address: _address,
                            onAddress: (v) => setState(() => _address = v),
                          ),
                          SpaBookingStep.time => TimeStep(state: state),
                          SpaBookingStep.review => ReviewStep(
                            state: state,
                            address: _address.trim(),
                          ),
                        },
                      ],
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: _bar(context, state),
          ),
        );
      },
    );
  }

  Widget _bar(BuildContext context, SpaDetailState state) {
    final words = context.l10n.spa;
    final service = state.service!;
    final quote = state.quoteLoading ? null : state.quote;
    final slot = state.slot;
    final last = _step == SpaBookingStep.review;
    return StickyActionBar(
      title: inr(quote?.price.total ?? service.priceMinor),
      caption: _step.index < SpaBookingStep.time.index || quote == null
          ? (quote == null
                ? words.beforeGst(service.name)
                : words.withGst(service.name))
          : slot == null
          ? context.l10n.common.selectTime
          : '${shortDay(state.days[state.dayIndex])}, ${formatClock(slot)}',
      action: last
          ? PrimaryButton(
              key: const Key('spaBooking_pay'),
              label: words.bookAndPay,
              isLoading: state.booking == BookingStage.processing,
              onPressed: state.canBook && !_needsAddress(state) ? _pay : null,
            )
          : PrimaryButton(
              key: const Key('spaBooking_next'),
              label: words.next,
              onPressed:
                  (_step == SpaBookingStep.time && slot == null) ||
                      (_step == SpaBookingStep.place && _needsAddress(state))
                  ? null
                  : _next,
            ),
    );
  }
}
