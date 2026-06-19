import 'dart:convert';

import 'package:demo_app/models/bus_trip_response_model.dart';
import 'package:demo_app/models/save_ticket_model.dart';
import 'package:demo_app/services/bus_station_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/UserTypeConstants.dart';
import '../models/user_account_info_model.dart';
import '../services/auth_service.dart';

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({Key? key}) : super(key: key);

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  final AuthService _authService = AuthService();
  final BusStationService _busStationService = BusStationService();
  int? _userType;
  bool _isLoading = true;
  late UserAccountInfoModel? _userAccountInfo = UserAccountInfoModel(userType: 0, email: '');
  List<BusTripResponseModel> _trips = [];

  @override
  void initState() {
    super.initState();
    _isRoutingByUserType();
    _getUserAccountInfo();
    _getBusTrips();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Müşteri Ana Sayfa'),
        actions: [
          // Çıkış butonu
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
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
                  Navigator.pushNamed(context, '/customer-home-page');
                },
              ),
              ListTile(
                leading: const Icon(Icons.airplane_ticket),
                title: const Text('Biletlerim'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/my-tickets');
                },
              ),
              ListTile(
                leading: const Icon(Icons.location_history),
                title: const Text('Konum Alma'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/my-location');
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
        body: _isLoading
            ? const Center(
          child: CircularProgressIndicator(),
        )
            : ListView.builder(
          itemCount: _trips.length,
          itemBuilder: (context, index) {
            final trip = _trips[index];

            return Card(
              margin: const EdgeInsets.all(10),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          trip.departureBusStationName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Center(
                          child: Icon(Icons.arrow_downward),
                        ),
                        Text(
                          trip.arrivalBusStationName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "${trip.departureDateTime} ➜ ${trip.arrivalDateTime}",
                    ),

                    const Divider(),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${trip.price} ₺",
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => _saveTicket(trip.id),
                          child: const Text('Bilet Al'),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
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

  Future<void> _saveTicket(int tripId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.get('token');

    final request = SaveTicketModel(
        tripId: tripId
    );
    try {
      setState(() {
        _isLoading = true;
      });
      final response = await _busStationService.saveTicket(request, token.toString());

      if (response['success'] == false) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${response['errorMessage']}')),
        );
        return;
      }

      // Başarılıysa yönlendir
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bilet Alma İşlemi Başarılıdır.')),
      );
      Navigator.pushReplacementNamed(context, '/company-home-page');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }

  }

  Future<void> _getBusTrips() async {
    //setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.get('token');

      final response = await _busStationService.getBusTrips(token.toString());
      setState(() {
        if (response['success'] == true) {
          final Map<String, dynamic> body = response;
          final List<dynamic> jsonList = body['data'];
          _trips = jsonList.map((json) => BusTripResponseModel.fromJson(json)).toList();
        }
      });
    } catch (e) {
      print('Hata: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

}