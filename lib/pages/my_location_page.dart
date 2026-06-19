import 'dart:io';


import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/bust_station_model.dart';
import '../services/bus_station_service.dart';

class MyLocation extends StatefulWidget {
  const MyLocation({Key? key}) : super(key: key);

  @override
  State<MyLocation> createState() => _MyLocationState();
}

class _MyLocationState extends State<MyLocation> {
  Position? position;
  Position? nearestLocation;
  final BusStationService _busStationService = BusStationService();
  List<BustStationModel> _busStations = [];
  late BustStationModel _nearestStation;
  double shortestDistance = double.infinity;

  @override
  void initState() {
    super.initState(); // her zaman ilk satırda olmalı
    getBusStations();
  }

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('Konum servisi kapalı');
    }

    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        throw Exception('Konum izni reddedildi');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        'Konum izni kalıcı olarak reddedildi',
      );
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<void> loadLocation() async {
    position = await getCurrentLocation();
    double distanceBetween;

    for (var station in _busStations) {
      /*distanceBetween = Geolocator.distanceBetween(
        position!.longitude,
        position!.latitude,
        station.longtitude,
        station.latitude
      );*/

      double diffLatitude = station.latitude - position!.latitude;
      double diffLongtitude = station.longtitude - position!.longitude;

      distanceBetween = diffLatitude.abs() + diffLongtitude.abs();

      if (distanceBetween < shortestDistance) {
        setState(() {
          shortestDistance = distanceBetween;
          _nearestStation = station;
        });
      }
    }
  }

  Future<void> getBusStations() async {
    //setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.get('token');

      final response = await _busStationService.getBusStationList(token.toString());
      setState(() {
        if (response['success'] == true) {
          final Map<String, dynamic> body = response;
          final List<dynamic> jsonList = body['data'];
          _busStations = jsonList.map((json) => BustStationModel.fromJson(json)).toList();
        }
      });
      loadLocation();
    } catch (e) {
      print('Hata: $e');
    } finally {

    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Konumum"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          /*  Text(
              position == null
                  ? "Konum alınıyor"
                  : "${position!.latitude}, ${position!.longitude}",
            ),

            const SizedBox(height: 16),*/

            Text(
              position == null
                  ? "En yakın otogar"
                  : "En yakın otogar ${_nearestStation.name}",
            ),
          ],
        ),
      ),
    );
  }
}


