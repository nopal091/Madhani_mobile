import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:madhani_mobile/config.dart';

class ApiService {
  static final String baseUrl = AppConfig.baseUrl;

  static Future<dynamic> getData(String endpoint) async {
    final response = await http.get(Uri.parse('$baseUrl/$endpoint'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal memuat data: ${response.statusCode}');
    }
  }

  static Future<dynamic> postData(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal kirim data: ${response.statusCode}');
    }
  }

  // 🔹 Fungsi GET dengan parameter (query string)
  static Future<dynamic> fetchData(String endpoint) async {
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal mengambil data: ${response.statusCode}');
    }
  }

  // 🔥 Tambahkan ini khusus untuk ambil data dengan parameter (misalnya untuk mir)
  static Future<dynamic> fetchWithBody(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Gagal mengambil data: ${response.statusCode}');
    }
  }

  Future<List<Map<String, dynamic>>> getPertanyaanByKategori(
    int idKategori,
  ) async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/pertanyaan/$idKategori'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == true && data['data'] is List) {
        return List<Map<String, dynamic>>.from(data['data']);
      }
    }
    throw Exception('Gagal mengambil pertanyaan');
  }
}
