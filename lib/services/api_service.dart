import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/mahasiswa.dart';

class ApiServices {
  static const String baseUrl = 'https://api.atmaluhur.ac.id/pmp/mahasiswa';

  // GET DATA
  static Future<List<Mahasiswa>> getMahasiswa() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      print('GET STATUS: $response.statusCode}');

      print('GET BODY: $response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        return data.map((e) => Mahasiswa.fromJson(e)).toList();
      }

      throw Exception('GET gagal: ${response.statusCode}');
    } catch (e) {
      print('GET ERROR: $e');
      throw Exception(e.toString());
    }
  }

  static Future<bool> tambahMahasiswa({
    required String nim,
    required String nama,
  }) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nim': nim, 'nama': nama}),
      );

      // print('POST STATUS: ${response.statusCode}');

      // print('POST BODY: ${response.body}');

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      // print('POST ERROR: $e');
      return false;
    }
  }

  // UPDATE DATA
  static Future<bool> updateMahasiswa({
    required int id,
    required String nim,
    required String nama,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nim': nim, 'nama': nama}),
      );

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      return false;
    }
  }

  // DELETE DATA
  static Future<bool> deleteMahasiswa(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      return false;
    }
  }
}
