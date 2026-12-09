import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Fundo roxo com brilhos de pôr do sol (rosa e laranja) nos cantos.
class FundoPorDoSol extends StatelessWidget {
  const FundoPorDoSol({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: AppColors.fundo),
      child: Stack(
        children: [
          Positioned(
            top: -140,
            right: -120,
            child: _Brilho(cor: AppColors.rosa, tamanho: 340),
          ),
          Positioned(
            bottom: -160,
            left: -140,
            child: _Brilho(cor: AppColors.laranja, tamanho: 360),
          ),
          Positioned(
            top: 220,
            left: -160,
            child: _Brilho(cor: AppColors.roxoNeon, tamanho: 280),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _Brilho extends StatelessWidget {
  const _Brilho({required this.cor, required this.tamanho});

  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [cor.withValues(alpha: 0.28), cor.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
