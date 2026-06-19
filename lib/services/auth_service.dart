import 'dart:convert';
import 'dart:io';

import 'package:demo_app/models/user_type_model.dart';
import 'package:demo_app/models/user_register_model.dart';
import 'package:http/http.dart' as http;

import '../models/user_login_model.dart';

class AuthService {
  final String baseUrl = 'http://10.0.2.2:5000/api';

  Future<dynamic> login(UserLoginModel request) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> register(UserRegisterModel request) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> getUserType(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/user-type'),
      headers: {'Content-Type': 'application/json', "Authorization": "Bearer $token"},
    );

    return response;
  }

  Future<dynamic> getUserTypesForRegisterPage() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/user-types-register-page'),
      headers: {'Content-Type': 'application/json'},
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> getUserAccountInfo(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/user/account-info'),
      headers: {'Content-Type': 'application/json', "Authorization": "Bearer $token"},
    );

    return response;
  }

}