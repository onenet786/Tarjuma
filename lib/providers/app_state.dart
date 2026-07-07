import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import '../constants/app_constants.dart';

class AppState extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final AuthService _auth = AuthService();

  String _language = AppConstants.defaultLanguage;
  String get language => _language;

  String? _userPhone;
  String? get userPhone => _userPhone;

  String? _userName;
  String? get userName => _userName;

  int _coins = 0;
  int get coins => _coins;

  int _streak = 0;
  int get streak => _streak;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  AppState() {
    _loadState();
  }

  Future<void> _loadState() async {
    _setLoading(true);
    _language = await _storage.getLanguage();
    _userPhone = await _storage.getUserPhone();
    _userName = await _storage.getUserName();
    _coins = await _storage.getCoins();
    _streak = await _storage.getStreak();
    _isLoggedIn = await _auth.isLoggedIn();
    _themeMode = await _loadThemeMode();
    _setLoading(false);
    notifyListeners();
  }

  Future<void> refresh() async => _loadState();

  Future<ThemeMode> _loadThemeMode() async {
    final mode = await _storage.getString(AppConstants.prefThemeMode);
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    await _storage.setLanguage(lang);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final modeString = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.dark
            ? 'dark'
            : 'system';
    await _storage.setString(AppConstants.prefThemeMode, modeString);
    notifyListeners();
  }

  Future<void> login(String phone, String name) async {
    await _storage.setUserPhone(phone);
    if (name.isNotEmpty) await _storage.setUserName(name);
    _userPhone = phone;
    _userName = name;
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    await _auth.signOut();
    _userPhone = null;
    _userName = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<void> addCoins(int amount) async {
    _coins += amount;
    await _storage.setCoins(_coins);
    notifyListeners();
  }

  Future<void> deductCoins(int amount) async {
    _coins = (_coins - amount).clamp(0, 99999999);
    await _storage.setCoins(_coins);
    notifyListeners();
  }

  Future<void> updateStreak() async {
    final today = DateTime.now();
    final last = await _storage.getLastLessonDate();
    if (last == null || !_isSameDay(last, today)) {
      if (last != null && _isYesterday(last, today)) {
        _streak++;
      } else {
        _streak = 1;
      }
      await _storage.setStreak(_streak);
      await _storage.setLastLessonDate(today);
      notifyListeners();
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _isYesterday(DateTime last, DateTime today) {
    final yesterday = today.subtract(const Duration(days: 1));
    return _isSameDay(last, yesterday);
  }
}
