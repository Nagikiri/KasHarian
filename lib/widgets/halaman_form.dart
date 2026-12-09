import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_bar_form.dart';
import 'dialog_konfirmasi_hapus.dart';

// Dipakai juga oleh halaman yang punya penjaga kembali sendiri (Impian baru). true = isian boleh dibuang.
Future<bool> konfirmasiBuangIsian(BuildContext context) async {
  bool? buang = await showDialog<bool>(
    context: context,
    builder: (context) => const DialogKonfirmasiHapus(
      judul: 'Buang isian?',
      pesan: 'Isian yang sudah diketik akan hilang.',
      labelTombol: 'Buang',
    ),
  );
  return buang == true;
}

// Kerangka halaman isian. Scaffold mengecilkan isi saat keyboard muncul, jadi area bawah tidak tertutup.
class HalamanForm extends StatelessWidget {
  final String judul;
  final IconData? ikon;
  final List<Widget>? aksi;
  // Isi mengisi sisa tinggi layar, jadi pemanggil yang menentukan isi perlu digulir atau tidak.
  final Widget isi;
  // Tombol simpan atau numpad yang menempel di bawah dan tidak ikut digulir.
  final Widget? bawah;
  // true kalau isian sudah berbeda dari awal, jadi tombol kembali Android meminta konfirmasi dulu.
  final bool adaPerubahan;
  // Pengganti perilaku X bawaan. Dipakai Impian baru, yang X-nya selalu menutup kedua langkah.
  final VoidCallback? onTutup;

  const HalamanForm({
    super.key,
    required this.judul,
    this.ikon,
    this.aksi,
    required this.isi,
    this.bawah,
    this.adaPerubahan = false,
    this.onTutup,
  });

  // X menutup seluruh halaman. Navigator.pop tidak melewati PopScope, jadi konfirmasinya ditanyakan di sini.
  Future<void> _tutup(BuildContext context) async {
    if (adaPerubahan && !await konfirmasiBuangIsian(context)) return;
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // canPop false menahan tombol kembali, lalu onPopInvokedWithResult menanyakan dulu sebelum menutup.
    return PopScope(
      canPop: !adaPerubahan,
      onPopInvokedWithResult: (sudahKembali, hasil) async {
        // Dipanggil juga kalau kembali ditahan PopScope lain di halaman yang sama (Impian baru), jadi dicek lagi.
        if (sudahKembali || !adaPerubahan) return;
        bool buang = await konfirmasiBuangIsian(context);
        if (buang && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: buatAppBarForm(
          judul,
          ikon: ikon,
          aksi: aksi,
          onTutup: onTutup ?? () => _tutup(context),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: isi),
            if (bawah != null) ...[
              const Divider(height: 1),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: JarakApp.tepiHalaman,
                    vertical: JarakApp.j8,
                  ),
                  child: bawah,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
