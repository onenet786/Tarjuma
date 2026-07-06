import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'storage_service.dart';

class AuthUser {
  final String phoneNumber;
  final String? displayName;
  final String? uid;
  final bool isAnonymous;

  AuthUser({
    required this.phoneNumber,
    this.displayName,
    this.uid,
    this.isAnonymous = false,
  });
}

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final StorageService _storage = StorageService();
  AuthUser? _currentUser;
  final StreamController<AuthUser?> _authStateController = StreamController<AuthUser?>.broadcast();

  Stream<AuthUser?> get authStateChanges => _authStateController.stream;
  AuthUser? get currentUser => _currentUser;

  Future<bool> isLoggedIn() async {
    final phone = await _storage.getUserPhone();
    if (phone != null && phone.isNotEmpty) {
      _currentUser = AuthUser(phoneNumber: phone, uid: phone);
      return true;
    }
    return false;
  }

  Future<void> sendOtp(String phoneNumber) async {
    // In a real app: integrate Firebase Auth or SMS gateway.
    // For offline/demo, we just simulate a delay.
    await Future.delayed(const Duration(seconds: 1));
    debugPrint('OTP sent to $phoneNumber (demo code: 123456)');
  }

  Future<AuthUser?> verifyOtp(String phoneNumber, String otp) async {
    // Demo verification: accept "123456" or any 6-digit code in debug mode.
    if (otp == '123456' || kDebugMode) {
      await _storage.setUserPhone(phoneNumber);
      _currentUser = AuthUser(phoneNumber: phoneNumber, uid: phoneNumber);
      _authStateController.add(_currentUser);
      return _currentUser;
    }
    throw Exception('Invalid OTP. Demo code is 123456.');
  }

  Future<AuthUser?> signInAnonymously() async {
    final id = 'guest_${Random().nextInt(999999)}';
    _currentUser = AuthUser(phoneNumber: '', uid: id, isAnonymous: true);
    _authStateController.add(_currentUser);
    return _currentUser;
  }

  Future<void> updateProfile({String? name}) async {
    if (name != null && name.isNotEmpty) {
      await _storage.setUserName(name);
      if (_currentUser != null) {
        _currentUser = AuthUser(
          phoneNumber: _currentUser!.phoneNumber,
          displayName: name,
          uid: _currentUser!.uid,
          isAnonymous: _currentUser!.isAnonymous,
        );
        _authStateController.add(_currentUser);
      }
    }
  }

  Future<String?> getUserName() => _storage.getUserName();

  Future<void> signOut() async {
    _currentUser = null;
    await _storage.clear();
    _authStateController.add(null);
  }

  void dispose() {
    _authStateController.close();
  }
}
