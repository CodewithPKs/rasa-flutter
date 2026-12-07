import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/spa_strings.dart';
import 'package:rasa/core/theme/app_colors.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/widgets/mela/mela_button.dart';
import 'package:rasa/core/widgets/mela/mela_surfaces.dart';
import 'package:rasa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rasa/features/payments/presentation/utils/payment_failure_message.dart';
import 'package:rasa/features/reviews/domain/entities/review_entities.dart';
import 'package:rasa/features/reviews/presentation/reviews_list/widgets/reviews_section.dart';

import '../../domain/utils/spa_info.dart';
import '../bloc/spa_detail_bloc.dart';
import '../widgets/spa_info_card.dart';
import '../widgets/spa_photo_gallery.dart';
import '../widgets/therapist_card.dart';
import 'spa_booking_confirmed_page.dart';

String _inr(int minor) => '₹${(minor / 100).round()}';

/// 'Tue 1 Dec'.
String _dayLabel(DateTime d) => DateFormat('EEE d MMM').format(d);

class SpaDetailPage extends StatelessWidget {
  const SpaDetailPage({super.key, required this.spaId});
  final String spaId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SpaDetailBloc>()..add(SpaDetailRequested(spaId)),
      child: const _SpaDetailView(),
    );
  }
}

class _SpaDetailView extends StatelessWidget {
  const _SpaDetailView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocConsumer<SpaDetailBloc, SpaDetailState>(
        listenWhen: (a, b) =>
            a.notificationId != b.notificationId ||
            (a.booking != b.booking && b.booking == BookingStage.confirmed),
        listener: (context, state) {
          if (state.booking == BookingStage.confirmed &&
              state.confirmed != null) {
            final svc = state.detail!.services[state.serviceIndex];
            final d = state.days[state.dayIndex];
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => SpaBookingConfirmedPage(
                  booking: state.confirmed!,
                  spaName: state.detail!.spa.name,
                  serviceName: svc.name,
                  durationMin: svc.durationMin,
                  whenLabel: '${_dayLabel(d)}, ${state.slot}',
                  whereLabel: state.mode == 'at_home'
                      ? context.l10n.spa.yourHome
                      : state.detail!.spa.area,
                ),
              ),
            );
          } else if (state.failure != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    paymentFailureMessage(state.failure!, context.l10n),
                  ),
                ),
              );
          }
        },
        builder: (context, state) {
          if (state.status == SpaDetailStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          if (state.status == SpaDetailStatus.failure || state.detail == null) {
            return _error(context);
          }
          return _content(context, state);
        },
      ),
    );
  }

  Widget _error(BuildContext context) => MelaBackground(
    child: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                color: AppColors.muted,
                size: 44,
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.spa.detailLoadFailed,
                style: MelaText.muted(context),
              ),
              const SizedBox(height: 14),
              MelaButton(
                label: context.l10n.common.back,
                expand: false,
                style: MelaButtonStyle.line,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _content(BuildContext context, SpaDetailState s) {
    final words = context.l10n.spa;
    final spa = s.detail!.spa;
    final svc = s.detail!.services.isEmpty
        ? null
        : s.detail!.services[s.serviceIndex];
    return MelaBackground(
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 110),
            children: [
              SpaPhotoGallery(photos: spa.photos),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(spa.name, style: MelaText.h2(context)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.star,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          spa.ratingAvg > 0
                              ? spa.ratingAvg.toStringAsFixed(1)
                              : words.ratingNew,
                          style: const TextStyle(
                            color: AppColors.fg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '${words.reviewCount(spa.ratingCount)} · '
                            '${spa.area}, ${spa.city}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: MelaText.muted(context, size: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        MelaPill(
                          label: words.tradeLicence(spa.licenceNo),
                          icon: Icons.verified_user_rounded,
                          tone: PillTone.leaf,
                        ),
                      ],
                    ),
                    if (spa.description.trim().isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _label(words.about),
                      const SizedBox(height: 8),
                      Text(
                        spa.description.trim(),
                        key: const Key('spaDetail_about'),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ],
                    if (spa.workingHours.isNotEmpty ||
                        fullAddress(spa).isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _label(words.whenAndWhere),
                      const SizedBox(height: 8),
                      SpaInfoCard(spa: spa, now: DateTime.now()),
                    ],
                    if (spa.licenceVerified ||
                        spa.homeVisitAvailable ||
                        spa.coupleFriendly ||
                        spa.amenities.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _label(words.whatYouGet),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (spa.licenceVerified)
                            MelaPill(
                              key: const Key('spa_licensedBadge'),
                              label: words.licenceChecked,
                              icon: Icons.verified_user_rounded,
                              tone: PillTone.leaf,
                            ),
                          if (spa.homeVisitAvailable)
                            MelaPill(
                              label: words.homeVisits,
                              icon: Icons.home_rounded,
                              tone: PillTone.gold,
                            ),
                          if (spa.coupleFriendly)
                            MelaPill(
                              label: words.coupleRoom,
                              icon: Icons.favorite_rounded,
                              tone: PillTone.gold,
                            ),
                          for (final a in spa.amenities)
                            MelaPill(label: a, tone: PillTone.rose),
                        ],
                      ),
                    ],
                    if (s.detail!.therapists.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _label(words.meetTheTeam),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        key: const Key('spaDetail_team'),
                        scrollDirection: Axis.horizontal,
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (
                                var i = 0;
                                i < s.detail!.therapists.length;
                                i++
                              ) ...[
                                if (i != 0) const SizedBox(width: 10),
                                TherapistCard(
                                  therapist: s.detail!.therapists[i],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    _label(words.reviews),
                    const SizedBox(height: 8),
                    ReviewsSection(place: ReviewPlace.spa, id: spa.id),
                    const SizedBox(height: 20),
                    _label(words.service),
                    const SizedBox(height: 8),
                    MelaCard(
                      child: Column(
                        children: [
                          for (
                            var i = 0;
                            i < s.detail!.services.length;
                            i++
                          ) ...[
                            if (i != 0)
                              const Divider(height: 1, color: AppColors.line),
                            _serviceRow(context, s, i),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    _label(words.where),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _opt(
                            context,
                            s.mode == 'at_spa',
                            words.atTheSpa,
                            spa.area,
                            () => context.read<SpaDetailBloc>().add(
                              const SpaModeSelected('at_spa'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _opt(
                            context,
                            s.mode == 'at_home',
                            words.atMyHome,
                            (spa.homeVisitAvailable &&
                                    (svc?.homeVisitAvailable ?? false))
                                ? words.homeVisitNote
                                : words.homeVisitNotOffered,
                            (spa.homeVisitAvailable &&
                                    (svc?.homeVisitAvailable ?? false))
                                ? () => context.read<SpaDetailBloc>().add(
                                    const SpaModeSelected('at_home'),
                                  )
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _label(words.therapistPreference),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Expanded must sit directly in the Row: inside the
                        // Padding it breaks the build and release builds
                        // paint the whole page grey.
                        for (final p in const ['any', 'female', 'male'])
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: p == 'male' ? 0 : 10,
                              ),
                              child: _prefChip(context, s.pref == p, p),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _label(words.day),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 0; i < s.days.length; i++)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i == s.days.length - 1 ? 0 : 8,
                              ),
                              child: _dayBox(context, s, i),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _label(words.time),
                    const SizedBox(height: 8),
                    _slots(context, s),
                    const SizedBox(height: 20),
                    if (s.quote != null) _priceCard(context, s),
                  ],
                ),
              ),
            ],
          ),
          // back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 14,
            child: _circleBack(context),
          ),
          // sticky foot
          Positioned(left: 0, right: 0, bottom: 0, child: _foot(context, s)),
        ],
      ),
    );
  }

  Widget _label(String t) => Text(
    t.toUpperCase(),
    style: const TextStyle(
      color: AppColors.muted,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.9,
    ),
  );

  Widget _serviceRow(BuildContext context, SpaDetailState s, int i) {
    final svc = s.detail!.services[i];
    final on = s.serviceIndex == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.read<SpaDetailBloc>().add(SpaServiceSelected(i)),
      child: Container(
        color: on ? AppColors.accentSoft : Colors.transparent,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: on ? AppColors.accent : AppColors.line,
                  width: on ? 7 : 2,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    svc.name,
                    style: const TextStyle(
                      color: AppColors.fg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    context.l10n.spa.minutes(svc.durationMin),
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  if (svc.description.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        svc.description.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.3,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              _inr(svc.priceMinor),
              style: const TextStyle(
                color: AppColors.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _opt(
    BuildContext context,
    bool on,
    String title,
    String sub,
    VoidCallback? onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: on ? AppColors.accentSoft : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: on ? AppColors.accent : AppColors.line,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                style: const TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The words for a therapist preference the server stores ('any',
  /// 'female' or 'male').
  static String _prefLabel(SpaStrings words, String pref) => switch (pref) {
    'female' => words.female,
    'male' => words.male,
    _ => words.anyTherapist,
  };

  Widget _prefChip(BuildContext context, bool on, String p) {
    return GestureDetector(
      onTap: () => context.read<SpaDetailBloc>().add(SpaPrefSelected(p)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? AppColors.accentSoft : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: on ? AppColors.accent : AppColors.line,
            width: 1.5,
          ),
        ),
        child: Text(
          _prefLabel(context.l10n.spa, p),
          style: const TextStyle(
            color: AppColors.fg,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _dayBox(BuildContext context, SpaDetailState s, int i) {
    final d = s.days[i];
    final on = s.dayIndex == i;
    return GestureDetector(
      onTap: () => context.read<SpaDetailBloc>().add(SpaDaySelected(i)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: on ? AppColors.accent : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: on ? Colors.transparent : AppColors.line),
          boxShadow: on
              ? const [
                  BoxShadow(color: AppColors.goldDeep, offset: Offset(0, 4)),
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              i == 0 ? context.l10n.spa.today : DateFormat.E().format(d),
              style: TextStyle(
                color: on ? AppColors.accentInk : AppColors.muted,
                fontSize: 11,
              ),
            ),
            Text(
              '${d.day}',
              style: TextStyle(
                color: on ? AppColors.accentInk : AppColors.fg,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slots(BuildContext context, SpaDetailState s) {
    if (s.slotsLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      );
    }
    if (s.slots.isEmpty) {
      return Text(
        context.l10n.spa.noSlots,
        style: MelaText.muted(context, size: 12),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final slot in s.slots)
          _slotChip(context, s, slot.time, slot.available),
      ],
    );
  }

  Widget _slotChip(
    BuildContext context,
    SpaDetailState s,
    String time,
    bool available,
  ) {
    final on = s.slot == time;
    final label = formatClock(time);
    return GestureDetector(
      onTap: available
          ? () => context.read<SpaDetailBloc>().add(SpaSlotSelected(time))
          : null,
      child: Opacity(
        opacity: available ? 1 : 0.3,
        child: Container(
          width: (MediaQuery.of(context).size.width - 36 - 24) / 4,
          padding: const EdgeInsets.symmetric(vertical: 11),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? AppColors.accentSoft : AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: on ? AppColors.accent : AppColors.line),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: on ? AppColors.accent : AppColors.fg,
              fontWeight: FontWeight.w600,
              fontSize: 12,
              decoration: available ? null : TextDecoration.lineThrough,
            ),
          ),
        ),
      ),
    );
  }

  Widget _priceCard(BuildContext context, SpaDetailState s) {
    final words = context.l10n.spa;
    final q = s.quote!.price;
    Widget kv(String k, String v, {Color? c, bool total = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            k,
            style: TextStyle(
              color: c ?? AppColors.fg,
              fontWeight: total ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          Text(
            v,
            style: TextStyle(
              color: c ?? AppColors.fg,
              fontWeight: total ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    return MelaCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        children: [
          kv(s.quote!.serviceName, _inr(q.base)),
          if (q.homeVisitFee > 0) kv(words.homeVisit, _inr(q.homeVisitFee)),
          if (q.plusDiscount > 0)
            kv(words.plusDiscount, '−${_inr(q.plusDiscount)}', c: AppColors.ok),
          kv(words.gst(q.gstPercent), _inr(q.gst)),
          const Divider(color: AppColors.line, height: 18),
          kv(words.total, _inr(q.total), total: true),
        ],
      ),
    );
  }

  Widget _circleBack(BuildContext context) => GestureDetector(
    onTap: () => Navigator.of(context).maybePop(),
    child: Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0x59000000),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.arrow_back_rounded,
        color: Colors.white,
        size: 22,
      ),
    ),
  );

  Widget _foot(BuildContext context, SpaDetailState s) {
    final words = context.l10n.spa;
    final total = s.quote?.price.total ?? 0;
    final d = s.days[s.dayIndex];
    final contact = context.read<AuthBloc>().state.user?.phone;
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        12,
        18,
        12 + MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Color(0xF2341143),
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _inr(total),
                  style: const TextStyle(
                    color: AppColors.fg,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  s.slot == null
                      ? context.l10n.common.selectTime
                      : '${_dayLabel(d)} · ${formatClock(s.slot!)}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          MelaButton(
            label: words.bookAndPay,
            expand: false,
            isLoading: s.booking == BookingStage.processing,
            onPressed: s.canBook
                ? () => context.read<SpaDetailBloc>().add(
                    SpaBookPressed(
                      contact: contact == null ? null : '+$contact',
                      describePayment: words.paymentDescription,
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}
