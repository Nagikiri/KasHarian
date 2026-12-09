import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BlokDaftar extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double jarakAtas;

  const BlokDaftar({
    super.key,
    required this.child,
    this.jarakAtas = JarakApp.antarKartu,
    this.padding = const EdgeInsets.fromLTRB(
      JarakApp.tepiHalaman,
      JarakApp.j16,
      JarakApp.tepiHalaman,
      JarakApp.j24,
    ),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: jarakAtas),
      child: Material(
        color: WarnaApp.latar,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
