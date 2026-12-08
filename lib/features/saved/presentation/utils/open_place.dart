import 'package:flutter/material.dart';
import 'package:rasa/features/events/presentation/pages/event_detail_page.dart';
import 'package:rasa/features/spa/presentation/pages/spa_detail_page.dart';
import 'package:rasa/features/stays/presentation/detail/pages/stay_detail_page.dart';

import '../../domain/entities/saved_place.dart';

/// Opens the page of a spa, event or stay.
Future<void> openPlace(BuildContext context, PlaceKind kind, String id) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => switch (kind) {
          PlaceKind.spa => SpaDetailPage(spaId: id),
          PlaceKind.event => EventDetailPage(eventId: id),
          PlaceKind.stay => StayDetailPage(stayId: id),
        },
      ),
    );
