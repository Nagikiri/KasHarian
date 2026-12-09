import 'package:flutter/material.dart';

import '../main.dart';
import '../models/app_data.dart';
import '../models/kategori.dart';
import 'grid_kategori.dart';
import 'halaman_form.dart';
import 'isian_impian.dart';

Future<void> bukaSheetImpianBaru(BuildContext context) {
  return Navigator.push(
    context,
    buatTransisiHalaman(const HalamanImpianBaru()),
  );
}

// Dua langkah: pilih kategori impian, lalu isi harga dan nama.
class HalamanImpianBaru extends StatefulWidget {
  const HalamanImpianBaru({super.key});

  @override
  State<HalamanImpianBaru> createState() => _HalamanImpianBaruState();
}

class _HalamanImpianBaruState extends State<HalamanImpianBaru> {
  KategoriItem? _kategori;
  bool _diIsian = false;
  // Hanya nama atau harga yang dihitung isian. Memilih kategori saja belum.
  bool _adaIsian = false;

  void _pilihKategori(KategoriItem kategori) {
    setState(() {
      _kategori = kategori;
      _diIsian = true;
    });
  }

  // Tombol kembali di langkah 2 kembali ke langkah 1. Di langkah 1 baru ditanya kalau nama atau harga sudah diisi.
  Future<void> _kembali(bool sudahKembali) async {
    if (sudahKembali) return;
    if (_diIsian) {
      setState(() => _diIsian = false);
      return;
    }
    bool buang = await konfirmasiBuangIsian(context);
    if (buang && mounted) Navigator.pop(context);
  }

  // X di kedua langkah selalu menutup seluruh halaman, dengan konfirmasi kalau nama atau harga sudah diisi.
  Future<void> _tutup() async {
    if (_adaIsian && !await konfirmasiBuangIsian(context)) return;
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    KategoriItem? kategori = _kategori;

    return PopScope(
      canPop: !_diIsian && !_adaIsian,
      onPopInvokedWithResult: (sudahKembali, hasil) => _kembali(sudahKembali),
      // IndexedStack menjaga isian tetap ada saat pengguna kembali mengganti kategori.
      child: IndexedStack(
        index: _diIsian ? 1 : 0,
        children: [
          HalamanForm(
            judul: 'Impian baru',
            onTutup: _tutup,
            isi: GridKategori(
              daftar: AppData.kategoriImpian,
              terpilih: _kategori,
              onPilih: _pilihKategori,
            ),
          ),
          if (kategori != null)
            IsianImpian(
              kategori: kategori,
              onGanti: () => setState(() => _diIsian = false),
              onTutup: _tutup,
              onPerubahan: (ada) => setState(() => _adaIsian = ada),
            ),
        ],
      ),
    );
  }
}
