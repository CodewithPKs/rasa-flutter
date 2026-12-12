import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasa/core/theme/app_theme.dart';
import 'package:rasa/core/web/web_scope.dart';
import 'package:rasa/core/widgets/web/app_only.dart';
import 'package:rasa/features/dating/domain/entities/dating_entities.dart';
import 'package:rasa/features/dating/presentation/pages/chat_page.dart';
import 'package:rasa/features/dating/presentation/pages/chats_page.dart';
import 'package:rasa/features/dating/presentation/pages/discover_profile_page.dart';
import 'package:rasa/features/events/presentation/pages/nearby_page.dart';
import 'package:rasa/features/spa/presentation/pages/spa_detail_page.dart';
import 'package:rasa/features/stays/presentation/detail/pages/stay_detail_page.dart';
import 'package:rasa/features/stays/presentation/host/pages/host_home_page.dart';
import 'package:rasa/features/stays/presentation/host_editor/pages/listing_editor_page.dart';
import 'package:rasa/features/stays/presentation/trips/pages/trips_page.dart';
import 'package:rasa/features/verification/presentation/id_verify/pages/id_verify_page.dart';
import 'package:rasa/features/verification/presentation/verify/pages/verify_page.dart';

/// On the website every page of a feature that lives in the phone app says
/// so, without loading anything (no repository is registered here).
void main() {
  final pages = <String, (Widget, AppOnly)>{
    'spa': (const SpaDetailPage(spaId: 's1'), AppOnly.spa),
    'stay': (const StayDetailPage(stayId: 'st1'), AppOnly.stays),
    'trips': (const TripsPage(), AppOnly.stays),
    'hosting': (const HostHomePage(), AppOnly.stays),
    'listing editor': (const ListingEditorPage(), AppOnly.stays),
    'chats': (const DatingChatsPage(), AppOnly.chats),
    'chat': (
      const DatingChatPage(conversationId: 'c1', title: 'Isha'),
      AppOnly.chats,
    ),
    'profile': (
      const DiscoverProfilePage(
        profile: DiscoverProfile(userId: 'u1', name: 'Isha'),
      ),
      AppOnly.dating,
    ),
    'nearby': (
      const NearbyPage(eventId: 'e1', lng: 77.4, lat: 23.2, eventTitle: 'Gig'),
      AppOnly.dating,
    ),
    'selfie': (const VerifyPage(), AppOnly.verification),
    'ID': (const IdVerifyPage(), AppOnly.verification),
  };

  for (final MapEntry(key: name, value: (page, feature)) in pages.entries) {
    testWidgets('the $name page lives in the app', (tester) async {
      await tester.pumpWidget(
        WebScope(
          inBrowser: true,
          child: MaterialApp(theme: AppTheme.dark, home: page),
        ),
      );
      await tester.pump();
      expect(find.byType(AppOnlyPage), findsOneWidget, reason: name);
      expect(
        find.byKey(Key('appOnly_${feature.name}')),
        findsOneWidget,
        reason: name,
      );
      expect(tester.takeException(), isNull, reason: name);
    });
  }
}
