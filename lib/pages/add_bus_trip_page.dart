import 'package:demo_app/models/bust_station_model.dart';
import 'package:demo_app/models/save_trip_model.dart';
import 'package:demo_app/services/auth_service.dart';
import 'package:demo_app/services/bus_station_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_register_model.dart';
import '../models/user_type_model.dart';

class AddBusTripPage extends StatefulWidget {
  const AddBusTripPage({Key? key}) : super(key: key);

  @override
  State<AddBusTripPage> createState() => _AddBusTripPageState();
}

class _AddBusTripPageState extends State<AddBusTripPage> {
  final _formKey = GlobalKey<FormState>();
  final _departureCityController = TextEditingController();
  final _arrivalCityController = TextEditingController();
  final _priceController = TextEditingController();
  final _seatCountController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  final BusStationService _busStationService = BusStationService();
  int? _selectedDepartureBusStationId;
  int? _selectedArrivalBusStationId;
  int? _selectedUserType;
  List<BustStationModel> _busStations = [];
  DateTime? departureDateTime;
  DateTime? arrivalDateTime;

  @override
  void initState() {
    super.initState(); // her zaman ilk satırda olmalı

    getBusStations();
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
    } catch (e) {
      print('Hata: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _departureCityController.dispose();
    _arrivalCityController.dispose();
    super.dispose();
  }

  Future<void> _saveTrip() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedArrivalBusStationId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Varış Otogarı Seçiniz!')),
        );
        return;
      }
      if (_selectedDepartureBusStationId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kalkış Otogarı Seçiniz!')),
        );
        return;
      }
      if (arrivalDateTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Varış Saati Seçiniz!')),
        );
        return;
      }
      if (departureDateTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ayrılış Saati Seçiniz!')),
        );
        return;
      }
      setState(() => _isLoading = true);
      try {
        // API çağrısı
        final request = SaveTripModel(
            departureCity: _selectedDepartureBusStationId!.toInt(),
            arrivalCity: _selectedArrivalBusStationId!.toInt(),
            departureDateTime: departureDateTime!.toIso8601String(),
            arrivalDateTime: arrivalDateTime!.toIso8601String(),
            price: double.parse(_priceController.text),
            seatCount: _seatCountController.text
        );

        final prefs = await SharedPreferences.getInstance();
        final token = prefs.get('token');

        final response = await _busStationService.saveTrip(request, token.toString());
        //final SharedPreferences prefs = await SharedPreferences.getInstance();
        //await prefs.setString('token', token);


        //await Future.delayed(const Duration(seconds: 2)); // simülasyon

        if (response['success'] == false) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Hata: ${response['errorMessage']}')),
          );
          return;
        }

        // Başarılıysa yönlendir
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sefer Kayıt Etme İşlemi Başarılıdır.')),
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
  }

  void _goToLoginPage() async {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sefer Ekle"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButton<int>(
                  value: _selectedDepartureBusStationId,
                  hint: Text('Kalkış Otogarı Seçiniz'),
                  items: _busStations.map((BustStationModel item) {
                    return DropdownMenuItem<int>(
                      value: item.id,
                      child: Text(item.name),
                    );
                  }).toList(),
                  onChanged: (int? newValue) {
                    setState(() {
                      _selectedDepartureBusStationId = newValue;
                    });
                  }
              )
              /*TextFormField(
                controller: _departureCityController,
                decoration: const InputDecoration(
                  labelText: "Kalkış Şehri",
                ),
              )*/,

              const SizedBox(height: 16),
              DropdownButton<int>(
                  value: _selectedArrivalBusStationId,
                  hint: Text('Varış Otogarı Seçiniz'),
                  items: _busStations.map((BustStationModel item) {
                    return DropdownMenuItem<int>(
                      value: item.id,
                      child: Text(item.name),
                    );
                  }).toList(),
                  onChanged: (int? newValue) {
                    setState(() {
                      _selectedArrivalBusStationId = newValue;
                    });
                  }
              ),
              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: selectDepartureDateTime,
                child: Text(
                  departureDateTime == null
                      ? "Kalkış Tarihi/Saati Seç"
                      : departureDateTime.toString(),
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: selectArrivalDateTime,
                child: Text(
                  arrivalDateTime == null
                      ? "Varış Tarihi/Saati Seç"
                      : arrivalDateTime.toString(),
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Fiyat",
                ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                    return 'Fiyat boş olamaz';
                    }
                    return null;
                  }
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _seatCountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Toplam Koltuk Sayısı",
                ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                    return 'Koltuk Sayısı boş olamaz';
                    }
                    return null;
                  }
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: _saveTrip,
                child: const Text("Kaydet"),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<void> selectDepartureDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
      initialDate: DateTime.now(),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null) return;

    setState(() {
      departureDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> selectArrivalDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
      initialDate: DateTime.now(),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time == null) return;

    setState(() {
      arrivalDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void saveTrip() {
    if (!_formKey.currentState!.validate()) return;

    final request = {
      "departureCity": _selectedDepartureBusStationId,
      "arrivalCity": _selectedArrivalBusStationId,
      "departureDateTime": departureDateTime?.toIso8601String(),
      "arrivalDateTime": arrivalDateTime?.toIso8601String(),
      "price": double.parse(_priceController.text),
      "seatCount": _seatCountController.text,
    };

    print(request);
  }
}