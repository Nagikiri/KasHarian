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

class HalamanImpianBaru extends StatefulWidget {
  const HalamanImpianBaru({super.key});

  @override
  State<HalamanImpianBaru> createState() => _HalamanImpianBaruState();
}

class _HalamanImpianBaruState extends State<HalamanImpianBaru> {
  KategoriItem? _kategori;
  bool _diIsian = false;
  bool _adaIsian = false;

  void _pilihKategori(KategoriItem kategori) {
    setState(() {
      _kategori = kategori;
      _diIsian = true;
    });
  }

  Future<void> _kembali(bool sudahKembali) async {
    if (sudahKembali) return;
    if (_diIsian) {
      setState(() => _diIsian = false);
      return;
    }
    bool buang = await konfirmasiBuangIsian(context);
    if (buang && mounted) Navigator.pop(context);
  }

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
