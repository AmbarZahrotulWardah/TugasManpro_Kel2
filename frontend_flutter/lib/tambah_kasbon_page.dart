import 'package:flutter/material.dart';
import 'api.dart';
import 'main.dart';

class TambahKasbonPage extends StatefulWidget {
  const TambahKasbonPage({super.key});
  @override
  State<TambahKasbonPage> createState() => _TambahKasbonPageState();
}

class _TambahKasbonPageState extends State<TambahKasbonPage> {
  final nama = TextEditingController();
  final jumlah = TextEditingController();
  final catatan = TextEditingController();
  DateTime tgl = DateTime.now();

  String get tglStr => tgl.toIso8601String().substring(0, 10);

  Future<void> pilihTanggal() async {
    final p = await showDatePicker(
        context: context, initialDate: tgl, firstDate: DateTime(2020), lastDate: DateTime.now());
    if (p != null) setState(() => tgl = p);
  }

  Future<void> simpan() async {
    try {
      await Api.post('/kasbon', {
        'nama': nama.text,
        'jumlah': num.tryParse(jumlah.text) ?? 0,
        'tanggal': tglStr,
        'catatan': catatan.text,
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) pesan(context, e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tambah Kasbon')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Text('Catat pelanggan dan jumlah yang belum dibayar agar tidak terlupa.', style: TextStyle(fontSize: 12)),
          label('NAMA PELANGGAN'),
          TextField(controller: nama, decoration: const InputDecoration(suffixIcon: Icon(Icons.person_outline))),
          label('JUMLAH KASBON (RP)'),
          TextField(
            controller: jumlah, keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(prefixText: 'Rp '),
          ),
          label('TANGGAL KASBON'),
          GestureDetector(
            onTap: pilihTanggal,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [Expanded(child: Text(tglStr)), const Icon(Icons.calendar_today, size: 18)]),
            ),
          ),
          label('CATATAN (Opsional)'),
          TextField(controller: catatan, maxLines: 4),
          const SizedBox(height: 20),
          tombol('SIMPAN KASBON', simpan),
        ]),
      );
}