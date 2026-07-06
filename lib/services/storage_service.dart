import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../models/phrase.dart';
import '../models/lesson.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get _preferences async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<void> setString(String key, String value) async {
    final p = await _preferences;
    await p.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final p = await _preferences;
    return p.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    final p = await _preferences;
    await p.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    final p = await _preferences;
    return p.getBool(key);
  }

  Future<void> setInt(String key, int value) async {
    final p = await _preferences;
    await p.setInt(key, value);
  }

  Future<int?> getInt(String key) async {
    final p = await _preferences;
    return p.getInt(key);
  }

  Future<void> setStringList(String key, List<String> value) async {
    final p = await _preferences;
    await p.setStringList(key, value);
  }

  Future<List<String>?> getStringList(String key) async {
    final p = await _preferences;
    return p.getStringList(key);
  }

  Future<void> clear() async {
    final p = await _preferences;
    await p.clear();
  }

  // User profile
  Future<String?> getUserPhone() => getString(AppConstants.prefUserPhone);
  Future<void> setUserPhone(String phone) => setString(AppConstants.prefUserPhone, phone);

  Future<String?> getUserName() => getString(AppConstants.prefUserName);
  Future<void> setUserName(String name) => setString(AppConstants.prefUserName, name);

  Future<String> getLanguage() async {
    return (await getString(AppConstants.prefLanguage)) ?? AppConstants.defaultLanguage;
  }

  Future<void> setLanguage(String lang) => setString(AppConstants.prefLanguage, lang);

  Future<bool> isOnboardingComplete() async {
    return (await getBool(AppConstants.prefOnboardingComplete)) ?? false;
  }

  Future<void> setOnboardingComplete(bool value) =>
      setBool(AppConstants.prefOnboardingComplete, value);

  // Coins and streaks
  Future<int> getCoins() async => (await getInt(AppConstants.prefCoins)) ?? 0;
  Future<void> setCoins(int coins) => setInt(AppConstants.prefCoins, coins);

  Future<void> addCoins(int amount) async {
    final current = await getCoins();
    await setCoins(current + amount);
  }

  Future<int> getStreak() async => (await getInt(AppConstants.prefStreak)) ?? 0;
  Future<void> setStreak(int streak) => setInt(AppConstants.prefStreak, streak);

  Future<DateTime?> getLastLessonDate() async {
    final s = await getString(AppConstants.prefLastLessonDate);
    return s != null ? DateTime.tryParse(s) : null;
  }

  Future<void> setLastLessonDate(DateTime date) =>
      setString(AppConstants.prefLastLessonDate, date.toIso8601String());

  // Saved phrases
  Future<List<Phrase>> getSavedPhrases() async {
    final list = await getStringList(AppConstants.prefSavedPhrases) ?? [];
    return list
        .map((e) => Phrase.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> savePhrase(Phrase phrase) async {
    final saved = await getSavedPhrases();
    if (!saved.any((p) => p.id == phrase.id)) {
      saved.add(phrase);
      await setStringList(
        AppConstants.prefSavedPhrases,
        saved.map((e) => jsonEncode(e.toJson())).toList(),
      );
    }
  }

  Future<void> removePhrase(String id) async {
    final saved = await getSavedPhrases();
    saved.removeWhere((p) => p.id == id);
    await setStringList(
      AppConstants.prefSavedPhrases,
      saved.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  // Lesson progress
  Future<List<UserProgress>> getLessonProgress() async {
    final list = await getStringList('lesson_progress') ?? [];
    return list
        .map((e) => UserProgress.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveLessonProgress(UserProgress progress) async {
    final list = await getLessonProgress();
    list.removeWhere((p) => p.lessonId == progress.lessonId);
    list.add(progress);
    await setStringList(
      'lesson_progress',
      list.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }
}
