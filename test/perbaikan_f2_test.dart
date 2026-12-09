import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasharian/models/app_data.dart';
import 'package:kasharian/models/kategori.dart';
import 'package:kasharian/models/transaksi.dart';
import 'package:kasharian/models/utang.dart';
import 'package:kasharian/models/wishlist.dart';
import 'package:kasharian/screens/pengaturan_kategori_screen.dart';
import 'package:kasharian/screens/utang_screen.dart';
import 'package:kasharian/screens/wishlist_screen.dart';
import 'package:kasharian/widgets/kartu_impian.dart';
import 'package:kasharian/widgets/sheet_detail_impian.dart';
import 'package:kasharian/widgets/sheet_detail_transaksi.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Widget _bungkus(Widget isi) => MaterialApp(home: Scaffold(body: isi));

WishlistItem _impian({int target = 1000000}) => WishlistItem(
  nama: 'Kamera',
  kategori: 'Kamera',
  mataUang: 'IDR',
  hargaAsing: target,
  targetIdr: target,
  terkumpulIdr: 0,
  ikon: LucideIcons.camera,
);

UtangItem _utang() => UtangItem(
  jenis: 'Piutang',
  nama: 'Budi',
  nominal: 50000,
  keterangan: '',
  tanggal: DateTime.now(),
);

void main() {
  setUp(() {
    AppData.daftarTransaksi.clear();
    AppData.daftarUtang.clear();
    AppData.daftarWishlist.clear();
  });

  group('transaksi otomatis', () {
    test('tabungan impian dan pelunasan dikenali, transaksi biasa tidak', () {
      AppData.tambahTabunganWishlist(_impian(), 100000);
      expect(AppData.asalOtomatis(AppData.daftarTransaksi.first), 'Impian');

      AppData.lunasiUtang(_utang());
      expect(AppData.asalOtomatis(AppData.daftarTransaksi.first), 'Utang');

      // Pindah biasa ke Tabungan tanpa awalan "Nabung untuk" tetap transaksi biasa.
      CatatanTransaksi biasa = CatatanTransaksi(
        kategori: 'Pindah',
        catatan: 'Utama → Tabungan',
        nominal: 1000,
        ikon: LucideIcons.arrowLeftRight,
        tanggal: DateTime.now(),
        isTransfer: true,
        sumberDana: 'Utama',
        sumberTujuan: 'Tabungan',
      );
      expect(AppData.asalOtomatis(biasa), isNull);
    });

    test('tabungan impian dari Rekening Bank (data contoh) tetap dikenali', () {
      CatatanTransaksi dariBank = CatatanTransaksi(
        kategori: 'Pindah',
        catatan: 'Nabung untuk Mouse Logitech M331',
        nominal: 50000,
        ikon: LucideIcons.arrowLeftRight,
        tanggal: DateTime.now(),
        isTransfer: true,
        sumberDana: 'Rekening Bank',
        sumberTujuan: 'Tabungan',
      );
      expect(AppData.asalOtomatis(dariBank), 'Impian');
      // Catatan sama tapi tujuannya bukan Tabungan: transaksi biasa.
      dariBank.sumberTujuan = 'Tunai';
      expect(AppData.asalOtomatis(dariBank), isNull);
    });

    testWidgets('transaksi biasa punya tombol Ubah dan Hapus', (tester) async {
      CatatanTransaksi biasa = CatatanTransaksi(
        kategori: AppData.kategoriTipe(0).first.nama,
        catatan: 'Makan siang',
        nominal: 20000,
        ikon: LucideIcons.utensils,
        tanggal: DateTime.now(),
        sumberDana: 'Utama',
      );
      await tester.pumpWidget(_bungkus(SheetDetailTransaksi(transaksi: biasa)));
      expect(find.text('Ubah'), findsOneWidget);
      expect(find.text('Hapus'), findsOneWidget);
      expect(find.byIcon(LucideIcons.lock), findsNothing);
    });

    testWidgets('detail transaksi otomatis tanpa tombol Ubah dan Hapus', (
      tester,
    ) async {
      AppData.tambahTabunganWishlist(_impian(), 100000);
      await tester.pumpWidget(
        _bungkus(
          SheetDetailTransaksi(transaksi: AppData.daftarTransaksi.first),
        ),
      );
      expect(
        find.text(
          'Dibuat otomatis dari Impian. Tidak bisa diubah atau dihapus.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ubah'), findsNothing);
      expect(find.text('Hapus'), findsNothing);
      expect(find.byIcon(LucideIcons.lock), findsOneWidget);
    });

    testWidgets('detail pelunasan menyebut Utang', (tester) async {
      AppData.lunasiUtang(_utang());
      await tester.pumpWidget(
        _bungkus(
          SheetDetailTransaksi(transaksi: AppData.daftarTransaksi.first),
        ),
      );
      expect(
        find.text(
          'Dibuat otomatis dari Utang. Tidak bisa diubah atau dihapus.',
        ),
        findsOneWidget,
      );
      expect(find.text('Hapus'), findsNothing);
    });
  });

  testWidgets('Lunas meminta konfirmasi dulu', (tester) async {
    UtangItem utang = _utang();
    AppData.daftarUtang.add(utang);
    await tester.pumpWidget(const MaterialApp(home: UtangScreen()));

    await tester.tap(find.text('Lunas'));
    await tester.pumpAndSettle();
    expect(find.text('Tandai lunas?'), findsOneWidget);
    expect(
      find.text('Transaksi pelunasan Rp 50.000 akan dicatat otomatis.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(utang.lunas, isFalse);
    expect(AppData.daftarTransaksi, isEmpty);

    await tester.tap(find.text('Lunas'));
    await tester.pumpAndSettle();
    // Tombol Lunas kedua ada di dalam dialog.
    await tester.tap(find.text('Lunas').last);
    await tester.pumpAndSettle();
    expect(utang.lunas, isTrue);
    expect(AppData.daftarTransaksi.length, 1);
  });

  testWidgets('hapus kategori tanpa error dan daftar ikut berubah', (
    tester,
  ) async {
    KategoriItem pertama = AppData.kategoriTipe(0).first;
    await tester.pumpWidget(
      const MaterialApp(home: PengaturanKategoriScreen()),
    );
    expect(find.text(pertama.nama), findsOneWidget);

    await tester.tap(find.byIcon(LucideIcons.trash2).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(pertama.nama), findsNothing);
    expect(AppData.daftarKategori, isNot(contains(pertama)));
  });

  group('impian dengan target 0', () {
    test('persen dianggap 0 dan impian terdekat tetap bisa dihitung', () {
      AppData.daftarWishlist.addAll([_impian(target: 0), _impian()]);
      expect(AppData.persenImpian(_impian(target: 0)), 0);
      expect(AppData.impianTerdekat(), isNotNull);
    });

    testWidgets('tab Impian, kartu Beranda, dan detail tidak crash', (
      tester,
    ) async {
      WishlistItem nol = _impian(target: 0);
      AppData.daftarWishlist.add(nol);
      await tester.pumpWidget(const MaterialApp(home: WishlistScreen()));
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(_bungkus(KartuImpian(impian: nol)));
      expect(tester.takeException(), isNull);
      expect(find.text('0%'), findsOneWidget);

      await tester.pumpWidget(_bungkus(SheetDetailImpian(impian: nol)));
      expect(tester.takeException(), isNull);
    });
  });
}
