import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SelKalender extends StatelessWidget {
  final String teks;
  final bool terpilih;
  final bool nonaktif;
  final bool sekarang;
  final VoidCallback onTekan;

  const SelKalender({
    super.key,
    required this.teks,
    required this.terpilih,
    required this.nonaktif,
    required this.sekarang,
    required this.onTekan,
  });

  @override
  Widget build(BuildContext context) {
    BorderSide tepi = sekarang && !terpilih
        ? const BorderSide(color: WarnaApp.primer)
        : BorderSide.none;

    return Center(
      child: SizedBox(
        height: KalenderApp.tinggiSel,
        child: Ink(
          decoration: ShapeDecoration(
            color: latarSel(terpilih),
            shape: StadiumBorder(side: tepi),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: nonaktif ? null : onTekan,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: JarakApp.j8),
              child: Center(
                widthFactor: 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    teks,
                    style: TeksApp.selKalender.copyWith(
                      color: warnaTeksSel(
                        terpilih: terpilih,
                        nonaktif: nonaktif,
                        sekarang: sekarang,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
