import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'models/app_data.dart';
import 'services/db_service.dart';
import 'theme/app_theme.dart';
import 'utils/privasi.dart';
import 'screens/dashboard_screen.dart';
import 'screens/transaksi_screen.dart';
import 'screens/wishlist_screen.dart';
import 'screens/ringkasan_screen.dart';
import 'screens/tambah_transaksi_screen.dart';
import 'widgets/nav_bawah.dart';

Future<void> main() async {
  // Wajib dipanggil sebelum memakai plugin (sqflite) yang dijalankan sebelum runApp.
  WidgetsFlutterBinding.ensureInitialized();
  // Ikon status bar dan tombol HP dibuat gelap supaya terlihat di atas latar putih.
  SystemChrome.setSystemUIOverlayStyle(gayaStatusGelap);
  // Lisensi OFL font wajib ikut disertakan, jadi didaftarkan supaya tampil di halaman lisensi.
  LicenseRegistry.addLicense(() async* {
    String teks = await rootBundle.loadString('assets/font/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Plus Jakarta Sans'], teks);
  });
  // Langkah 1: buka database. Saat pertama kali, tabel dibuat lalu diisi data contoh.
  await DbService.buka();
  // Langkah 2: salin isi database ke list AppData, karena semua layar membaca dari AppData.
  await AppData.muat();
  // Dibaca setelah muat() karena pilihannya tersimpan di tabel pengaturan.
  if (AppData.sembunyikanSaatDibuka) sembunyikanNominal.value = true;
  // Langkah 3: tampilkan aplikasi. Data sudah siap, jadi tidak perlu layar loading.
  runApp(const MyApp());
}

Route buatTransisiHalaman(Widget halaman) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => halaman,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      final tween = Tween(
        begin: begin,
        end: end,
      ).chain(CurveTween(curve: Curves.easeInOut));
      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KasHarian',
      theme: buatTema(),
      // Supaya kalender dan teks bawaan Flutter berbahasa Indonesia.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('id')],
      locale: const Locale('id'),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatelessWidget {
  const MainNavigation({super.key});

  final List<Widget> _halaman = const [
    DashboardScreen(),
    TransaksiScreen(),
    WishlistScreen(),
    RingkasanScreen(),
  ];

  void _bukaLayarTambah(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => const TambahTransaksiScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Tab aktif disimpan di AppData supaya screen lain bisa memindahkan tab.
    return ValueListenableBuilder<int>(
      valueListenable: AppData.tabAktif,
      builder: (context, tabAktif, child) {
        // Tombol kembali di tab lain pindah ke Beranda dulu. Di Beranda, kembali berarti keluar aplikasi.
        return PopScope(
          canPop: tabAktif == 0,
          onPopInvokedWithResult: (sudahKembali, hasil) {
            if (!sudahKembali) AppData.tabAktif.value = 0;
          },
          // Semua tab memakai ikon status bar gelap karena bagian atasnya putih.
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: gayaStatusGelap,
            child: Scaffold(
              // Hanya Scaffold ini yang mengecil saat keyboard muncul, jadi Scaffold tab tidak mengecil lagi.
              resizeToAvoidBottomInset: true,
              body: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _halaman[tabAktif],
              ),
              bottomNavigationBar: NavBawah(
                indeksAktif: tabAktif,
                onPilih: (i) => AppData.tabAktif.value = i,
                onTambah: () => _bukaLayarTambah(context),
              ),
            ),
          ),
        );
      },
    );
  }
}
