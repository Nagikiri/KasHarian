import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/app_data.dart';
import '../models/wishlist.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/privasi.dart';
import 'baris_detail.dart';
import 'dialog_konfirmasi_hapus.dart';
import 'halaman_input_nominal.dart';
import 'ikon_bulat.dart';
import 'progress_tipis.dart';
import 'tombol_utama.dart';

Future<void> bukaDetailImpian(BuildContext context, WishlistItem impian) async {
  bool? tabung = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => SheetDetailImpian(impian: impian),
  );
  if (tabung != true || !context.mounted) return;
  bukaInputNominal(
    context,
    judul: 'Nabung untuk ${impian.nama}',
    ikon: LucideIcons.piggyBank,
    onSimpan: (nominal) {
      int disimpan = AppData.tambahTabunganWishlist(impian, nominal);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${formatRupiah(disimpan)} ditabung ke ${impian.nama}'),
        ),
      );
    },
  );
}

class SheetDetailImpian extends StatelessWidget {
  final WishlistItem impian;

  const SheetDetailImpian({super.key, required this.impian});

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final navigator = Navigator.of(context);
    bool? hapus = await showDialog<bool>(
      context: context,
      builder: (context) => const DialogKonfirmasiHapus(
        judul: 'Hapus impian ini?',
        pesan: 'Tabungan yang sudah tercatat tidak ikut dihapus.',
      ),
    );
    if (hapus != true) return;
    AppData.hapusWishlist(impian);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    double persen = AppData.persenImpian(impian);
    bool tercapai = impian.terkumpulIdr >= impian.targetIdr;
    int estimasi = AppData.estimasiBulanWishlist(impian);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          JarakApp.tepiHalaman,
          JarakApp.j24,
          JarakApp.tepiHalaman,
          JarakApp.j16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: IkonBulat(ikon: impian.ikon, ukuran: 56)),
            const SizedBox(height: JarakApp.j12),
            Text(
              impian.nama,
              style: TeksApp.judulHalaman,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: JarakApp.j16),
            BarisDetail(label: 'Kategori', nilai: impian.kategori),
            const Divider(height: 1),
            if (impian.mataUang != 'IDR') ...[
              BarisDetail(
                label: 'Harga valas',
                nilai: nominalTersembunyi()
                    ? '${impian.mataUang} ••••••'
                    : '${impian.mataUang} ${formatTitik(impian.hargaAsing)}',
              ),
              const Divider(height: 1),
            ],
            BarisDetail(label: 'Target', nilai: rupiahTampil(impian.targetIdr)),
            const Divider(height: 1),
            BarisDetail(
              label: 'Terkumpul',
              nilai: rupiahTampil(impian.terkumpulIdr),
            ),
            const Divider(height: 1),
            tercapai
                ? const BarisDetail(label: 'Status', nilai: 'Target tercapai')
                : BarisDetail(
                    label: 'Estimasi',
                    nilai: estimasi > 0
                        ? formatEstimasiBulan(estimasi)
                        : 'Belum ada kantong Tabungan',
                  ),
            const SizedBox(height: JarakApp.j12),
            ProgressTipis(persen: persen, pakaiWarnaStatus: false, tebal: 8),
            const SizedBox(height: JarakApp.j24),
            if (!tercapai)
              TombolUtama(
                teks: 'Tambah tabungan',
                onTekan: () => Navigator.pop(context, true),
              ),
            TextButton(
              onPressed: () => _konfirmasiHapus(context),
              child: Text(
                'Hapus impian',
                style: TeksApp.tombolKecil.copyWith(color: WarnaApp.bahaya),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
