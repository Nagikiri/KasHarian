import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../utils/privasi.dart';

class LabelSumbuTren extends StatelessWidget {
  final double posisi;
  final TitleMeta meta;

  const LabelSumbuTren({super.key, required this.posisi, required this.meta});

  @override
  Widget build(BuildContext context) {
    bool kosong = posisi == 0 || nominalTersembunyi();
    return SideTitleWidget(
      meta: meta,
      space: JarakApp.j8,
      child: Text(
        kosong ? '' : formatRingkas(posisi.round()),
        style: TeksApp.mini,
      ),
    );
  }
}
