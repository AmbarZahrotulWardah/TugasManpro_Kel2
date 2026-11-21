import 'package:flutter/material.dart';
import 'api.dart';
import 'main.dart';

class LaporanPage extends StatefulWidget {
  const LaporanPage({super.key});
  @override
  State<LaporanPage> createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  Map? d;
  static const hariNama = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  @override
  void initState() {
    super.initState();
    Api.get('/laporan').then((r) => setState(() => d = r));
  }

  @override
  Widget build(BuildContext context) {
    if (d == null) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    final List harian = d!['harian'];
    final maks = harian.map<num>((h) => h['total']).fold<num>(1, (a, b) => b > a ? b : a);

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan & Grafik')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        kartu(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('GRAFIK OMZET 7 HARI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: maroon)),
          Text(rp(d!['total7Hari']), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(harian.length, (i) {
                final h = harian[i];
                final tinggi = (h['total'] / maks) * 110;
                final hari = hariNama[DateTime.parse(h['tanggal']).weekday - 1];
                return Expanded(
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Text('${(h['total'] / 1000).round()}k', style: const TextStyle(fontSize: 9)),
                    const SizedBox(height: 2),
                    Container(
                      height: tinggi < 3 ? 3 : tinggi.toDouble(),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == harian.length - 1 ? kuning : const Color(0xFFB5524A),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(hari, style: const TextStyle(fontSize: 10)),
                  ]),
                );
              }),
            ),
          ),
        ])),
        kartu(
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('PREDIKSI AI:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: maroon)),
            const Text('Omzet minggu depan:'),
            Text(rp(d!['prediksiMingguDepan']), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: maroon)),
            const Text('Perkiraan berdasarkan riwayat penjualan 3 bulan terakhir.', style: TextStyle(fontSize: 11)),
          ]),
          warna: const Color(0xFFFFF0B3),
        ),
      ]),
    );
  }
}