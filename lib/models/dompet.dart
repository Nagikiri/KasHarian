import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'kategori.dart';

class Dompet {
  int? id;
  String nama;
  IconData ikon;
  int saldoAwal;

  Dompet({
    this.id,
    required this.nama,
    this.ikon = LucideIcons.wallet,
    this.saldoAwal = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'indeks_ikon': indeksIkon(ikon),
      'saldo_awal': saldoAwal,
    };
  }

  factory Dompet.fromMap(Map<String, dynamic> map) {
    return Dompet(
      id: map['id'],
      nama: map['nama'],
      ikon: ikonDariIndeks(map['indeks_ikon']),
      saldoAwal: map['saldo_awal'],
    );
  }
}
