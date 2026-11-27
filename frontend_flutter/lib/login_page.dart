import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api.dart';
import 'main.dart';
import 'dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final user = TextEditingController();
  final pass = TextEditingController();
  bool sembunyi = true, loading = false;

  Future<void> masuk() async {
    final username = user.text.trim();
    final password = pass.text;

    if (username.isEmpty || password.isEmpty) {
      pesan(context, 'Username dan password wajib diisi');
      return;
    }

    setState(() => loading = true);
    try {
      final d = await Api.post('/login', {'username': username, 'password': password});
      final p = await SharedPreferences.getInstance();
      await p.setString('token', d['token']);
      await p.setString('nama', d['nama']);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
    } catch (e) {
      if (mounted) {
        final err = e.toString().replaceAll('Exception: ', '').replaceAll('AuthException: ', '');
        pesan(context, err);
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(
          child: Column(children: [
            Container(
              width: double.infinity, height: 260, color: maroon,
              child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('LAPAU', style: TextStyle(color: kuning, fontSize: 12, letterSpacing: 3)),
                Text('KHINARA KHALISYA', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('Catatan keuangan, kawan usaha.', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Selamat datang kembali', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const Text('Masuk untuk mencatat usaha hari ini.', style: TextStyle(fontSize: 12)),
                label('USERNAME'),
                TextField(controller: user, decoration: const InputDecoration(suffixIcon: Icon(Icons.person_outline))),
                label('PASSWORD'),
                TextField(
                  controller: pass, obscureText: sembunyi,
                  decoration: InputDecoration(
                    suffixIcon: IconButton(
                      icon: Icon(sembunyi ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => sembunyi = !sembunyi),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                tombol(loading ? 'MEMPROSES...' : 'MASUK', loading ? () {} : masuk),
              ]),
            ),
          ]),
        ),
      );
}