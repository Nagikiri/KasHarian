import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';

// Bagian bawah detail transaksi: tombol Ubah dan Hapus, atau kotak info kalau transaksinya dibuat otomatis.
class AksiDetailTransaksi extends StatelessWidget {
  // 'Impian' atau 'Utang' (dari AppData.asalOtomatis), null untuk transaksi biasa.
  final String? asalOtomatis;
  // null kalau transaksi tidak bisa diubah (kategorinya sudah dihapus), jadi hanya Hapus yang tampil.
  final VoidCallback? onUbah;
  final VoidCallback onHapus;

  const AksiDetailTransaksi({
    super.key,
    required this.asalOtomatis,
    required this.onUbah,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final String? asal = asalOtomatis;
    if (asal != null) return _bangunInfo(asal);
    final VoidCallback? ubah = onUbah;
    return Row(
      children: [
        if (ubah != null) ...[
          Expanded(
            child: _bangunTombol(
              'Ubah',
              LucideIcons.pencil,
              WarnaApp.latarSeksi,
              WarnaApp.primer,
              ubah,
            ),
          ),
          const SizedBox(width: JarakApp.j12),
        ],
        Expanded(
          child: _bangunTombol(
            'Hapus',
            LucideIcons.trash2,
            WarnaApp.peringatanLembut,
            WarnaApp.bahaya,
            onHapus,
          ),
        ),
      ],
    );
  }

  Widget _bangunTombol(
    String teks,
    IconData ikon,
    Color latar,
    Color warna,
    VoidCallback onTekan,
  ) {
    return Material(
      color: latar,
      borderRadius: BorderRadius.circular(RadiusApp.pill),
      child: InkWell(
        onTap: onTekan,
        borderRadius: BorderRadius.circular(RadiusApp.pill),
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(ikon, size: 18, color: warna),
              const SizedBox(width: JarakApp.j8),
              Text(teks, style: TeksApp.tombolKecil.copyWith(color: warna)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bangunInfo(String asal) {
    return Container(
      padding: const EdgeInsets.all(JarakApp.j12),
      decoration: BoxDecoration(
        color: WarnaApp.aksenLembut,
        borderRadius: BorderRadius.circular(RadiusApp.input),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.lock, size: 18, color: WarnaApp.primer),
          const SizedBox(width: JarakApp.j12),
          Expanded(
            child: Text(
              'Dibuat otomatis dari $asal. Tidak bisa diubah atau dihapus.',
              style: TeksApp.kecil.copyWith(color: WarnaApp.teksKedua),
            ),
          ),
        ],
      ),
    );
  }
}
