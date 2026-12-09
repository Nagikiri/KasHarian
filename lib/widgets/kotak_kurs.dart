import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/mata_uang.dart';
import '../theme/app_theme.dart';
import '../utils/format_ribuan.dart';
import 'lingkaran_simbol.dart';

class KotakKurs extends StatelessWidget {
  final MataUang mataUang;
  final Color warnaLatar;
  final Color warnaAngka;
  final String angka;
  final TextEditingController? controller;
  final VoidCallback? onUbah;
  final VoidCallback? onPilih;

  const KotakKurs({
    super.key,
    required this.mataUang,
    required this.warnaLatar,
    required this.warnaAngka,
    this.angka = '',
    this.controller,
    this.onUbah,
    this.onPilih,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(JarakApp.j16),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(RadiusApp.input),
      ),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _bangunAngka(),
              ),
            ),
            const SizedBox(width: JarakApp.j12),
            _bangunPemilih(),
          ],
        ),
      ),
    );
  }

  Widget _bangunAngka() {
    TextStyle gaya = TeksApp.angkaBesar.copyWith(color: warnaAngka);
    TextEditingController? isian = controller;
    if (isian == null) return Text(angka, style: gaya);
    return IntrinsicWidth(
      child: TextField(
        controller: isian,
        keyboardType: TextInputType.number,
        inputFormatters: [FormatRibuan()],
        style: gaya,
        decoration: InputDecoration(
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          hintText: '0',
          hintStyle: gaya.copyWith(color: WarnaApp.teksRedup),
        ),
        onChanged: (_) => onUbah?.call(),
      ),
    );
  }

  Widget _bangunPemilih() {
    return GestureDetector(
      onTap: onPilih,
      child: Row(
        children: [
          LingkaranSimbol(simbol: mataUang.simbol, warnaLatar: WarnaApp.latar),
          const SizedBox(width: JarakApp.j8),
          Text(mataUang.kode, style: TeksApp.tombolKecil),
          if (onPilih != null)
            const Icon(
              LucideIcons.chevronDown,
              size: 16,
              color: WarnaApp.teksKedua,
            )
          else
            const SizedBox(width: 16),
        ],
      ),
    );
  }
}
