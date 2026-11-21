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

class Api {
  static Future<Map<String, String>> _h() async {
    final p = await SharedPreferences.getInstance();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${p.getString('token') ?? ''}',
    };
  }

  static dynamic _cek(http.Response r) {
    final body = jsonDecode(r.body);
    if (r.statusCode >= 400) throw Exception(body['message'] ?? 'Terjadi kesalahan');
    return body;
  }

  static Future<dynamic> get(String path) async =>
      _cek(await http.get(Uri.parse('$baseUrl$path'), headers: await _h()));

  static Future<dynamic> post(String path, Map body) async => _cek(await http.post(
      Uri.parse('$baseUrl$path'), headers: await _h(), body: jsonEncode(body)));

  static Future<dynamic> patch(String path) async =>
      _cek(await http.patch(Uri.parse('$baseUrl$path'), headers: await _h()));

  static Future<dynamic> postFoto(String path, Map<String, String> fields, String? fotoPath) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl$path'));
    req.headers.addAll(await _h());
    req.headers.remove('Content-Type');
    req.fields.addAll(fields);
    if (fotoPath != null) req.files.add(await http.MultipartFile.fromPath('foto', fotoPath));
    return _cek(await http.Response.fromStream(await req.send()));
  }
}