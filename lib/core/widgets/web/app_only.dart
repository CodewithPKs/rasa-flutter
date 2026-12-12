import 'package:flutter/material.dart';
import 'package:rasa/core/assets/app_assets.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/l10n/strings/web_strings.dart';
import 'package:rasa/core/theme/app_tokens.dart';
import 'package:rasa/core/web/app_download.dart';
import 'package:rasa/core/web/web_scope.dart';

import '../art/heat_art.dart';
import '../buttons/primary_button.dart';
import '../empty_state.dart';
import '../page_header.dart';
import '../sheets/app_info_sheet.dart';
import 'get_app_card.dart';

/// What the website leaves to the phone app. Where one of these starts, a
/// page checks `context.inBrowser` and shows [AppOnlyPanel], [AppOnlyPage] or
/// [showAppOnlySheet] instead.
enum AppOnly {
  /// Spa pages and booking.
  spa,

  /// Stays: the stay pages, trips and hosting.
  stays,

  /// Discover, a person's profile and Nearby: other people's photos, which
  /// only the app can keep from screenshots.
  dating,

  /// Matches and messages, for the same reason.
  chats,

  /// The selfie and ID check, which need the phone's camera.
  verification,

  /// Every payment: tickets, Plus and the organiser pass.
  payment,

  /// Hiding from the phone's contacts, which needs its address book.
  contacts;

  (String title, String body) words(WebStrings w) => switch (this) {
    spa => (w.spaTitle, w.spaBody),
    stays => (w.staysTitle, w.staysBody),
    dating => (w.datingTitle, w.datingBody),
    chats => (w.chatsTitle, w.chatsBody),
    verification => (w.verifyTitle, w.verifyBody),
    payment => (w.paymentTitle, w.paymentBody),
    contacts => (w.contactsTitle, w.contactsBody),
  };

  IconData get icon => switch (this) {
    spa => Icons.spa_outlined,
    stays => Icons.king_bed_outlined,
    dating => Icons.favorite_border_rounded,
    chats => Icons.chat_bubble_outline_rounded,
    verification => Icons.verified_user_outlined,
    payment => Icons.lock_outline_rounded,
    contacts => Icons.contacts_outlined,
  };
}

/// Says that [feature] lives in the phone app and how to get it: a button on
/// a phone, the QR code on a big screen. Fills the width it is given; put it
/// in a scroll view.
class AppOnlyPanel extends StatelessWidget {
  const AppOnlyPanel({
    super.key,
    required this.feature,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpace.page,
      AppSpace.lg,
      AppSpace.page,
      0,
    ),
  });

  final AppOnly feature;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = context.l10n.web;
    final (title, body) = feature.words(words);
    final Widget getIt;
    if (!appDownloadOn) {
      getIt = Text(
        words.openOnPhone,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    } else if (context.wideWeb) {
      getIt = const GetAppQr();
    } else {
      getIt = PrimaryButton(
        key: const Key('appOnly_getApp'),
        label: words.getTheApp,
        leadingIcon: Icons.download_rounded,
        expand: false,
        onPressed: () => openAppDownload(context),
      );
    }
    return Padding(
      key: Key('appOnly_${feature.name}'),
      padding: padding,
      // Never wider than a big phone, whatever the window.
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmptyState(
                title: title,
                message: body,
                icon: feature.icon,
                photoAsset: switch (feature) {
                  AppOnly.spa => AppAssets.spaPhoto,
                  AppOnly.stays => AppAssets.staysPhoto,
                  _ => null,
                },
                art: switch (feature) {
                  AppOnly.dating => HeatScene.kiss,
                  AppOnly.chats => HeatScene.lips,
                  _ => null,
                },
                padding: EdgeInsets.zero,
              ),
              const SizedBox(height: AppSpace.xl),
              Center(child: getIt),
            ],
          ),
        ),
      ),
    );
  }

  static const double _maxWidth = 480;
}

/// A page saying that [feature] lives in the phone app, opened on the
/// website where the phone app would open the feature's page.
class AppOnlyPage extends StatelessWidget {
  const AppOnlyPage({super.key, required this.feature});

  final AppOnly feature;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PageHeader(
            title: context.l10n.web.getTheApp,
            onBack: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: AppSpace.xxl + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: AppOnlyPanel(feature: feature),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tells the user, in a sheet, that [feature] lives in the phone app: with
/// a button to get it on a phone, and its QR code on a big screen.
Future<void> showAppOnlySheet(BuildContext context, AppOnly feature) async {
  final words = context.l10n.web;
  final (title, body) = feature.words(words);
  final link = appDownloadOn && !context.wideWeb;
  final acted = await AppInfoSheet.show(
    context,
    key: Key('appOnly_sheet_${feature.name}'),
    title: title,
    message: body,
    icon: feature.icon,
    actionLabel: link ? words.getTheApp : null,
    extra: appDownloadOn && !link ? const Center(child: GetAppQr()) : null,
  );
  if (acted && link && context.mounted) await openAppDownload(context);
}
