import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard_page.dart';
import 'login_page.dart';

const kuning = Color(0xFFFFD600);
const maroon = Color(0xFF8B1A10);
const hijau = Color(0xFF245B3E);
const krem = Color(0xFFFFF6DD);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final p = await SharedPreferences.getInstance();
  runApp(MyApp(sudahLogin: p.getString('token') != null));
}

class MyApp extends StatelessWidget {
  final bool sudahLogin;
  const MyApp({super.key, this.sudahLogin = false});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Lapau Khinara',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: krem,
          colorScheme: ColorScheme.fromSeed(seedColor: maroon),
          appBarTheme: const AppBarTheme(backgroundColor: krem, elevation: 0, foregroundColor: Color(0xFF3B1A12)),
          inputDecorationTheme: InputDecorationTheme(
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        home: sudahLogin ? const DashboardPage() : const LoginPage(),
      );
}

// ---------- Widget bantu dipakai semua halaman ----------
Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: maroon, letterSpacing: .5)),
    );

Widget tombol(String t, VoidCallback onTap, {Color warna = kuning, Color teks = Colors.black}) => SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
            backgroundColor: warna, foregroundColor: teks, elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );

Widget kartu(Widget child, {Color warna = Colors.white}) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(14)),
      child: child,
    );

void pesan(BuildContext c, String t) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));