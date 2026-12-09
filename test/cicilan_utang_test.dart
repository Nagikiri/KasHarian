import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasharian/models/app_data.dart';
import 'package:kasharian/models/utang.dart';
import 'package:kasharian/screens/utang_screen.dart';
import 'package:kasharian/widgets/sheet_detail_transaksi.dart';
import 'package:kasharian/widgets/tombol_utama.dart';

UtangItem _utang({String jenis = 'Piutang', int nominal = 50000}) => UtangItem(
  jenis: jenis,
  nama: 'Budi',
  nominal: nominal,
  keterangan: '',
  tanggal: DateTime.now(),
);

TombolUtama _tombolSimpan(WidgetTester tester) =>
    tester.widget<TombolUtama>(find.widgetWithText(TombolUtama, 'Simpan'));

void main() {
  setUp(() {
    AppData.daftarTransaksi.clear();
    AppData.daftarUtang.clear();
  });

  group('bayarUtang', () {
    test('bayar sebagian mengurangi sisa dan mencatat cicilan', () async {
      UtangItem utang = _utang();
      expect(await AppData.bayarUtang(utang, 20000), isTrue);
      expect(utang.terbayar, 20000);
      expect(utang.sisa, 30000);
      expect(utang.lunas, isFalse);
      expect(AppData.daftarTransaksi.first.catatan, 'Cicilan dari Budi');
      expect(AppData.daftarTransaksi.first.nominal, 20000);
      expect(AppData.daftarTransaksi.first.isPemasukan, isTrue);
      expect(AppData.asalOtomatis(AppData.daftarTransaksi.first), 'Utang');
    });

    test('dua kali cicilan sampai lunas', () async {
      UtangItem utang = _utang(jenis: 'Utang');
      await AppData.bayarUtang(utang, 30000);
      expect(AppData.daftarTransaksi.first.catatan, 'Cicilan ke Budi');
      await AppData.bayarUtang(utang, 20000);
      expect(utang.sisa, 0);
      expect(utang.lunas, isTrue);
      expect(AppData.daftarTransaksi.length, 2);
      expect(AppData.daftarTransaksi.first.catatan, 'Bayar utang ke Budi');
      expect(AppData.daftarTransaksi.first.isPemasukan, isFalse);
    });

    test('jumlah 0, minus, atau melebihi sisa ditolak', () async {
      UtangItem utang = _utang();
      await AppData.bayarUtang(utang, 10000);
      expect(await AppData.bayarUtang(utang, 40001), isFalse);
      expect(await AppData.bayarUtang(utang, 0), isFalse);
      expect(await AppData.bayarUtang(utang, -5000), isFalse);
      expect(utang.terbayar, 10000);
      expect(AppData.daftarTransaksi.length, 1);
    });

    test('total belum lunas memakai sisa', () async {
      UtangItem sebagian = _utang();
      UtangItem lunas = _utang(nominal: 70000);
      AppData.daftarUtang.addAll([sebagian, lunas, _utang(nominal: 15000)]);
      await AppData.bayarUtang(sebagian, 20000);
      await AppData.bayarUtang(lunas, 70000);
      expect(AppData.totalBelumLunas('Piutang'), 30000 + 15000);
    });
  });

  testWidgets('detail cicilan menyebut Utang', (tester) async {
    await AppData.bayarUtang(_utang(), 10000);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SheetDetailTransaksi(transaksi: AppData.daftarTransaksi.first),
        ),
      ),
    );
    expect(
      find.text('Dibuat otomatis dari Utang. Tidak bisa diubah atau dihapus.'),
      findsOneWidget,
    );
    expect(find.text('Hapus'), findsNothing);
  });

  group('halaman Utang', () {
    setUp(() => AppData.daftarUtang.add(_utang()));

    testWidgets('Bayar membuka nominal berisi sisa, melebihi sisa ditolak', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: UtangScreen()));
      await tester.tap(find.text('Bayar'));
      await tester.pumpAndSettle();
      expect(find.text('Terima dari Budi'), findsOneWidget);
      expect(find.text('Rp 50.000'), findsOneWidget);
      expect(
        find.text(
          'Pembayaran dicatat otomatis sebagai transaksi dan tidak bisa dihapus.',
        ),
        findsOneWidget,
      );
      expect(find.text('Maksimal Rp 50.000'), findsNothing);

      await tester.tap(find.text('+10rb'));
      await tester.pump();
      expect(find.text('Maksimal Rp 50.000'), findsOneWidget);
      expect(_tombolSimpan(tester).onTekan, isNull);
    });

    testWidgets('cicilan tampil sebagai sisa, lalu lunas', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: UtangScreen()));
      await tester.tap(find.text('Bayar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hapus nominal'));
      await tester.pump();
      await tester.tap(find.text('+10rb'));
      await tester.pump();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(
        find.text('Cicilan Rp 10.000 tercatat, sisa Rp 40.000'),
        findsOneWidget,
      );
      expect(find.text('Sisa Rp 40.000 dari Rp 50.000'), findsOneWidget);
      // Angka di kanan tetap nominal awal.
      expect(find.text('+Rp 50.000'), findsOneWidget);
      // SnackBar berikutnya baru muncul setelah yang pertama tertutup.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Bayar'));
      await tester.pumpAndSettle();
      expect(find.text('Rp 40.000'), findsOneWidget);
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Budi lunas'), findsOneWidget);
      expect(find.text('Lunas'), findsOneWidget);
      expect(find.textContaining('Sisa Rp'), findsNothing);
      expect(AppData.daftarTransaksi.length, 2);
    });
  });
}
