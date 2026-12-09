import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class TepiKartu extends StatelessWidget {
  final Widget child;

  const TepiKartu({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        JarakApp.tepiKartu,
        JarakApp.antarKartu,
        JarakApp.tepiKartu,
        0,
      ),
      child: child,
    );
  }
}
