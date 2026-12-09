import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class LingkaranSimbol extends StatelessWidget {
  final String simbol;
  final double ukuran;
  final bool redup;
  final Color warnaLatar;

  const LingkaranSimbol({
    super.key,
    required this.simbol,
    this.ukuran = 28,
    this.redup = false,
    this.warnaLatar = WarnaApp.aksenLembut,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      padding: const EdgeInsets.all(JarakApp.j4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: redup ? WarnaApp.latarSeksi : warnaLatar,
        shape: BoxShape.circle,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          simbol,
          style: TeksApp.tombolKecil.copyWith(
            color: redup ? WarnaApp.teksRedup : WarnaApp.primer,
          ),
        ),
      ),
    );
  }
}
