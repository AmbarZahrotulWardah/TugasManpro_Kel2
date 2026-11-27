import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Emulator Android: 10.0.2.2 | HP asli: ganti dengan IP laptop, mis. 192.168.1.5
const baseUrl = 'http://localhost:4000/api';

String rp(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${n < 0 ? '-' : ''}Rp $b';
}

class AuthException implements Exception {
  final String message;
  AuthException([this.message = 'Sesi telah berakhir, silakan login kembali']);
  @override
  String toString() => message;
}

class Api {
  static Future<Map<String, String>> _h() async {
    final p = await SharedPreferences.getInstance();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${p.getString('token') ?? ''}',
    };
  }

  static dynamic _cek(http.Response r) {
    dynamic body;
    try {
      body = jsonDecode(r.body);
    } catch (_) {
      if (r.statusCode == 401) throw AuthException();
      throw Exception('Server mengembalikan respon tidak valid (${r.statusCode})');
    }

    if (r.statusCode == 401) {
      throw AuthException(body is Map && body['message'] != null ? body['message'] : 'Belum login');
    }
    if (r.statusCode >= 400) {
      throw Exception(body is Map && body['message'] != null ? body['message'] : 'Terjadi kesalahan (${r.statusCode})');
    }
    return body;
  }

  static Future<dynamic> get(String path) async {
    try {
      return _cek(await http.get(Uri.parse('$baseUrl$path'), headers: await _h()));
    } on AuthException {
      rethrow;
    } catch (e) {
      if (e.toString().contains('Failed to parse URL') || e.toString().contains('ClientException')) {
        throw Exception('Gagal terhubung ke server backend di $baseUrl. Pastikan server sudah dijalankan.');
      }
      rethrow;
    }
  }

  static Future<dynamic> post(String path, Map body) async {
    try {
      return _cek(await http.post(
        Uri.parse('$baseUrl$path'),
        headers: await _h(),
        body: jsonEncode(body),
      ));
    } on AuthException {
      rethrow;
    } catch (e) {
      if (e.toString().contains('Failed to parse URL') || e.toString().contains('ClientException')) {
        throw Exception('Gagal terhubung ke server backend di $baseUrl. Pastikan server sudah dijalankan.');
      }
      rethrow;
    }
  }

  static Future<dynamic> patch(String path) async {
    try {
      return _cek(await http.patch(Uri.parse('$baseUrl$path'), headers: await _h()));
    } on AuthException {
      rethrow;
    } catch (e) {
      if (e.toString().contains('Failed to parse URL') || e.toString().contains('ClientException')) {
        throw Exception('Gagal terhubung ke server backend di $baseUrl. Pastikan server sudah dijalankan.');
      }
      rethrow;
    }
  }

  static Future<dynamic> postFoto(String path, Map<String, String> fields, String? fotoPath) async {
    try {
      final req = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));
      req.headers.addAll(await _h());
      req.headers.remove('Content-Type');
      req.fields.addAll(fields);
      if (fotoPath != null) req.files.add(await http.MultipartFile.fromPath('foto', fotoPath));
      return _cek(await http.Response.fromStream(await req.send()));
    } on AuthException {
      rethrow;
    } catch (e) {
      if (e.toString().contains('Failed to parse URL') || e.toString().contains('ClientException')) {
        throw Exception('Gagal terhubung ke server backend di $baseUrl. Pastikan server sudah dijalankan.');
      }
      rethrow;
    }
  }
}