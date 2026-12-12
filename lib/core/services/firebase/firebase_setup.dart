import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:rasa/core/config/env.dart';

/// Whether [initFirebase] worked, so push and usage statistics can run.
/// Never on the website.
bool get firebaseOn => !kIsWeb && Firebase.apps.isNotEmpty;

/// Starts Firebase from `.env`. With any key missing it stays off and the
/// app works without push and usage statistics. The keys are the Android
/// app's, so the website leaves Firebase off.
Future<void> initFirebase() async {
  if (kIsWeb) return;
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
