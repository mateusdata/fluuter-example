import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthNotifier extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isInitialized = false;
  String _name = '';
  String _email = '';

  bool get isAuthenticated => _isAuthenticated;
  bool get isInitialized => _isInitialized;
  String get name => _name;
  String get email => _email;

  AuthNotifier() {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('isLoggedIn') ?? false;
    _name = prefs.getString('userName') ?? 'Usuario Convidado';
    _email = prefs.getString('userEmail') ?? '';
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userEmail', email);
    
    _isAuthenticated = true;
    _email = email;
    _name = prefs.getString('userName') ?? 'Usuario Local';
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userEmail', email);
    await prefs.setString('userName', name);
    
    _isAuthenticated = true;
    _email = email;
    _name = name;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);
    _isAuthenticated = false;
    notifyListeners();
  }
}

final authNotifier = AuthNotifier();
