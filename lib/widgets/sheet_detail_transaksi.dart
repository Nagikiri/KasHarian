import 'package:flutter/material.dart';

import '../main.dart';
import '../models/app_data.dart';
import '../models/transaksi.dart';
import '../screens/tambah_transaksi_screen.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'aksi_detail_transaksi.dart';
import 'baris_detail.dart';
import 'baris_transaksi.dart';
import 'dialog_konfirmasi_hapus.dart';
import 'ikon_bulat.dart';

void bukaDetailTransaksi(BuildContext context, CatatanTransaksi transaksi) {
  showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => SheetDetailTransaksi(transaksi: transaksi),
  );
}

class SheetDetailTransaksi extends StatelessWidget {
  final CatatanTransaksi transaksi;

  const SheetDetailTransaksi({super.key, required this.transaksi});

  String get _tipe => transaksi.isPemasukan
      ? 'Pemasukan'
      : (transaksi.isTransfer ? 'Pindah' : 'Pengeluaran');

  bool get _bisaDiubah {
    if (transaksi.isTransfer) return true;
    int tipe = transaksi.isPemasukan ? 1 : 0;
    return AppData.kategoriTipe(tipe).any((k) => k.nama == transaksi.kategori);
  }

  void _bukaUbah(BuildContext context) {
    final navigator = Navigator.of(context)..pop();
    navigator.push(
      buatTransisiHalaman(TambahTransaksiScreen(transaksiLama: transaksi)),
    );
  }

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final pesan = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    bool? hapus = await showDialog<bool>(
      context: context,
      builder: (context) =>
          const DialogKonfirmasiHapus(judul: 'Hapus transaksi ini?'),
    );
    if (hapus != true) return;
    AppData.hapusTransaksi(transaksi);
    navigator.pop();
    pesan.showSnackBar(const SnackBar(content: Text('Transaksi dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          JarakApp.tepiHalaman,
          JarakApp.j24,
          JarakApp.tepiHalaman,
          JarakApp.j32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IkonBulat(ikon: transaksi.ikon, ukuran: 56),
            const SizedBox(height: JarakApp.j12),
            Text(
              BarisTransaksi.teksNominal(transaksi),
              style: TeksApp.angkaBesar.copyWith(
                color: BarisTransaksi.warnaNominal(transaksi),
              ),
            ),
            const SizedBox(height: JarakApp.j4),
            Text(
              transaksi.catatan,
              style: TeksApp.isi,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: JarakApp.j16),
            if (transaksi.isTransfer) ...[
              BarisDetail(label: 'Dari', nilai: transaksi.sumberDana),
              const Divider(height: 1),
              BarisDetail(label: 'Ke', nilai: transaksi.sumberTujuan ?? '-'),
            ] else ...[
              BarisDetail(label: 'Kategori', nilai: transaksi.kategori),
              const Divider(height: 1),
              BarisDetail(label: 'Dompet', nilai: transaksi.sumberDana),
            ],
            const Divider(height: 1),
            BarisDetail(label: 'Tipe', nilai: _tipe),
            const Divider(height: 1),
            BarisDetail(
              label: 'Tanggal',
              nilai: formatTanggalPanjang(transaksi.tanggal),
            ),
            const SizedBox(height: JarakApp.j16),
            AksiDetailTransaksi(
              asalOtomatis: AppData.asalOtomatis(transaksi),
              onUbah: _bisaDiubah ? () => _bukaUbah(context) : null,
              onHapus: () => _konfirmasiHapus(context),
            ),
          ],
        ),
      ),
    );
  }
}
