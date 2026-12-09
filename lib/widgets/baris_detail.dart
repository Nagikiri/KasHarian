import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BarisDetail extends StatelessWidget {
  final String label;
  final String nilai;

  const BarisDetail({super.key, required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: JarakApp.j12),
      child: Row(
        children: [
          Text(label, style: TeksApp.kecil),
          const SizedBox(width: JarakApp.j16),
          Expanded(
            child: Text(nilai, style: TeksApp.isi, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}
