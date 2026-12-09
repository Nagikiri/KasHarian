import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class KartuBagian extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Widget? judul;

  const KartuBagian({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(JarakApp.dalamKartu),
    this.judul,
  });

  @override
  Widget build(BuildContext context) {
    BorderRadius sudut = BorderRadius.circular(RadiusApp.kartu);
    Widget isi = judul == null
        ? child
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              judul!,
              const SizedBox(height: JarakApp.j12),
              child,
            ],
          );

    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: sudut, boxShadow: bayanganKartu),
      child: Material(
        color: WarnaApp.latar,
        borderRadius: sudut,
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: isi),
      ),
    );
  }
}
