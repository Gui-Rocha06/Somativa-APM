import 'package:flutter/material.dart';

/// Logotipo do ViceFlix (sol, palmeiras e "VICE Flix").
class ViceFlixLogo extends StatelessWidget {
  const ViceFlixLogo({super.key, this.altura = 120});

  final double altura;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'ViceFlix',
      image: true,
      child: Image.asset(
        'assets/viceflix-logo.webp',
        height: altura,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
  }
}
