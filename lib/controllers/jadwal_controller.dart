import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/jadwal.dart';

class JadwalService {
  // Emulator Android Studio: 10.0.2.2 = localhost komputer.
  // Server Laravel harus jalan: php artisan serve (port 8000)
  final String baseUrl = 'http://10.0.2.2:8000/api/jadwal';

  final Map<String, String> _headers = {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
  };

  Future<List<Jadwal>> getJadwal() async {
    final response = await http
        .get(Uri.parse(baseUrl), headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      List jsonResponse = json.decode(response.body);
      return jsonResponse.map((data) => Jadwal.fromJson(data)).toList();
    } else {
      throw Exception('Status ${response.statusCode}: ${response.body}');
    }
  }

  Future<Jadwal> createJadwal(Jadwal jadwal) async {
    final response = await http
        .post(
          Uri.parse(baseUrl),
          headers: _headers,
          body: json.encode(jadwal.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 201) {
      return Jadwal.fromJson(json.decode(response.body));
    } else {
      throw Exception('Status ${response.statusCode}: ${response.body}');
    }
  }

  Future<Jadwal> updateJadwal(int id, Jadwal jadwal) async {
    final response = await http
        .put(
          Uri.parse('$baseUrl/$id'),
          headers: _headers,
          body: json.encode(jadwal.toJson()),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return Jadwal.fromJson(json.decode(response.body));
    } else {
      throw Exception('Status ${response.statusCode}: ${response.body}');
    }
  }

  Future<void> deleteJadwal(int id) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/$id'),
            headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 204) {
      throw Exception('Status ${response.statusCode}: ${response.body}');
    }
  }
}