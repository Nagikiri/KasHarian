import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GridKalender extends StatelessWidget {
  final List<Widget> daftarSel;

  const GridKalender({super.key, required this.daftarSel});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: KalenderApp.tinggiGrid,
      child: GridView(
        padding: const EdgeInsets.symmetric(horizontal: KalenderApp.tepiGrid),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisExtent: KalenderApp.tinggiGrid / 4,
        ),
        children: daftarSel,
      ),
    );
  }
}
