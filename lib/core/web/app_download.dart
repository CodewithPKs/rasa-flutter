import 'package:flutter/material.dart';
import 'package:rasa/core/config/env.dart';
import 'package:rasa/core/di/injection_container.dart';
import 'package:rasa/core/l10n/app_strings_scope.dart';
import 'package:rasa/core/services/external_actions.dart';

/// Whether there is a link to the phone app (`APP_DOWNLOAD_URL`).
bool get appDownloadOn => Env.appDownloadUrl != null;

/// Opens the phone app's download: the server's `/get` link sends Android
/// phones to the app and others to a page about it.
Future<void> openAppDownload(BuildContext context) async {
  final url = Env.appDownloadUrl;
  if (url == null) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final failed = context.l10n.web.linkFailed;
  final ok = await sl<ExternalActions>().openUrl(url);
  if (!ok) messenger?.showSnackBar(SnackBar(content: Text(failed)));
}
