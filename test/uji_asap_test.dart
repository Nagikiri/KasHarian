import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasharian/main.dart';
import 'package:kasharian/models/app_data.dart';
import 'package:kasharian/models/budget.dart';
import 'package:kasharian/screens/bendahara_screen.dart';
import 'package:kasharian/screens/budget_screen.dart';
import 'package:kasharian/screens/detail_kantong_screen.dart';
import 'package:kasharian/screens/dompet_screen.dart';
import 'package:kasharian/screens/form_dompet_screen.dart';
import 'package:kasharian/screens/hapus_data_screen.dart';
import 'package:kasharian/screens/kebijakan_screen.dart';
import 'package:kasharian/screens/pengaturan_kategori_screen.dart';
import 'package:kasharian/screens/pengaturan_screen.dart';
import 'package:kasharian/screens/tambah_transaksi_screen.dart';
import 'package:kasharian/screens/utang_screen.dart';
import 'package:kasharian/services/db_service.dart';
import 'package:kasharian/theme/app_theme.dart';
import 'package:kasharian/utils/privasi.dart';
import 'package:kasharian/widgets/nav_bawah.dart';
import 'package:kasharian/widgets/pilihan_segmen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Uji asap: setiap halaman dibuka di layar 360x640 dp, dengan dan tanpa data contoh,
// pada ukuran teks normal dan 1,3. Semua FlutterError (termasuk overflow) dikumpulkan.

// Internet dimatikan: setiap HttpClient langsung gagal seperti HP tanpa sinyal.
class _TanpaInternet extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    throw const SocketException('Uji asap: tanpa internet');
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

// Nilai statis AppData dikembalikan seperti aplikasi baru dibuka, lalu database diisi dan dimuat.
// Database ditutup setelah dimuat, jadi penulisan selama uji tidak menyentuh sqflite.
Future<void> _siapkanData({required bool dataContoh}) async {
  AppData.anggaranBulanan = AppData.anggaranBawaan;
  AppData.mataUangFavorit = List.of(AppData.favoritBawaan);
  AppData.kursKeIdr
    ..clear()
    ..addAll(AppData.kursCadangan);
  AppData.kursDiperbarui = null;
  AppData.kursLive = false;
  AppData.kursPernahLive = false;
  AppData.tabAktif.value = 0;
  AppData.bulanDipilih = DateTime.now();
  AppData.gulirKeDaftar = false;
  AppData.gulirKeImpian = false;
  sembunyikanNominal.value = false;
  await DbService.buka(lokasi: inMemoryDatabasePath, dataContoh: dataContoh);
  await AppData.muat();
  await DbService.tutup();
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

Future<void> _tunggu(WidgetTester tester) async {
  // Tidak memakai pumpAndSettle karena spinner berputar terus.
  for (int i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

// Semua daftar vertikal digulir sampai bawah, supaya isi yang belum dibangun ikut diperiksa.
Future<void> _gulirSemua(WidgetTester tester) async {
  for (int langkah = 0; langkah < 15; langkah++) {
    bool adaGerak = false;
    for (var e in find.byType(Scrollable).evaluate()) {
      ScrollableState s = (e as StatefulElement).state as ScrollableState;
      ScrollPosition p = s.position;
      if (s.axisDirection != AxisDirection.down) continue;
      if (p.pixels < p.maxScrollExtent) {
        p.jumpTo((p.pixels + 400).clamp(0, p.maxScrollExtent).toDouble());
        adaGerak = true;
      }
    }
    await tester.pump();
    if (!adaGerak) break;
  }
}

// Widget digulir ke layar dulu, karena ketukan di luar layar tidak sampai ke tombolnya.
Future<void> _ketuk(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
}

Future<void> _ketukSegmen(WidgetTester tester, String teks) async {
  await _ketuk(
    tester,
    find.descendant(of: find.byType(PilihanSegmen), matching: find.text(teks)),
  );
  await _tunggu(tester);
  await _gulirSemua(tester);
}

String _ringkas(List<FlutterErrorDetails> galat) {
  return galat
      .map((d) => d.exceptionAsString().split('\n').take(3).join(' | '))
      .toSet()
      .join('\n');
}

typedef _Langkah = Future<void> Function(WidgetTester tester);

// Label nav harus utuh di dalam lebar menunya, juga saat ukuran teks HP diperbesar.
void _cekLabelNav(WidgetTester tester) {
  for (String label in ['Beranda', 'Transaksi', 'Impian', 'Ringkasan']) {
    Finder teks = find.descendant(
      of: find.byType(NavBawah),
      matching: find.text(label),
    );
    Rect kotakItem = tester.getRect(
      find.ancestor(of: teks, matching: find.byType(InkWell)).first,
    );
    Rect kotakLabel = tester.getRect(teks);
    expect(kotakLabel.left, greaterThanOrEqualTo(kotakItem.left));
    expect(kotakLabel.right, lessThanOrEqualTo(kotakItem.right));
  }
}

final Map<String, _Langkah> _daftarHalaman = {
  'Beranda': (tester) async {
    await tester.pumpWidget(const MyApp());
    await _tunggu(tester);
    _cekLabelNav(tester);
    await _gulirSemua(tester);
  },
  'Transaksi (Bulan)': (tester) async {
    AppData.tabAktif.value = 1;
    await tester.pumpWidget(const MyApp());
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
  'Transaksi (Rentang)': (tester) async {
    AppData.tabAktif.value = 1;
    await tester.pumpWidget(const MyApp());
    await _tunggu(tester);
    await tester.tap(find.text('Rentang'));
    await _tunggu(tester);
    await tester.tap(find.text('30 hari terakhir'));
    await tester.pump();
    await tester.tap(find.text('Pilih'));
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
  'Impian': (tester) async {
    AppData.tabAktif.value = 2;
    await tester.pumpWidget(const MyApp());
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
  'Ringkasan (Pekan, Bulan, Tahun, Rentang)': (tester) async {
    AppData.tabAktif.value = 3;
    await tester.pumpWidget(const MyApp());
    await _tunggu(tester);
    await _gulirSemua(tester);
    for (String segmen in ['Pekan', 'Tahun', 'Bulan']) {
      await _ketukSegmen(tester, segmen);
    }
    await _ketuk(tester, find.text('Rentang'));
    await _tunggu(tester);
    await tester.tap(find.text('7 hari terakhir'));
    await tester.pump();
    await tester.tap(find.text('Pilih'));
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
  'Catat Transaksi (3 tab)': (tester) async {
    await tester.pumpWidget(_bungkus(const TambahTransaksiScreen()));
    await _tunggu(tester);
    // Nominal panjang supaya info kantong dan angka besar ikut diuji.
    await _ketuk(tester, find.text('+500rb'));
    await tester.pump();
    await _gulirSemua(tester);
    await _ketukSegmen(tester, 'Pemasukan');
    await _ketukSegmen(tester, 'Pindah');
  },
  'Detail kantong': (tester) async {
    // Tanpa data contoh belum ada kantong, jadi dibuat kantong limit 0 untuk uji pembagian nol.
    if (AppData.daftarBudget.isEmpty) {
      AppData.daftarBudget.add(BudgetItem(kategori: 'Makan', limit: 0));
    }
    for (var b in List.of(AppData.daftarBudget)) {
      await tester.pumpWidget(
        _bungkus(DetailKantongScreen(budget: b, bulan: DateTime.now())),
      );
      await _tunggu(tester);
      await _gulirSemua(tester);
    }
  },
  'Anggaran': (tester) async {
    await tester.pumpWidget(_bungkus(const BudgetScreen()));
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
  'Utang': (tester) async {
    await tester.pumpWidget(_bungkus(const UtangScreen()));
    await _tunggu(tester);
    await _gulirSemua(tester);
    await _ketukSegmen(tester, 'Utang');
    await _ketukSegmen(tester, 'Piutang');
  },
  'Kategori': (tester) async {
    await tester.pumpWidget(_bungkus(const PengaturanKategoriScreen()));
    await _tunggu(tester);
    await _gulirSemua(tester);
    await _ketukSegmen(tester, 'Pemasukan');
  },
  'Dompet': (tester) async {
    await tester.pumpWidget(_bungkus(const DompetScreen()));
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
  'Form dompet (tambah)': (tester) async {
    await tester.pumpWidget(_bungkus(const FormDompetScreen()));
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
  'Form dompet (ubah Utama)': (tester) async {
    await tester.pumpWidget(
      _bungkus(FormDompetScreen(dompetLama: AppData.daftarDompet.first)),
    );
    await _tunggu(tester);
    await _ketuk(tester, find.text('+500rb'));
    await tester.pump();
    await _gulirSemua(tester);
  },
  'Pengaturan': (tester) async {
    await tester.pumpWidget(_bungkus(const PengaturanScreen()));
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
  'Kebijakan privasi': (tester) async {
    await tester.pumpWidget(_bungkus(const KebijakanScreen()));
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
  'Hapus semua data': (tester) async {
    await tester.pumpWidget(_bungkus(const HapusDataScreen()));
    await _tunggu(tester);
    await tester.enterText(find.byType(TextField), 'HAPUS');
    await tester.pump();
    await _gulirSemua(tester);
  },
  'Bendahara (mode contoh)': (tester) async {
    await tester.pumpWidget(_bungkus(BendaharaScreen(bulan: DateTime.now())));
    await _tunggu(tester);
    await tester.tap(find.text('Ringkas bulan ini'));
    await tester.pump();
    // Jawaban contoh dijeda 1,5 detik.
    await tester.pump(const Duration(seconds: 2));
    await _tunggu(tester);
    await _gulirSemua(tester);
  },
};

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    HttpOverrides.global = _TanpaInternet();
    // Ketukan yang meleset dianggap gagal, supaya setiap tab benar-benar dibuka.
    WidgetController.hitTestWarningShouldBeFatal = true;
    await _muatFont();
  });

  for (bool dataContoh in [false, true]) {
    String kondisi = dataContoh ? 'dengan data contoh' : 'tanpa data contoh';
    for (double skala in [1.0, 1.3]) {
      group('$kondisi, teks $skala', () {
        setUp(() => _siapkanData(dataContoh: dataContoh));

        _daftarHalaman.forEach((nama, langkah) {
          testWidgets(nama, (tester) async {
            tester.view.physicalSize = const Size(1080, 1920);
            tester.view.devicePixelRatio = 3;
            tester.platformDispatcher.textScaleFactorTestValue = skala;
            addTearDown(tester.view.reset);
            addTearDown(tester.platformDispatcher.clearAllTestValues);

            List<FlutterErrorDetails> galat = [];
            final penanganAsli = FlutterError.onError;
            FlutterError.onError = galat.add;
            try {
              await langkah(tester);
              // Halaman dilepas supaya timer dan animasi tidak tersisa di akhir uji.
              await tester.pumpWidget(const SizedBox());
              await tester.pump(const Duration(seconds: 1));
            } finally {
              FlutterError.onError = penanganAsli;
            }
            expect(galat, isEmpty, reason: _ringkas(galat));
          });
        });
      });
    }
  }
}
