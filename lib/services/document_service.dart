import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class DocumentService {
  final String baseUrl = 'http://10.0.2.2:5000/api';

  Future<File> downloadPdf(String token, int ticketId) async {

    final response = await http.get(
      Uri.parse('$baseUrl/document/ticket/$ticketId'),
      headers: {"Authorization": "Bearer $token"},
    );

    final dir = await getTemporaryDirectory();
    final file = File("${dir.path}/ticket.pdf");

    await file.writeAsBytes(response.bodyBytes);

    return file;
  }
}