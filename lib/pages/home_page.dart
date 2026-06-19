import 'dart:convert';

import 'package:demo_app/core/constants/UserTypeConstants.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_type_model.dart';
import '../services/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  int? _userType;

  @override
  void initState() {
    super.initState();
    _isRoutingByUserType();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ana Sayfa'),
        actions: [
          // Çıkış butonu
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: const Center(
        child: Text('Hoş Geldiniz!'),
      ),
    );
  }

  Future<void> _logout() async {
    // Token sil
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');

    // Login sayfasına yönlendir
    Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> _isRoutingByUserType() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.get('token');

    if (token == null) {
      Navigator.pushReplacementNamed(context, '/login');
    }

    final response = await _authService.getUserType(token.toString());

    if (response.statusCode == 401) {
      _logout();
    } else if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      _userType = responseBody['data'];
      if (_userType == UserTypeConstants.ADMIN) {
        Navigator.pushReplacementNamed(context, '/admin-home-page');
      } else if (_userType == UserTypeConstants.COMPANY) {
        Navigator.pushReplacementNamed(context, '/company-home-page');
      } else if (_userType == UserTypeConstants.CUSTOMER) {
        Navigator.pushReplacementNamed(context, '/customer-home-page');
      }
    }
  }
}