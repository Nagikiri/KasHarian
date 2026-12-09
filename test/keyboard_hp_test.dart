import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasharian/main.dart';
import 'package:kasharian/models/app_data.dart';
import 'package:kasharian/models/bagian_teman.dart';
import 'package:kasharian/screens/hapus_data_screen.dart';
import 'package:kasharian/screens/ringkasan_screen.dart';
import 'package:kasharian/screens/tambah_transaksi_screen.dart';
import 'package:kasharian/screens/tambah_kategori_screen.dart';
import 'package:kasharian/screens/transaksi_screen.dart';
import 'package:kasharian/screens/wishlist_screen.dart';
import 'package:kasharian/services/db_service.dart';
import 'package:kasharian/theme/app_theme.dart';
import 'package:kasharian/widgets/baris_isian.dart';
import 'package:kasharian/widgets/halaman_bagi_teman.dart';
import 'package:kasharian/widgets/halaman_isian_teks.dart';
import 'package:kasharian/widgets/halaman_nama_ikon.dart';
import 'package:kasharian/widgets/kotak_kurs.dart';
import 'package:kasharian/widgets/nav_bawah.dart';
import 'package:kasharian/widgets/pencarian_transaksi.dart';
import 'package:kasharian/widgets/pilihan_segmen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Tahap F5: keyboard HP disimulasikan lewat viewInsets.bottom 300 di layar 360x640 dp.
const double _tinggiLayar = 640;
const double _tinggiKeyboard = 300;
const double _atasKeyboard = _tinggiLayar - _tinggiKeyboard;

class _TanpaInternet extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    throw const SocketException('Uji keyboard: tanpa internet');
  }
}

Future<void> _muatFont() async {
  // Font asli dimuat supaya lebar teks sama dengan di HP, bukan font kotak bawaan uji.
  final font = FontLoader('PlusJakartaSans');
  for (String tebal in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final data = File('assets/font/PlusJakartaSans-$tebal.ttf').readAsBytes();
    font.addFont(data.then((b) => ByteData.view(b.buffer)));
  }
  await font.load();
}

void _aturLayar(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, _tinggiLayar);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _bungkus(Widget halaman) {
  return MaterialApp(
    theme: buatTema(),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('id')],
    locale: const Locale('id'),
    home: halaman,
  );
}

// Isian diketuk dulu, baru keyboard "muncul", sama dengan urutan di HP.
Future<void> _munculkanKeyboard(WidgetTester tester, Finder isian) async {
  await tester.ensureVisible(isian);
  await tester.tap(isian);
  await tester.pump();
  tester.view.viewInsets = const FakeViewPadding(bottom: _tinggiKeyboard);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void _cekIsianTerlihat(WidgetTester tester, Finder isian) {
  Rect kotak = tester.getRect(isian);
  expect(kotak.top, greaterThanOrEqualTo(0));
  expect(kotak.bottom, lessThanOrEqualTo(_atasKeyboard));
}

// Layar tab punya Scaffold sendiri di dalam Scaffold MainNavigation. Bawahnya harus tepat di atas keyboard.
Future<void> _cekTab(
  WidgetTester tester,
  int tab,
  Type layar,
  Finder isian,
) async {
  _aturLayar(tester);
  AppData.tabAktif.value = tab;
  await tester.pumpWidget(const MyApp());
  await tester.pump(const Duration(milliseconds: 300));
  double atasNavSebelum = tester.getRect(find.byType(NavBawah)).top;

  await _munculkanKeyboard(tester, isian);

  Finder scaffoldTab = find
      .descendant(of: find.byType(layar), matching: find.byType(Scaffold))
      .first;
  expect(tester.getRect(scaffoldTab).bottom, _atasKeyboard);
  _cekIsianTerlihat(tester, isian);
  // Nav bawah dan tombol + tetap di tempatnya (tertutup keyboard), tidak ikut naik.
  expect(tester.getRect(find.byType(NavBawah)).top, atasNavSebelum);
  expect(tester.takeException(), isNull);

  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

// Halaman penuh di atas MainNavigation: isinya juga harus berhenti tepat di atas keyboard.
Future<void> _cekHalaman(WidgetTester tester, Widget halaman) async {
  _aturLayar(tester);
  await tester.pumpWidget(_bungkus(halaman));
  await tester.pump(const Duration(milliseconds: 300));
  Finder isian = find.byType(TextField).first;

  await _munculkanKeyboard(tester, isian);

  // Body Scaffold halaman ini mengecil sekali saja, jadi bawahnya tepat di atas keyboard.
  Finder badan = find.byType(Scaffold).first;
  ScaffoldState state = tester.state(badan);
  expect(state.widget.resizeToAvoidBottomInset ?? true, isTrue);
  _cekIsianTerlihat(tester, isian);
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    HttpOverrides.global = _TanpaInternet();
    await _muatFont();
  });

  setUp(() async {
    AppData.tabAktif.value = 0;
    AppData.bulanDipilih = DateTime.now();
    await DbService.buka(lokasi: inMemoryDatabasePath, dataContoh: true);
    await AppData.muat();
    await DbService.tutup();
  });

  group('Keyboard di tab (Scaffold bertumpuk)', () {
    testWidgets('Hitung kurs di tab Impian', (tester) async {
      await _cekTab(
        tester,
        2,
        WishlistScreen,
        find.descendant(
          of: find.byType(KotakKurs),
          matching: find.byType(TextField),
        ),
      );
    });

    testWidgets('Pencarian di tab Transaksi', (tester) async {
      await _cekTab(
        tester,
        1,
        TransaksiScreen,
        find.descendant(
          of: find.byType(PencarianTransaksi),
          matching: find.byType(TextField),
        ),
      );
    });
  });

  group('Keyboard di halaman penuh', () {
    Map<String, Widget> daftar = {
      'Halaman isian teks': const HalamanIsianTeks(
        nilaiAwal: '',
        judul: 'Catatan',
        petunjuk: 'Tulis catatan',
      ),
      'Tambah kategori': const TambahKategoriScreen(tipe: 0),
      'Bagi teman': HalamanBagiTeman(
        total: 100000,
        awal: [BagianTeman(nama: 'Andi', nominal: 50000)],
      ),
      'Nama & ikon dompet': const HalamanNamaIkon(
        nama: '',
        ikon: LucideIcons.wallet,
      ),
      'Hapus semua data': const HapusDataScreen(),
    };
    daftar.forEach((nama, halaman) {
      testWidgets(nama, (tester) async {
        await _cekHalaman(tester, halaman);
      });
    });
  });

  group('Bilah navigasi HP', () {
    test('putih, ikon gelap, tanpa lapisan kontras', () {
      expect(gayaStatusGelap.systemNavigationBarColor, WarnaApp.latar);
      expect(
        gayaStatusGelap.systemNavigationBarIconBrightness,
        Brightness.dark,
      );
      expect(gayaStatusGelap.systemNavigationBarContrastEnforced, isFalse);
    });

    testWidgets('AppBar halaman turunan memakai gaya yang sama', (
      tester,
    ) async {
      await tester.pumpWidget(_bungkus(const HapusDataScreen()));
      AppBar appBar = tester.widget(find.byType(AppBar));
      SystemUiOverlayStyle? gaya =
          appBar.systemOverlayStyle ??
          Theme.of(tester.element(find.byType(AppBar)))
              .appBarTheme
              .systemOverlayStyle;
      expect(gaya, gayaStatusGelap);
    });
  });

  group('Label nav bawah utuh', () {
    for (double skala in [1.0, 1.3, 2.0]) {
      testWidgets('ukuran teks $skala', (tester) async {
        _aturLayar(tester);
        tester.platformDispatcher.textScaleFactorTestValue = skala;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        await tester.pumpWidget(
          _bungkus(
            Scaffold(
              bottomNavigationBar: NavBawah(
                indeksAktif: 3,
                onPilih: (i) {},
                onTambah: () {},
              ),
            ),
          ),
        );
        for (String label in ['Beranda', 'Transaksi', 'Impian', 'Ringkasan']) {
          Rect kotakLabel = tester.getRect(find.text(label));
          Rect kotakItem = tester.getRect(
            find
                .ancestor(of: find.text(label), matching: find.byType(InkWell))
                .first,
          );
          expect(kotakLabel.left, greaterThanOrEqualTo(kotakItem.left));
          expect(kotakLabel.right, lessThanOrEqualTo(kotakItem.right));
        }
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Label segmen utuh pada teks 2,0', () {
    Map<String, (Widget, List<String>)> daftar = {
      'Catat Transaksi': (
        const TambahTransaksiScreen(),
        ['Pengeluaran', 'Pemasukan', 'Pindah'],
      ),
      'Ringkasan': (const RingkasanScreen(), ['Pekan', 'Bulan', 'Tahun']),
    };
    daftar.forEach((nama, isi) {
      testWidgets(nama, (tester) async {
        _aturLayar(tester);
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        // Galat dikumpulkan, karena yang diuji di sini hanya segmen, bukan seluruh halaman.
        List<FlutterErrorDetails> galat = [];
        final penanganAsli = FlutterError.onError;
        FlutterError.onError = galat.add;
        await tester.pumpWidget(_bungkus(isi.$1));
        await tester.pump(const Duration(milliseconds: 300));
        FlutterError.onError = penanganAsli;
        Iterable<FlutterErrorDetails> galatSegmen = galat.where(
          (d) => d.toString().contains('pilihan_segmen.dart'),
        );
        expect(galatSegmen, isEmpty);
        for (String label in isi.$2) {
          Finder teks = find.descendant(
            of: find.byType(PilihanSegmen),
            matching: find.text(label),
          );
          // Tinggi saat lebar tak terbatas = tinggi satu baris. Kalau turun baris, tingginya lebih besar.
          RenderParagraph paragraf = tester.renderObject(teks);
          double tinggiSatuBaris = paragraf
              .getDryLayout(const BoxConstraints())
              .height;
          expect(paragraf.size.height, tinggiSatuBaris);
          Rect kotakItem = tester.getRect(
            find
                .ancestor(of: teks, matching: find.byType(GestureDetector))
                .first,
          );
          Rect kotakLabel = tester.getRect(teks);
          expect(kotakLabel.left, greaterThanOrEqualTo(kotakItem.left));
          expect(kotakLabel.right, lessThanOrEqualTo(kotakItem.right));
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    });
  });

  // Catat Transaksi di teks 200%: tidak boleh ada overflow di mana pun, termasuk baris isian.
  testWidgets('Catat Transaksi utuh pada teks 2,0', (tester) async {
    _aturLayar(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    List<FlutterErrorDetails> galat = [];
    final penanganAsli = FlutterError.onError;
    FlutterError.onError = galat.add;
    try {
      await tester.pumpWidget(_bungkus(const TambahTransaksiScreen()));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.ensureVisible(find.text('Bagi dengan teman'));
      await tester.pump();
      for (Element e in find.byType(BarisIsian).evaluate()) {
        Rect kotak = tester.getRect(find.byWidget(e.widget));
        expect(kotak.left, greaterThanOrEqualTo(0));
        expect(kotak.right, lessThanOrEqualTo(360));
      }
      Finder labelBagi = find.text('Bagi dengan teman');
      Rect kotakBaris = tester.getRect(
        find.ancestor(of: labelBagi, matching: find.byType(BarisIsian)),
      );
      Rect kotakLabel = tester.getRect(labelBagi);
      expect(kotakLabel.left, greaterThanOrEqualTo(kotakBaris.left));
      expect(kotakLabel.right, lessThanOrEqualTo(kotakBaris.right));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    } finally {
      FlutterError.onError = penanganAsli;
    }
    expect(galat.map((d) => d.toStringShort()), isEmpty);
  });
}
