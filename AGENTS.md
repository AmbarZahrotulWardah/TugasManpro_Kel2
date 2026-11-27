# AGENTS.md — Aturan Proyek Lapau Khinara

> File ini WAJIB dibaca oleh semua agent/AI assistant sebelum melakukan perubahan apapun pada repositori ini. Aturan di file ini bersifat **mengikat** dan tidak boleh dilanggar tanpa persetujuan eksplisit dari owner.

---

## 1. Arsitektur & Struktur Folder

### 1.1 Monorepo Structure

```
TugasManpro_Kel2/
├── backend/              ← Node.js (Express + SQLite) REST API
│   ├── server.js         ← Semua route API
│   ├── db.js             ← Database schema & seed
│   └── uploads/          ← File upload storage
└── frontend_flutter/     ← Flutter mobile application
    └── lib/              ← Semua source code Dart
```

### 1.2 Konvensi Folder Flutter (lib/)

Proyek ini saat ini menggunakan **flat structure** (semua file di root `lib/`). Konvensi yang WAJIB diikuti:

- **Semua file halaman** menggunakan suffix `_page.dart` (contoh: `kasbon_page.dart`)
- **API layer** terpusat di `api.dart` — semua HTTP call WAJIB melewati class `Api`
- **Reusable widgets** didefinisikan di `main.dart` sebagai top-level functions
- **Palet warna** didefinisikan sebagai top-level constants di `main.dart`

### 1.3 State Management

**Pattern yang dipakai**: `setState()` murni. DILARANG menambahkan state management library baru (Provider, BLoC, Riverpod, GetX, dll.) tanpa persetujuan eksplisit dari owner.

### 1.4 Navigasi

**Pattern yang dipakai**: `Navigator.push()` / `Navigator.pushReplacement()` imperatif dengan `MaterialPageRoute`. Patuhi pola ini untuk konsistensi.

---

## 2. Design System & UI Rules

### 2.1 Palet Warna (WAJIB Digunakan)

```dart
const kuning = Color(0xFFFFD600);  // Tombol utama, highlight
const maroon = Color(0xFF8B1A10);  // Aksen, label, angka penting
const hijau  = Color(0xFF245B3E);  // Kartu sukses, tombol konfirmasi
const krem   = Color(0xFFFFF6DD);  // Background scaffold
```

**DILARANG** menambahkan warna baru secara ad-hoc di file individual. Jika butuh warna baru, tambahkan sebagai constant di `main.dart` dan dokumentasikan di sini.

### 2.2 Reusable Widgets (WAJIB Digunakan Ulang)

| Widget | Import | Kegunaan |
|--------|--------|----------|
| `label(String t)` | `main.dart` | Label section (uppercase, maroon, kecil) |
| `tombol(String t, VoidCallback onTap, {Color warna, Color teks})` | `main.dart` | Tombol full-width, rounded 12 |
| `kartu(Widget child, {Color warna})` | `main.dart` | Card container rounded 14 |
| `pesan(BuildContext c, String t)` | `main.dart` | SnackBar notifikasi |
| `rp(num n)` | `api.dart` | Format angka ke "Rp 50.000" |

**DILARANG** membuat widget duplikat yang fungsinya sama dengan widget di atas. Gunakan yang sudah ada.

### 2.3 Input Field Style

Semua `TextField` mengikuti `InputDecorationTheme` dari `ThemeData`:
- `filled: true`, `fillColor: Colors.white`
- `borderRadius: 12`, `borderSide: none`
- Font size untuk input nominal: `22`, `fontWeight: bold`

### 2.4 Konvensi Bahasa UI

Semua teks UI menggunakan **Bahasa Indonesia**. Label section menggunakan UPPERCASE (contoh: `'JENIS PEMASUKAN'`, `'JUMLAH (RP)'`).

---

## 3. Aturan Dependensi

### 3.1 Larangan Penambahan Library

**DILARANG** menambahkan library/package baru di `pubspec.yaml` atau `package.json` tanpa:
1. Persetujuan eksplisit dari owner
2. Justifikasi teknis mengapa library existing tidak mencukupi
3. Pengecekan kompatibilitas versi dengan SDK constraint (`sdk: ^3.7.2`)

### 3.2 Package yang Sudah Ter-install

**Flutter**: `http`, `shared_preferences`, `image_picker`, `cupertino_icons`  
**Backend**: `express`, `cors`, `jsonwebtoken`, `bcryptjs`, `multer`, `exceljs`, `better-sqlite3`

---

## 4. Alur Kerja & Skill Superpowers

### 4.1 Skill yang WAJIB Digunakan

| Skill | Kapan Digunakan |
|-------|-----------------|
| `superpowers:brainstorming` | Sebelum memulai fitur baru atau modul baru |
| `superpowers:writing-plans` | Setelah brainstorming disetujui, sebelum coding |
| `superpowers:systematic-debugging` | Saat menemukan bug atau behavior tak terduga |
| `superpowers:verification-before-completion` | Sebelum mengklaim pekerjaan selesai |

### 4.2 Pengecualian TDD

Untuk menjaga **kecepatan delivery**, aturan TDD disesuaikan:

**WAJIB dibuatkan unit test**:
- Logika bisnis (kalkulasi keuangan, format mata uang)
- Parsing model API / JSON deserialization
- Autentikasi & token management
- Fungsi utilitas (`rp()`, validasi input)

**TIDAK WAJIB dibuatkan test** (kecuali diminta owner):
- Widget UI kecil / layout tweaks
- Halaman form sederhana yang hanya memanggil API
- Perubahan kosmetik (warna, padding, margin)

### 4.3 Commit Convention

Gunakan format commit yang jelas:
```
feat: [modul] deskripsi singkat
fix: [modul] deskripsi perbaikan
refactor: [modul] deskripsi refactoring
```

Contoh: `feat: [kasbon] tambah fitur edit kasbon`

---

## 5. Konfigurasi Penting

### 5.1 Base URL API

File: `frontend_flutter/lib/api.dart`, line 6  
Saat ini: `const baseUrl = 'http://localhost:4000/api'`

Sesuaikan berdasarkan target:
- **Emulator Android**: `http://10.0.2.2:4000/api`
- **Device fisik**: `http://<IP_LAN_LAPTOP>:4000/api`
- **Production**: URL server production

### 5.2 Backend

Jalankan sebelum Flutter app:
```bash
cd backend
npm install
node server.js  # Port 4000
```

### 5.3 Default Login

- Username: `mita`
- Password: `rahasia123`

---

## 6. Larangan Keras

1. ❌ **JANGAN** push kredensial, API key, atau secret ke repository
2. ❌ **JANGAN** mengubah schema database tanpa migrasi yang terdokumentasi
3. ❌ **JANGAN** menghapus reusable widgets yang sudah ada di `main.dart`
4. ❌ **JANGAN** mengganti palet warna tanpa persetujuan owner
5. ❌ **JANGAN** menambah dependency baru tanpa persetujuan owner
6. ❌ **JANGAN** mengubah `ApplicationId` Android tanpa persetujuan owner
