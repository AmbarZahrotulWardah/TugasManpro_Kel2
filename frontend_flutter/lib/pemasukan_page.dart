import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'api.dart';
import 'main.dart';

class PemasukanPage extends StatefulWidget {
  const PemasukanPage({super.key});
  @override
  State<PemasukanPage> createState() => _PemasukanPageState();
}

class _PemasukanPageState extends State<PemasukanPage> {
  String jenis = 'Makanan';
  final jumlah = TextEditingController();
  XFile? foto;

  Future<void> ambil(ImageSource s) async {
    final f = await ImagePicker().pickImage(source: s, imageQuality: 70);
    if (f != null) setState(() => foto = f);
  }

  Future<void> simpan() async {
    try {
      await Api.postFoto('/pemasukan', {'jenis': jenis, 'jumlah': jumlah.text}, foto?.path);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) pesan(context, e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Catat Pemasukan')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          label('JENIS PEMASUKAN'),
          Row(
            children: ['Makanan', 'Minuman', 'Snack'].map((j) {
              final aktif = jenis == j;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => jenis = j),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 22),
                    decoration: BoxDecoration(
                      color: aktif ? const Color(0xFFFFF0B3) : Colors.white,
                      border: Border.all(color: aktif ? maroon : Colors.transparent, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: Text(j.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                  ),
                ),
              );
            }).toList(),
          ),
          label('JUMLAH (RP)'),
          TextField(
            controller: jumlah, keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(prefixText: 'Rp '),
          ),
          label('FOTO NOTA (Opsional)'),
          if (foto != null) Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('Foto dipilih: ${foto!.name}', style: const TextStyle(fontSize: 12)),
          ),
          Row(children: [
            Expanded(child: OutlinedButton.icon(
                onPressed: () => ambil(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text('Ambil Foto'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(
                onPressed: () => ambil(ImageSource.gallery), icon: const Icon(Icons.upload), label: const Text('Upload'))),
          ]),
          const SizedBox(height: 24),
          tombol('SIMPAN PEMASUKAN', simpan),
        ]),
      );
}