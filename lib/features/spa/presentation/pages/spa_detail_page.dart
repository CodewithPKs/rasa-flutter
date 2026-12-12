import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';
import 'package:rasa/core/widgets/buttons/primary_button.dart';
import 'package:rasa/core/widgets/page_header.dart';
import 'package:rasa/core/widgets/reload_widget.dart';
import 'package:rasa/core/widgets/sticky_action_bar.dart';
import 'package:rasa/features/saved/presentation/bloc/saved_bloc.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';

import '../../domain/entities/spa.dart';
import '../../domain/entities/spa_detail.dart';
import '../bloc/spa_detail_bloc.dart';
import '../utils/spa_failure_message.dart';
import '../utils/spa_format.dart';
import '../widgets/spa_detail_body.dart';
import '../widgets/spa_detail_header.dart';
import '../widgets/spa_skeleton.dart';
import 'spa_booking_page.dart';

/// One spa: photos, services, team, reviews, hours and address. Booking
/// happens on [SpaBookingPage], which shares this page's bloc.
class SpaDetailPage extends StatelessWidget {
  const SpaDetailPage({
    super.key,
    required this.spaId,
    this.initialServiceName,
  });

  final String spaId;

  /// Picks the service with this name once the spa has loaded, e.g. to book
  /// the same one again.
  final String? initialServiceName;

  @override
  Widget build(BuildContext context) {
    // The website leaves this to the phone app.
    if (context.inBrowser) return const AppOnlyPage(feature: AppOnly.spa);
    return RepositoryProvider<ExternalActions>(
      create: (_) => sl(),
      child: BlocProvider(
        create: (_) => sl<SpaDetailBloc>()..add(SpaDetailRequested(spaId)),
        child: _SpaDetailView(spaId: spaId, serviceName: initialServiceName),
      ),
    );
  }
}

class _SpaDetailView extends StatefulWidget {
  const _SpaDetailView({required this.spaId, this.serviceName});

  final String spaId;
  final String? serviceName;

  @override
  State<_SpaDetailView> createState() => _SpaDetailViewState();
}

class _SpaDetailViewState extends State<_SpaDetailView> {
  /// Whether the photos are scrolled away.
  bool _folded = false;

  void _onLoaded(BuildContext context, SpaDetailState state) {
    final detail = state.detail!;
    context.read<SavedBloc?>()?.add(PlaceOpened(savedSpa(detail.spa)));
    final wanted = widget.serviceName?.trim().toLowerCase();
    if (wanted == null) return;
    final i = detail.services.indexWhere(
      (s) => s.name.trim().toLowerCase() == wanted,
    );
    if (i >= 0) context.read<SpaDetailBloc>().add(SpaServiceSelected(i));
  }

  /// Opens the booking steps; a service tapped in the menu is already picked.
  void _book({int? service}) {
    final bloc = context.read<SpaDetailBloc>();
    if (service != null) bloc.add(SpaServiceSelected(service));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: SpaBookingPage(
            firstStep: service == null
                ? SpaBookingStep.service
                : SpaBookingStep.place,
          ),
        ),
      ),
    );
  }

  void _share(Spa spa) => unawaited(
    context.read<ExternalActions>().share(
      context.l10n.spa.shareSpa(spa.name, spaPlace(spa)),
    ),
  );

  Future<void> _directions(Spa spa, String address) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.spa.mapsFailed;
    final url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${spa.name}, $address',
    });
    final opened = await context.read<ExternalActions>().openUrl('$url');
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SpaDetailBloc, SpaDetailState>(
      listenWhen: (a, b) =>
          a.status != b.status && b.status == SpaDetailStatus.ready,
      listener: _onLoaded,
      builder: (context, state) {
        if (state.status == SpaDetailStatus.failure) return _error(state);
        final detail = state.detail;
        return Scaffold(
          body: _scroll(detail),
          bottomNavigationBar: detail == null ? null : _bar(state),
        );
      },
    );
  }

  Widget _error(SpaDetailState state) {
    final words = context.l10n.spa;
    final failure = state.failure;
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: words.spa,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: ReloadWidget(
              errorMessage: failure == null
                  ? words.detailLoadFailed
                  : spaFailureMessage(failure, context.l10n),
              onReload: () => context.read<SpaDetailBloc>().add(
                SpaDetailRequested(widget.spaId),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scroll(SpaDetail? loaded) {
    final detail = loaded ?? placeholderSpaDetail;
    final spa = detail.spa;
    final foldAt =
        SpaDetailHeader.heightFor(context, spa) -
        MediaQuery.paddingOf(context).top -
        kToolbarHeight;
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (n) {
        if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
        final folded = n.metrics.pixels >= foldAt;
        if (folded != _folded) setState(() => _folded = folded);
        return false;
      },
      child: CustomScrollView(
        slivers: [
          SpaDetailHeader(
            spa: spa,
            folded: _folded,
            onShare: loaded == null ? null : () => _share(spa),
          ),
          SliverToBoxAdapter(
            child: SpaSkeleton(
              enabled: loaded == null,
              child: SpaDetailBody(
                detail: detail,
                loading: loaded == null,
                onService: (i) => _book(service: i),
                onDirections: (address) => _directions(spa, address),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _bar(SpaDetailState state) {
    final service = state.service;
    if (service == null) return null;
    final words = context.l10n.spa;
    final quote = state.quoteLoading ? null : state.quote;
    return StickyActionBar(
      title: inr(quote?.price.total ?? service.priceMinor),
      caption: quote == null
          ? words.beforeGst(service.name)
          : words.withGst(service.name),
      action: PrimaryButton(
        key: const Key('spaDetail_book'),
        label: words.book,
        onPressed: _book,
      ),
    );
  }
}
