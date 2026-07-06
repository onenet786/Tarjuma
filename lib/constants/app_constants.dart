import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'BoloSeekho';
  static const String tagline = 'Bolna seekho, kamaana seekho';
  static const String appVersion = '1.0.0';

  // Colors
  static const Color primaryColor = Color(0xFF00695C);
  static const Color secondaryColor = Color(0xFFFFB300);
  static const Color accentColor = Color(0xFF4DB6AC);
  static const Color errorColor = Color(0xFFE53935);
  static const Color successColor = Color(0xFF43A047);
  static const Color warningColor = Color(0xFFFDD835);

  // Storage keys
  static const String prefLanguage = 'language';
  static const String prefOnboardingComplete = 'onboarding_complete';
  static const String prefUserPhone = 'user_phone';
  static const String prefUserName = 'user_name';
  static const String prefCoins = 'coins';
  static const String prefStreak = 'streak';
  static const String prefLastLessonDate = 'last_lesson_date';
  static const String prefSavedPhrases = 'saved_phrases';
  static const String prefThemeMode = 'theme_mode';

  // Languages
  static const String langUrdu = 'ur';
  static const String langEnglish = 'en';
  static const String langRomanUrdu = 'roman';

  // Defaults
  static const String defaultLanguage = langUrdu;

  // API integration placeholders
  static const String googleTranslateApiUrl =
      'https://translation.googleapis.com/language/translate/v2';
  static const String googleSpeechApiUrl =
      'https://speech.googleapis.com/v1/speech:recognize';
  static const String openAiWhisperUrl = 'https://api.openai.com/v1/audio/transcriptions';
  static const String geminiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';
}
