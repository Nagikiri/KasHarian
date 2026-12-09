import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';
import 'ikon_bulat.dart';

// Mengembalikan true lewat Navigator.pop kalau tombol kanan ditekan. Gayanya sama dengan DialogInfo.
// bahaya = false dipakai untuk konfirmasi yang bukan menghapus (misalnya Tandai lunas), jadi warnanya hijau.
class DialogKonfirmasiHapus extends StatelessWidget {
  final String judul;
  final String? pesan;
  final String labelTombol;
  final IconData ikon;
  final bool bahaya;

  const DialogKonfirmasiHapus({
    super.key,
    required this.judul,
    this.pesan,
    this.labelTombol = 'Hapus',
    this.ikon = LucideIcons.trash2,
    this.bahaya = true,
  });

  @override
  Widget build(BuildContext context) {
    Color warna = bahaya ? WarnaApp.bahaya : WarnaApp.primer;
    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IkonBulat(
            ikon: ikon,
            warnaLatar: bahaya
                ? WarnaApp.peringatanLembut
                : WarnaApp.aksenLembut,
            warnaIkon: warna,
          ),
          const SizedBox(height: JarakApp.j16),
          Text(judul, style: TeksApp.judulSeksi),
        ],
      ),
      content: pesan == null
          ? null
          : Text(
              pesan!,
              style: TeksApp.isi.copyWith(color: WarnaApp.teksKedua),
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            'Batal',
            style: TeksApp.tombolKecil.copyWith(color: WarnaApp.teksKedua),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            labelTombol,
            style: TeksApp.tombolKecil.copyWith(color: warna),
          ),
        ),
      ],
    );
  }
}
