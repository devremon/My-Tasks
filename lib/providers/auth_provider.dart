import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';
import '../services/hive_service.dart';

class AuthProvider with ChangeNotifier {
  final HiveService _hiveService = HiveService();
  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> register(String name, String email, String password) async {
    try {
      final user = User(
        id: const Uuid().v4(),
        name: name,
        email: email,
        password: password,
      );
      
      await _hiveService.registerUser(user);
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final user = _hiveService.getUserByEmail(email);
      if (user != null && user.password == password) {
        _currentUser = user;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
  void logout() {
    _currentUser = null;
    notifyListeners();
  }
  void updateCurrentUser(User user) {
    _currentUser = user;
    notifyListeners();
  }
}