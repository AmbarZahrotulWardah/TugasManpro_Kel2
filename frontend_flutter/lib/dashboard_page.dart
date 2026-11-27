import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api.dart';
import 'main.dart';
import 'login_page.dart';
import 'pemasukan_page.dart';
import 'pengeluaran_page.dart';
import 'laporan_page.dart';
import 'kasbon_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Map? d;
  String nama = '';
  String? error;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> keluar() async {
    final konfirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text('Anda harus login kembali untuk mengakses data.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: maroon),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (konfirm == true) {
      final p = await SharedPreferences.getInstance();
      await p.clear();
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
      }
    }
  }

  Future<void> muat() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final p = await SharedPreferences.getInstance();
      nama = p.getString('nama') ?? '';
      final r = await Api.get('/dashboard');
      if (mounted) setState(() => d = r);
    } on AuthException catch (e) {
      // Sesi berakhir / token tidak valid -> hapus token & kembali ke login
      final p = await SharedPreferences.getInstance();
      await p.clear();
      if (mounted) {
        pesan(context, e.message);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage()));
      }
    } catch (e) {
      // Error jaringan / server mati -> JANGAN hapus token! Tampilkan error & tombol Coba Lagi
      if (mounted) {
        setState(() => error = e.toString().replaceAll('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void buka(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w)).then((_) => muat());

  Widget kotak(String t, num v) => Expanded(
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: const TextStyle(fontSize: 9, color: Colors.grey)),
            Text(rp(v), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ]),
        ),
      );

  Widget menu(String t, VoidCallback onTap, {Color warna = Colors.white, String? sub}) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t, style: const TextStyle(fontWeight: FontWeight.bold)),
                if (sub != null) Text(sub, style: const TextStyle(fontSize: 11)),
              ]),
            ),
            const Icon(Icons.chevron_right, size: 18),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (loading && d == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (error != null && d == null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 64, color: maroon),
                  const SizedBox(height: 16),
                  const Text('Gagal Memuat Data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(error!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 24),
                  tombol('COBA LAGI', muat),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: keluar,
                    icon: const Icon(Icons.logout, size: 16, color: maroon),
                    label: const Text('Keluar ke Halaman Login', style: TextStyle(color: maroon)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: muat,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Lapau Khinara', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('Halo, Kak $nama', style: const TextStyle(fontSize: 12)),
                  ],
                ),
                IconButton(
                  tooltip: 'Keluar',
                  icon: const Icon(Icons.logout, color: maroon),
                  onPressed: keluar,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(children: [
              kotak('OMZET', d!['omzet']),
              kotak('PENGELUARAN', d!['pengeluaran']),
              kotak('KASBON', d!['kasbonTotal']),
            ]),
            const SizedBox(height: 12),
            kartu(
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('UNTUNG BERSIH HARI INI', style: TextStyle(color: Colors.white70, fontSize: 10)),
                Text(rp(d!['untung']), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
                const Text('Omzet − pengeluaran • Usaha hari ini untung',
                    style: TextStyle(color: Colors.white70, fontSize: 11)),
              ]),
              warna: hijau,
            ),
            label('MAU CATAT APA?'),
            menu('CATAT PEMASUKAN', () => buka(const PemasukanPage()), warna: kuning),
            menu('CATAT PENGELUARAN', () => buka(const PengeluaranPage())),
            menu('LIHAT LAPORAN & GRAFIK', () => buka(const LaporanPage())),
            menu('Daftar Kasbon', () => buka(const KasbonPage()),
                warna: const Color(0xFFFFE3CF),
                sub: '${d!['kasbonOrang']} pelanggan • ${rp(d!['kasbonTotal'])} belum bayar'),
          ]),
        ),
      ),
    );
  }
}