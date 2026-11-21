import 'package:flutter/material.dart';
import 'api.dart';
import 'main.dart';
import 'tambah_kasbon_page.dart';

class KasbonPage extends StatefulWidget {
  const KasbonPage({super.key});
  @override
  State<KasbonPage> createState() => _KasbonPageState();
}

class _KasbonPageState extends State<KasbonPage> {
  Map? d;

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    final r = await Api.get('/kasbon');
    if (mounted) setState(() => d = r);
  }

  Future<void> lunas(int id) async {
    await Api.patch('/kasbon/$id/lunas');
    muat();
  }

  @override
  Widget build(BuildContext context) {
    if (d == null) return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    final List list = d!['list'];
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Kasbon')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        kartu(
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Total Belum Bayar:', style: TextStyle(fontSize: 12)),
            Text(rp(d!['total']), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: maroon)),
            Text('${list.length} pelanggan • Belum lunas', style: const TextStyle(fontSize: 11)),
          ]),
          warna: const Color(0xFFFFE3CF),
        ),
        tombol('+ TAMBAH KASBON BARU', () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahKasbonPage())).then((_) => muat());
        }),
        label('KASBON AKTIF'),
        ...list.map((k) => kartu(Column(children: [
              Row(children: [
                CircleAvatar(backgroundColor: const Color(0xFFFFE3CF), child: Text(k['nama'][0].toUpperCase())),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(k['nama'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(k['tanggal'] ?? '', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ]),
                ),
                Text(rp(k['jumlah']), style: const TextStyle(fontWeight: FontWeight.bold, color: maroon, fontSize: 16)),
              ]),
              const SizedBox(height: 10),
              tombol('✓ LUNAS', () => lunas(k['id']), warna: hijau, teks: Colors.white),
            ]))),
        const Center(child: Text('Tekan LUNAS setelah pembayaran diterima.', style: TextStyle(fontSize: 11))),
      ]),
    );
  }
}