import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_flutter/api.dart';
import 'package:frontend_flutter/main.dart';

void main() {
  group('Unit Test - Fungsi Format Rupiah', () {
    test('Format angka positif normal', () {
      expect(rp(50000), 'Rp 50.000');
      expect(rp(1000000), 'Rp 1.000.000');
      expect(rp(500), 'Rp 500');
    });

    test('Format angka 0 dan negatif', () {
      expect(rp(0), 'Rp 0');
      expect(rp(-25000), '-Rp 25.000');
    });
  });

  group('Unit Test - AuthException', () {
    test('Default message', () {
      final e = AuthException();
      expect(e.toString(), 'Sesi telah berakhir, silakan login kembali');
    });

    test('Custom message', () {
      final e = AuthException('Username atau password salah');
      expect(e.toString(), 'Username atau password salah');
    });
  });

  group('Smoke Test - Aplikasi Awal', () {
    testWidgets('Menampilkan halaman login saat belum login', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp(sudahLogin: false));
      await tester.pumpAndSettle();

      expect(find.text('KHINARA KHALISYA'), findsOneWidget);
      expect(find.text('Selamat datang kembali'), findsOneWidget);
      expect(find.text('MASUK'), findsOneWidget);
    });
  });
}
