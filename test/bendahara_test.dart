import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasharian/models/app_data.dart';
import 'package:kasharian/models/budget.dart';
import 'package:kasharian/models/pesan_ai.dart';
import 'package:kasharian/models/transaksi.dart';
import 'package:kasharian/models/wishlist.dart';
import 'package:kasharian/utils/format.dart';

void main() {
  DateTime bulan = DateTime.now();

  setUp(() {
    AppData.pertanyaanMenunggu = null;
    AppData.percakapanAi.clear();
    AppData.jatahTanggal = '';
    AppData.jatahJumlah = 0;
    AppData.aiDisetujui = false;
  });

  test('saranTerakhir null saat percakapan kosong', () {
    expect(AppData.saranTerakhir, isNull);
  });

  test('tanyaBendahara menyimpan pertanyaan lalu jawaban', () async {
    String pertanyaan = AppData.daftarPertanyaanAi[0];
    await AppData.tanyaBendahara(pertanyaan, bulan);

    expect(AppData.percakapanAi.length, 2);
    expect(AppData.percakapanAi[0].dariPengguna, isTrue);
    expect(AppData.percakapanAi[0].teks, pertanyaan);
    expect(AppData.percakapanAi[1].dariPengguna, isFalse);
    expect(AppData.saranTerakhir, AppData.percakapanAi[1].teks);
    expect(
      AppData.saranTerakhir,
      contains(formatRupiah(AppData.pemasukanBulan(bulan))),
    );
  });

  test('setiap pertanyaan contoh punya jawaban berbeda', () async {
    Set<String> jawaban = {};
    for (var pertanyaan in AppData.daftarPertanyaanAi) {
      jawaban.add((await AppData.mintaSaranAi(bulan, pertanyaan)).jawaban);
    }
    expect(jawaban.length, AppData.daftarPertanyaanAi.length);
  });

  test('mode contoh menjawab pertanyaan ketik dan memberi lanjutan', () async {
    var hasil = await AppData.mintaSaranAi(bulan, 'Boros di mana?');
    expect(hasil.jawaban, isNotEmpty);
    expect(hasil.lanjutan.length, greaterThanOrEqualTo(2));
  });

  test('kalau gagal, jawaban tidak disimpan dan error diteruskan', () async {
    await expectLater(AppData.tanyaBendahara(' ', bulan), throwsArgumentError);
    expect(AppData.percakapanAi.length, 1);
    expect(AppData.percakapanAi.last.dariPengguna, isTrue);
    expect(AppData.saranTerakhir, isNull);
  });

  test('pertanyaan kedua ditolak selama yang pertama menunggu', () async {
    String pertama = AppData.daftarPertanyaanAi[0];
    Future<void> permintaan = AppData.tanyaBendahara(pertama, bulan);
    expect(AppData.pertanyaanMenunggu?.teks, pertama);

    await expectLater(
      AppData.tanyaBendahara(AppData.daftarPertanyaanAi[1], bulan),
      throwsStateError,
    );
    await permintaan;

    // Jawaban dipasangkan dengan pertanyaan pertama, bukan pertanyaan yang ditolak.
    expect(AppData.pertanyaanMenunggu, isNull);
    expect(AppData.percakapanAi.length, 2);
    expect(AppData.percakapanAi[0].teks, pertama);
    expect(AppData.percakapanAi[1].dariPengguna, isFalse);
  });

  test('pertanyaan yang gagal tidak lagi dianggap menunggu', () async {
    await expectLater(AppData.tanyaBendahara(' ', bulan), throwsArgumentError);
    expect(AppData.pertanyaanMenunggu, isNull);
  });

  test('coba lagi tidak menulis pertanyaan yang sama dua kali', () async {
    String pertanyaan = AppData.daftarPertanyaanAi[2];
    await AppData.tanyaBendahara(pertanyaan, bulan);
    await AppData.tanyaBendahara(pertanyaan, bulan);
    expect(AppData.percakapanAi.length, 4);

    AppData.percakapanAi.removeLast();
    await AppData.tanyaBendahara(pertanyaan, bulan);
    expect(AppData.percakapanAi.length, 4);
  });

  test('mulaiPercakapanBaru mengosongkan percakapan', () async {
    await AppData.tanyaBendahara(AppData.daftarPertanyaanAi[0], bulan);
    await AppData.mulaiPercakapanBaru();
    expect(AppData.percakapanAi, isEmpty);
    expect(AppData.chipBendahara(bulan), AppData.chipPembuka(bulan));
  });

  group('chip', () {
    setUp(() {
      AppData.daftarBudget.clear();
      AppData.daftarTransaksi.clear();
      AppData.daftarWishlist.clear();
    });

    test('tanpa data: Ringkas bulan ini lalu pertanyaan umum', () {
      expect(AppData.chipPembuka(bulan), [
        'Ringkas bulan ini',
        'Di mana bisa hemat?',
        'Cukup sampai akhir bulan?',
      ]);
    });

    test('kantong 90% ke atas dan impian muncul, maksimal 4', () {
      AppData.daftarBudget.add(BudgetItem(kategori: 'Makan', limit: 100000));
      AppData.daftarTransaksi.add(
        CatatanTransaksi(
          kategori: 'Makan',
          catatan: 'Makan',
          nominal: 95000,
          ikon: Icons.circle,
          tanggal: DateTime(bulan.year, bulan.month, 1),
          isPemasukan: false,
        ),
      );
      AppData.daftarWishlist.add(
        WishlistItem(
          nama: 'Kamera',
          kategori: 'Kamera',
          mataUang: 'IDR',
          hargaAsing: 1000000,
          targetIdr: 1000000,
          terkumpulIdr: 100000,
          ikon: Icons.circle,
        ),
      );
      List<String> chip = AppData.chipPembuka(bulan);
      expect(chip.first, 'Ringkas bulan ini');
      expect(chip, contains('Kenapa kantong Makan hampir habis?'));
      expect(chip, contains('Kapan Kamera tercapai?'));
      expect(chip.length, 4);
    });

    test('lanjutan jawaban terakhir menggantikan chip pembuka', () {
      AppData.percakapanAi.addAll([
        PesanAi(dariPengguna: true, teks: 'Halo', waktu: bulan),
        PesanAi(
          dariPengguna: false,
          teks: 'Jawaban',
          waktu: bulan,
          lanjutan: ['Lanjut satu?', 'Lanjut dua?'],
        ),
      ]);
      expect(AppData.chipBendahara(bulan), ['Lanjut satu?', 'Lanjut dua?']);
    });
  });

  group('jatah harian', () {
    DateTime senin = DateTime(2026, 12, 7, 9);
    DateTime selasa = DateTime(2026, 12, 8, 9);

    test('bertambah di hari yang sama', () async {
      expect(AppData.sisaJatah(senin), AppData.batasTanyaHarian);
      await AppData.tambahJatah(senin);
      await AppData.tambahJatah(senin);
      expect(AppData.sisaJatah(senin), AppData.batasTanyaHarian - 2);
    });

    test('reset saat ganti hari', () async {
      await AppData.tambahJatah(senin);
      expect(AppData.sisaJatah(selasa), AppData.batasTanyaHarian);
      await AppData.tambahJatah(selasa);
      expect(AppData.jatahJumlah, 1);
    });

    test('berhasil dihitung, gagal tidak dihitung', () async {
      DateTime hariIni = DateTime.now();
      await AppData.tanyaBendahara(
        AppData.daftarPertanyaanAi[0],
        bulan,
        hitungJatah: true,
      );
      expect(AppData.sisaJatah(hariIni), AppData.batasTanyaHarian - 1);
      await expectLater(
        AppData.tanyaBendahara(' ', bulan, hitungJatah: true),
        throwsArgumentError,
      );
      expect(AppData.sisaJatah(hariIni), AppData.batasTanyaHarian - 1);
    });

    test('mode contoh tidak mengurangi jatah', () async {
      await AppData.tanyaBendahara(AppData.daftarPertanyaanAi[0], bulan);
      expect(AppData.sisaJatah(DateTime.now()), AppData.batasTanyaHarian);
    });
  });

  group('persetujuan Bendahara AI', () {
    test('tanpa persetujuan, tanyaBendahara tidak mengirim apa pun', () async {
      _PenghitungKoneksi penghitung = _PenghitungKoneksi();
      await HttpOverrides.runZoned(() async {
        await expectLater(
          AppData.tanyaBendahara(
            AppData.daftarPertanyaanAi[0],
            bulan,
            modeContoh: false,
          ),
          throwsStateError,
        );
      }, createHttpClient: penghitung.buat);

      expect(penghitung.jumlah, 0);
      expect(AppData.percakapanAi, isEmpty);
      expect(AppData.pertanyaanMenunggu, isNull);
      expect(AppData.sisaJatah(DateTime.now()), AppData.batasTanyaHarian);
    });

    test('mode contoh tidak butuh persetujuan', () async {
      expect(AppData.aiDisetujui, isFalse);
      expect(AppData.butuhPersetujuanAi(modeContoh: true), isFalse);
      await AppData.tanyaBendahara(AppData.daftarPertanyaanAi[0], bulan);
      expect(AppData.percakapanAi.length, 2);
    });

    test('setelah setuju, persetujuan tidak diminta lagi', () async {
      expect(AppData.butuhPersetujuanAi(modeContoh: false), isTrue);
      await AppData.ubahAiDisetujui(true);
      expect(AppData.butuhPersetujuanAi(modeContoh: false), isFalse);
      await AppData.ubahAiDisetujui(false);
      expect(AppData.butuhPersetujuanAi(modeContoh: false), isTrue);
    });
  });
}

// Menghitung HttpClient yang dibuat. Kalau sampai dipakai, permintaan langsung gagal.
class _PenghitungKoneksi {
  int jumlah = 0;

  HttpClient buat(SecurityContext? context) {
    jumlah++;
    throw const SocketException('Test: tidak boleh ada koneksi');
  }
}
