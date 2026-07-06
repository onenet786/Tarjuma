import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' hide AppState;
import 'app.dart';
import 'providers/app_state.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase is optional; app works in offline/demo mode without it.
    debugPrint('Firebase initialization skipped: $e');
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const BoloSeekhoApp(),
    ),
  );
}
