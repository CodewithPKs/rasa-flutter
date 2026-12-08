import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:rasa/core/config/env.dart';

/// Whether [initFirebase] worked, so push and usage statistics can run.
bool get firebaseOn => Firebase.apps.isNotEmpty;

/// Starts Firebase from `.env`. With any key missing it stays off and the
/// app works without push and usage statistics.
Future<void> initFirebase() async {
  final apiKey = Env.firebaseApiKey;
  final appId = Env.firebaseAppId;
  final projectId = Env.firebaseProjectId;
  final senderId = Env.firebaseSenderId;
  if (apiKey == null ||
      appId == null ||
      projectId == null ||
      senderId == null) {
    return;
  }
  try {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        projectId: projectId,
        messagingSenderId: senderId,
      ),
    );
  } catch (e) {
    log('[firebase] off: $e');
  }
}
