import 'dart:async';
import 'package:flutter/material.dart';
import 'api.dart';
import 'main.dart';

class PengeluaranPage extends StatefulWidget {
  const PengeluaranPage({super.key});
  @override
  State<PengeluaranPage> createState() => _PengeluaranPageState();
}

class _PengeluaranPageState extends State<PengeluaranPage> {
  // Preset tombol cepat disesuaikan dengan 6 kategori dataset model
  final cepat = const [
    ['Bahan Makanan', 50000, 'Bahan Baku'],
    ['Bensin Motor', 20000, 'Transportasi'],
    ['Sabun & Pel', 15000, 'Kebersihan'],
    ['Plastik / Box', 12000, 'Perlengkapan'],
  ];

  // 6 Kategori resmi sesuai dataset model AI
  final kategoriList = const [
    'Bahan Baku',
    'Kebersihan',
    'Lain-lain',
    'Operasional',
    'Perlengkapan',
    'Transportasi',
  ];

  String kategori = 'Bahan Baku';
  final jumlah = TextEditingController();
  final keterangan = TextEditingController();

  Timer? _debounceTimer;
  bool isPredicting = false;
  String? aiNote;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    jumlah.dispose();
    keterangan.dispose();
    super.dispose();
  }

  // Dipanggil otomatis setiap user mengetik keterangan dengan debounce 800ms
  void onKeteranganChanged(String val) {
    _debounceTimer?.cancel();
    final text = val.trim();
    if (text.length < 3) {
      if (aiNote != null) setState(() => aiNote = null);
      return;
    }

    _debounceTimer = Timer(const Duration(milliseconds: 800), () {
      prediksiKategoriOtomatis(text);
    });
  }

  bool aiSuccess = false;

  Future<void> prediksiKategoriOtomatis(String text) async {
    if (!mounted) return;
    setState(() {
      isPredicting = true;
      aiNote = 'AI sedang menganalisis keterangan...';
      aiSuccess = false;
    });

    try {
      final res = await Api.post('/pengeluaran/klasifikasi', {'keterangan': text});
      if (!mounted) return;

      if (res is Map && res['kategori'] != null) {
        final hasilKategori = res['kategori'] as String;
        final conf = res['confidence'] != null ? (res['confidence'] * 100).toStringAsFixed(0) : '';

        if (kategoriList.contains(hasilKategori)) {
          setState(() {
            kategori = hasilKategori;
            aiNote = 'AI merekomendasikan: $hasilKategori ${conf.isNotEmpty ? '($conf%)' : ''}';
            aiSuccess = true;
          });
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        final msg = e.toString().replaceAll('Exception: ', '');
        if (msg.contains('503') || msg.contains('belum aktif') || msg.contains('Gagal terhubung')) {
          aiNote = 'Layanan AI (port 8000) belum aktif. Jalankan run_service.bat di folder ai_service.';
        } else {
          aiNote = 'Gagal memprediksi: $msg';
        }
        aiSuccess = false;
      });
    } finally {
      if (mounted) setState(() => isPredicting = false);
    }
  }

  Future<void> kirim({String? customKategori, num? customJumlah, String? customKet}) async {
    final k = customKategori ?? kategori;
    final j = customJumlah ?? (num.tryParse(jumlah.text) ?? 0);
    final ket = customKet ?? keterangan.text.trim();

    if (j <= 0) {
      pesan(context, 'Jumlah pengeluaran harus lebih dari 0');
      return;
    }

    try {
      await Api.post('/pengeluaran', {
        'kategori': k,
        'jumlah': j,
        'keterangan': ket,
      });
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
            children: cepat.map((c) {
              final labelTeks = c[0] as String;
              final nominal = c[1] as int;
              final kat = c[2] as String;
              return Expanded(
                child: GestureDetector(
                  onTap: () => kirim(customKategori: kat, customJumlah: nominal, customKet: labelTeks),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Column(children: [
                      Text(labelTeks, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                      const SizedBox(height: 2),
                      Text('Rp ${nominal ~/ 1000}k', style: const TextStyle(color: maroon, fontSize: 11, fontWeight: FontWeight.bold)),
                    ]),
                  ),
                ),
              );
            }).toList(),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: Text('Atau isi formulir manual dengan bantuan AI', style: TextStyle(fontSize: 12, color: Colors.grey))),
          ),
          label('KETERANGAN / DESKRIPSI (DETEKSI AI)'),
          TextField(
            controller: keterangan,
            onChanged: onKeteranganChanged,
            decoration: InputDecoration(
              hintText: 'Contoh: Beli sabun cuci piring dan spons',
              suffixIcon: isPredicting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2, color: maroon),
                      ),
                    )
                  : const Icon(Icons.auto_awesome, color: maroon, size: 20),
            ),
          ),
          if (aiNote != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 2),
              child: Row(
                children: [
                  Icon(
                    aiSuccess ? Icons.tips_and_updates : Icons.cloud_off,
                    size: 14,
                    color: aiSuccess ? const Color(0xFFC77700) : Colors.blueGrey,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      aiNote!,
                      style: TextStyle(
                        fontSize: 11,
                        color: aiSuccess ? const Color(0xFFC77700) : Colors.blueGrey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          label('JUMLAH (RP)'),
          TextField(
            controller: jumlah,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(prefixText: 'Rp '),
          ),
          label('KATEGORI PENGELUARAN (BISA DIUBAH MANUAL)'),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: kategoriList.map((k) {
                final aktif = kategori == k;
                return ListTile(
                  dense: true,
                  title: Text(k, style: TextStyle(fontWeight: aktif ? FontWeight.bold : FontWeight.normal)),
                  tileColor: aktif ? const Color(0xFFFFF0B3) : null,
                  trailing: aktif ? const Icon(Icons.check_circle, color: maroon) : null,
                  onTap: () => setState(() => kategori = k),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          tombol('SIMPAN PENGELUARAN', () => kirim()),
        ]),
      );
}