import 'dart:convert';
import 'dart:io';

import 'package:demo_app/models/save_ticket_model.dart';
import 'package:demo_app/models/user_type_model.dart';
import 'package:demo_app/models/user_register_model.dart';
import 'package:http/http.dart' as http;

import '../models/save_trip_model.dart';
import '../models/user_login_model.dart';

class TicketService {
  final String baseUrl = 'http://10.0.2.2:5000/api';

  Future<dynamic> getTicketList(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/ticket/list'),
      headers: {'Content-Type': 'application/json', "Authorization": "Bearer $token"},
    );

    return jsonDecode(response.body);

  }

}