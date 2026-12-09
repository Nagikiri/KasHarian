import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/app_data.dart';
import 'dialog_konfirmasi_hapus.dart';

// Dipakai kartu Bendahara di Ringkasan dan halaman Bendahara. Mengembalikan true kalau pengguna setuju.
Future<bool> mintaPersetujuanAi(BuildContext context) async {
  bool? setuju = await showDialog<bool>(
    context: context,
    builder: (context) => const DialogKonfirmasiHapus(
      judul: 'Sebelum bertanya ke Bendahara',
      pesan:
          'Untuk menjawab, aplikasi mengirim pertanyaanmu dan ringkasan angka '
          'bulan ini (total pemasukan, pengeluaran, anggaran, kategori '
          'terbesar, dan impian terdekat) ke Google Gemini. Daftar transaksi '
          'dan saldo dompet tidak ikut dikirim. Fitur ini bisa dimatikan '
          'kapan saja di Pengaturan.',
      labelTombol: 'Setuju',
      ikon: LucideIcons.shieldCheck,
      bahaya: false,
    ),
  );
  if (setuju != true) return false;
  await AppData.ubahAiDisetujui(true);
  return true;
}
