import 'dart:convert';
import 'dart:io';

import 'package:demo_app/models/save_ticket_model.dart';
import 'package:demo_app/models/user_type_model.dart';
import 'package:demo_app/models/user_register_model.dart';
import 'package:http/http.dart' as http;

import '../models/save_trip_model.dart';
import '../models/user_login_model.dart';

class BusStationService {
  final String baseUrl = 'http://10.0.2.2:5000/api';

  Future<dynamic> login(UserLoginModel request) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> saveTrip(SaveTripModel request, String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bus-station/save-trip'),
      headers: {'Content-Type': 'application/json', "Authorization": "Bearer $token"},
      body: jsonEncode(request),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> saveTicket(SaveTicketModel request, String token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/bus-station/save-ticket'),
      headers: {'Content-Type': 'application/json', "Authorization": "Bearer $token"},
      body: jsonEncode(request),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> getBusStationList(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/bus-station/list'),
      headers: {'Content-Type': 'application/json', "Authorization": "Bearer $token"},
    );

    return jsonDecode(response.body);

  }

  Future<dynamic> getBusTrips(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/bus-station/bus-trip-list'),
      headers: {'Content-Type': 'application/json', "Authorization": "Bearer $token"},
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