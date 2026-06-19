import 'dart:io';

import 'package:demo_app/models/bust_station_model.dart';
import 'package:demo_app/models/save_trip_model.dart';
import 'package:demo_app/models/ticket_response_model.dart';
import 'package:demo_app/services/auth_service.dart';
import 'package:demo_app/services/bus_station_service.dart';
import 'package:demo_app/services/ticket_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_register_model.dart';
import '../models/user_type_model.dart';
import '../services/document_service.dart';

class MyTicketPage extends StatefulWidget {
  const MyTicketPage({Key? key}) : super(key: key);

  @override
  State<MyTicketPage> createState() => _MyTicketPageState();
}

class _MyTicketPageState extends State<MyTicketPage> {
  final _formKey = GlobalKey<FormState>();
  final _departureCityController = TextEditingController();
  final _arrivalCityController = TextEditingController();
  final _priceController = TextEditingController();
  final _seatCountController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  final TicketService _ticketService = TicketService();
  final DocumentService _documentService = DocumentService();
  int? _selectedDepartureBusStationId;
  int? _selectedArrivalBusStationId;
  int? _selectedUserType;
  List<BustStationModel> _busStations = [];
  List<TicketResponseModel> _tickets = [];
  DateTime? departureDateTime;
  DateTime? arrivalDateTime;
  String _token = "";
  File? file;

  @override
  void initState() {
    super.initState(); // her zaman ilk satırda olmalı
    getMyTickets();
  }

  Future<void> getMyTickets() async {
    //setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.get('token');
      setState(() => {
        _token = token.toString()
      });

      final response = await _ticketService.getTicketList(token.toString());
      setState(() {
        if (response['success'] == true) {
          final Map<String, dynamic> body = response;
          final List<dynamic> jsonList = body['data'];
          _tickets = jsonList.map((json) => TicketResponseModel.fromJson(json)).toList();
        }
      });
    } catch (e) {
      print('Hata: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> loadPdf(int ticketId) async {

    final pdfFile = await _documentService.downloadPdf(_token, ticketId);

    print(pdfFile);
    
    setState(() {
      file = pdfFile;
    });
  }

  @override
  void dispose() {
    _departureCityController.dispose();
    _arrivalCityController.dispose();
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Biletlerim"),
      ),
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : file == null ? ListView.builder(
        itemCount: _tickets.length,
        itemBuilder: (context, index) {
          final ticket = _tickets[index];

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
                      ticket.departureBusStationName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Center(
                      child: Icon(Icons.arrow_downward),
                    ),
                    Text(
                      ticket.arrivalBusStationName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                  const SizedBox(height: 10),

                  Text(
                    "${ticket.departureDateTime} ➜ ${ticket.arrivalDateTime}",
                  ),

                  const Divider(),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${ticket.price} ₺",
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () =>  loadPdf(ticket.id),
                        child: const Text('Bilet Görüntüle'),
                      )
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ) :
      PDFView(filePath: file!.path),
    );
  }
}


class PdfScreen extends StatelessWidget {
  final String filePath;

  const PdfScreen({super.key, required this.filePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("PDF")),
      body: PDFView(
        filePath: filePath,
      ),
    );
  }
}
