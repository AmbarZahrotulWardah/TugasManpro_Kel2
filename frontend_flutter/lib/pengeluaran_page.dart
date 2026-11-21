import 'package:flutter/material.dart';
import 'api.dart';
import 'main.dart';

class PengeluaranPage extends StatefulWidget {
  const PengeluaranPage({super.key});
  @override
  State<PengeluaranPage> createState() => _PengeluaranPageState();
}

class _PengeluaranPageState extends State<PengeluaranPage> {
  final cepat = const [['Gas', 25000], ['Air', 6000], ['Minum', 5000], ['Bahan', 50000]];
  final kategoriList = const ['Bahan Baku', 'Gas', 'Air', 'Listrik', 'Gaji Karyawan'];
  String kategori = 'Gas';
  final jumlah = TextEditingController();

  Future<void> kirim(String k, num j) async {
    try {
      await Api.post('/pengeluaran', {'kategori': k, 'jumlah': j});
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) pesan(context, e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Catat Pengeluaran')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          label('TOMBOL CEPAT (1-KLIK)'),
          Row(
            children: cepat.map((c) => Expanded(
                  child: GestureDetector(
                    onTap: () => kirim(c[0] as String, c[1] as num),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: Column(children: [
                        Text(c[0] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Text('Rp ${(c[1] as int) ~/ 1000}k', style: const TextStyle(color: maroon, fontSize: 11)),
                      ]),
                    ),
                  ),
                )).toList(),
          ),
          const Padding(padding: EdgeInsets.all(12), child: Center(child: Text('Atau isi manual', style: TextStyle(fontSize: 12)))),
          label('JUMLAH (RP)'),
          TextField(
            controller: jumlah, keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(prefixText: 'Rp '),
          ),
          label('KATEGORI PENGELUARAN'),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: kategoriList.map((k) => ListTile(
                    title: Text(k),
                    tileColor: kategori == k ? const Color(0xFFFFF0B3) : null,
                    trailing: kategori == k ? const Icon(Icons.check, color: maroon) : null,
                    onTap: () => setState(() => kategori = k),
                  )).toList(),
            ),
          ),
          const SizedBox(height: 20),
          tombol('SIMPAN PENGELUARAN', () => kirim(kategori, num.tryParse(jumlah.text) ?? 0)),
        ]),
      );
}