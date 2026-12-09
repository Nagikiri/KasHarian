import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_bar_form.dart';
import 'dialog_konfirmasi_hapus.dart';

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

class HalamanForm extends StatelessWidget {
  final String judul;
  final IconData? ikon;
  final List<Widget>? aksi;
  final Widget isi;
  final Widget? bawah;
  final bool adaPerubahan;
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

  Future<void> _tutup(BuildContext context) async {
    if (adaPerubahan && !await konfirmasiBuangIsian(context)) return;
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Tanya dulu sebelum menutup
    return PopScope(
      canPop: !adaPerubahan,
      onPopInvokedWithResult: (sudahKembali, hasil) async {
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
