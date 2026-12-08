import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../domain/entities/my_bookings.dart';
import '../bloc/my_bookings_bloc.dart';
import '../utils/bookings_failure_message.dart';
import '../widgets/bookings_list.dart';

/// Spa bookings and event tickets by date, and a door to stays: one place.
class MyBookingsPage extends StatelessWidget {
  const MyBookingsPage({super.key, this.showBack = true});

  /// False when it is a main tab: no back button, and room for the
  /// navigation bar under the list.
  final bool showBack;

  /// The snackbar line after a cancel.
  static String _noticeText(BuildContext context, MyBookingsState s) {
    final words = context.l10n.bookings;
    return switch (s.notice!) {
      MyBookingsNotice.cancelled =>
        s.refundMinor > 0
            ? words.cancelledWithRefund('₹${(s.refundMinor / 100).round()}')
            : words.cancelled,
      MyBookingsNotice.cancelFailed =>
        s.noticeFailure == null
            ? context.l10n.payments.somethingWentWrong
            : paymentFailureMessage(s.noticeFailure!, context.l10n),
    };
  }

  @override
  Widget build(BuildContext context) {
    final words = context.l10n.bookings;
    return BlocProvider(
      create: (_) => sl<MyBookingsBloc>()..add(const MyBookingsOpened()),
      child: BlocListener<MyBookingsBloc, MyBookingsState>(
        listenWhen: (a, b) => a.tick != b.tick && b.notice != null,
        listener: (context, s) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_noticeText(context, s)))),
        child: Scaffold(
          // As a tab it lies on the shell's aura.
          backgroundColor: showBack
              ? null
              : Theme.of(context).colorScheme.surface.withValues(alpha: 0),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showBack)
                PageHeader(
                  title: words.title,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              Expanded(
                child: SafeArea(
                  top: !showBack,
                  bottom: false,
                  child: BlocBuilder<MyBookingsBloc, MyBookingsState>(
                    builder: _body,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, MyBookingsState s) {
    final bloc = context.read<MyBookingsBloc>();
    final words = context.l10n.bookings;
    if (s.status == MyBookingsStatus.failure) {
      return ReloadWidget(
        errorMessage: s.failure == null
            ? words.loadFailed
            : bookingsFailureMessage(s.failure!, context.l10n),
        onReload: () => bloc.add(const MyBookingsOpened()),
      );
    }
    final loading = s.status != MyBookingsStatus.ready;
    final colors = Theme.of(context).colorScheme;
    return RefreshIndicator(
      onRefresh: () async => bloc.add(const MyBookingsOpened()),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.lg,
              AppSpace.page,
              showBack ? AppSpace.section : AppSpace.tabBottom,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                if (!showBack)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.lg),
                      child: Text(
                        words.title,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    ),
                  ),
                Skeletonizer.sliver(
                  enabled: loading,
                  effect: PulseEffect(
                    from: colors.surfaceContainerHigh,
                    to: colors.surfaceContainerHighest,
                  ),
                  child: BookingsList(
                    spa: loading ? _placeholders : s.spa,
                    tickets: loading ? const [] : s.tickets,
                    busyId: s.busyId,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static final List<SpaBookingItem> _placeholders = [
    for (final id in ['1', '2'])
      SpaBookingItem(
        id: id,
        code: 'CODE-123',
        status: 'confirmed',
        serviceName: 'Name of a service',
        spaName: 'Name of the spa',
        scheduledAt: DateTime(2100),
      ),
  ];
}
