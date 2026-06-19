import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/UserTypeConstants.dart';
import '../models/user_account_info_model.dart';
import '../services/auth_service.dart';

class CompanyHomePage extends StatefulWidget {
  const CompanyHomePage({Key? key}) : super(key: key);

  @override
  State<CompanyHomePage> createState() => _CompanyHomePageState();
}

class _CompanyHomePageState extends State<CompanyHomePage> {
  final AuthService _authService = AuthService();
  int? _userType;
  late UserAccountInfoModel? _userAccountInfo = UserAccountInfoModel(userType: 0, email: '');

  @override
  void initState() {
    super.initState();
    _isRoutingByUserType();
    _getUserAccountInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firma Ana Sayfa'),
        actions: [
          // Çıkış butonu
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      // Drawer ekle
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Üst başlık
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    child: Icon(Icons.person, size: 30),
                  ),
                  SizedBox(height: 8),
                  Text(_userAccountInfo?.email ?? '',
                      style: TextStyle(color: Colors.white, fontSize: 18))
                  /*,
                  Text('ali@email.com',
                      style: TextStyle(color: Colors.white70)),*/
                ],
              ),
            ),

            // Menü öğeleri
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Ana Sayfa'),
              onTap: () {
                Navigator.pop(context); // drawer kapat
                Navigator.pushNamed(context, '/admin-home-page');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bus_alert_outlined),
              title: const Text('Sefer Ekle'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/add-bus-trip');
              },
            ),
            /*ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Ayarlar'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/settings');
              },
            ),*/

            const Divider(),

            // Çıkış
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Çıkış', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
      body: const Center(
        child: Text('Hoş Geldiniz Firma!'),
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
      } else if (_userType == UserTypeConstants.CUSTOMER) {
        Navigator.pushReplacementNamed(context, '/customer-home-page');
      }
    }
  }

  Future<void> _getUserAccountInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.get('token');
    final response = await _authService.getUserAccountInfo(token.toString());

    final responseJson = jsonDecode(response.body);

    if (responseJson['success'] == true)  {
      setState(() => _userAccountInfo = UserAccountInfoModel.fromJson(responseJson['data']));
    }

  }
}