import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasharian/main.dart';
import 'package:kasharian/models/app_data.dart';
import 'package:kasharian/screens/catat_utang_screen.dart';
import 'package:kasharian/screens/form_dompet_screen.dart';
import 'package:kasharian/screens/tambah_transaksi_screen.dart';
import 'package:kasharian/widgets/halaman_bagi_teman.dart';
import 'package:kasharian/widgets/halaman_impian_baru.dart';
import 'package:kasharian/widgets/halaman_input_nominal.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> _buka(WidgetTester tester, Widget halaman) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => halaman),
          ),
          child: const Text('buka'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('buka'));
  await tester.pumpAndSettle();
}

Future<void> _kembali(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _ketukX(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(LucideIcons.x),
    ),
  );
  await tester.pumpAndSettle();
}

bool _sudahTertutup() => find.text('buka').evaluate().isNotEmpty;

final Map<String, (Widget, Future<void> Function(WidgetTester))> _daftarForm = {
  'Catat Transaksi': (
    const TambahTransaksiScreen(),
    (t) => t.tap(find.text('+10rb')),
  ),
  'Catat Utang': (const CatatUtangScreen(), (t) => t.tap(find.text('+10rb'))),
  'Form dompet': (const FormDompetScreen(), (t) => t.tap(find.text('+10rb'))),
  'Input nominal': (
    HalamanInputNominal(judul: 'Uji', onSimpan: (n) {}),
    (t) => t.tap(find.text('+10rb')),
  ),
  'Bagi teman': (
    const HalamanBagiTeman(total: 100000, awal: []),
    (t) => t.tap(find.text('+ Teman')),
  ),
};

void main() {
  _daftarForm.forEach((nama, data) {
    var (halaman, ubah) = data;

    testWidgets('$nama tanpa perubahan langsung tertutup', (tester) async {
      await _buka(tester, halaman);
      await _kembali(tester);
      expect(find.text('Buang isian?'), findsNothing);
      expect(_sudahTertutup(), isTrue);
    });

    testWidgets('$nama dengan perubahan meminta konfirmasi', (tester) async {
      await _buka(tester, halaman);
      await ubah(tester);
      await tester.pump();

      await _kembali(tester);
      expect(find.text('Buang isian?'), findsOneWidget);
      expect(
        find.text('Isian yang sudah diketik akan hilang.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(_sudahTertutup(), isFalse);

      await _kembali(tester);
      await tester.tap(find.text('Buang'));
      await tester.pumpAndSettle();
      expect(_sudahTertutup(), isTrue);
    });
  });

  _daftarForm.forEach((nama, data) {
    var (halaman, ubah) = data;

    testWidgets('$nama: X tanpa perubahan langsung tertutup', (tester) async {
      await _buka(tester, halaman);
      await _ketukX(tester);
      expect(find.text('Buang isian?'), findsNothing);
      expect(_sudahTertutup(), isTrue);
    });

    testWidgets('$nama: X dengan perubahan meminta konfirmasi', (tester) async {
      await _buka(tester, halaman);
      await ubah(tester);
      await tester.pump();

      await _ketukX(tester);
      expect(find.text('Buang isian?'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(_sudahTertutup(), isFalse);

      await _ketukX(tester);
      await tester.tap(find.text('Buang'));
      await tester.pumpAndSettle();
      expect(_sudahTertutup(), isTrue);
    });
  });

  Future<void> bukaIsianImpian(WidgetTester tester, {required bool isi}) async {
    await _buka(tester, const HalamanImpianBaru());
    await tester.tap(find.text('Audio'));
    await tester.pumpAndSettle();
    expect(find.text('Nama impian'), findsOneWidget);
    if (isi) {
      await tester.tap(find.text('+100rb'));
      await tester.pump();
    }
  }

  testWidgets('Impian baru: X tanpa nama dan harga langsung tertutup', (
    tester,
  ) async {
    await bukaIsianImpian(tester, isi: false);
    await _ketukX(tester);
    expect(find.text('Buang isian?'), findsNothing);
    expect(_sudahTertutup(), isTrue);
  });

  testWidgets('Impian baru: X dengan harga menutup seluruh halaman', (
    tester,
  ) async {
    await bukaIsianImpian(tester, isi: true);
    await _ketukX(tester);
    expect(find.text('Buang isian?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Nama impian'), findsOneWidget);

    await _ketukX(tester);
    await tester.tap(find.text('Buang'));
    await tester.pumpAndSettle();
    expect(_sudahTertutup(), isTrue);
  });

  testWidgets('Impian baru: X di langkah 1 tanpa pilihan langsung tertutup', (
    tester,
  ) async {
    await _buka(tester, const HalamanImpianBaru());
    await _ketukX(tester);
    expect(_sudahTertutup(), isTrue);
  });

  testWidgets('Impian baru: kembali tanpa isian ke langkah 1 lalu tertutup', (
    tester,
  ) async {
    await bukaIsianImpian(tester, isi: false);
    await _kembali(tester);
    expect(find.text('Impian baru'), findsOneWidget);
    expect(_sudahTertutup(), isFalse);

    await _kembali(tester);
    expect(find.text('Buang isian?'), findsNothing);
    expect(_sudahTertutup(), isTrue);
  });

  testWidgets('Impian baru: kembali dengan harga ke langkah 1 lalu ditanya', (
    tester,
  ) async {
    await bukaIsianImpian(tester, isi: true);
    await _kembali(tester);
    expect(find.text('Impian baru'), findsOneWidget);
    expect(find.text('Buang isian?'), findsNothing);

    await _kembali(tester);
    expect(find.text('Buang isian?'), findsOneWidget);
    await tester.tap(find.text('Buang'));
    await tester.pumpAndSettle();
    expect(_sudahTertutup(), isTrue);
  });

  testWidgets('Impian baru tanpa pilihan langsung tertutup', (tester) async {
    await _buka(tester, const HalamanImpianBaru());
    await _kembali(tester);
    expect(_sudahTertutup(), isTrue);
  });

  testWidgets('Tombol kembali di tab lain pindah ke Beranda dulu', (
    tester,
  ) async {
    AppData.tabAktif.value = 2;
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    bool ditangani = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(ditangani, isTrue);
    expect(AppData.tabAktif.value, 0);
    expect(find.text('KasHarian'), findsOneWidget);
  });
}
