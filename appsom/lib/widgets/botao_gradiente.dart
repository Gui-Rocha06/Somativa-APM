import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Botão principal com o gradiente de pôr do sol (#E8729B → #FFB773).
/// Mostra um indicador de carregamento enquanto [carregando] for `true`.
class BotaoGradiente extends StatelessWidget {
  const BotaoGradiente({
    super.key,
    required this.texto,
    required this.aoPressionar,
    this.carregando = false,
    this.icone,
  });

  final String texto;
  final VoidCallback? aoPressionar;
  final bool carregando;
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    final habilitado = aoPressionar != null && !carregando;

    return Semantics(
      button: true,
      enabled: habilitado,
      label: carregando ? '$texto, carregando' : texto,
      excludeSemantics: true,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: aoPressionar == null ? 0.5 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppColors.gradienteBotao,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.rosa.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: habilitado ? aoPressionar : null,
              child: SizedBox(
                height: 54,
                child: Center(
                  child: carregando
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.6,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icone != null) ...[
                              Icon(icone, color: Colors.white, size: 22),
                              const SizedBox(width: 8),
                            ],
                            Text(
                              texto,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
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
