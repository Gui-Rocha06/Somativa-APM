import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/filme.dart';

/// Ícone + texto pequeno (duração, ano, nota).
class InfoFilme extends StatelessWidget {
  const InfoFilme({
    super.key,
    required this.icone,
    required this.texto,
    this.cor = AppColors.textoSecundario,
    this.rotulo,
  });

  final IconData icone;
  final String texto;
  final Color cor;

  /// Texto lido pelo leitor de tela, por exemplo "Duração: 2h".
  final String? rotulo;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: rotulo ?? texto,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 15, color: cor),
          const SizedBox(width: 4),
          Text(
            texto,
            style: TextStyle(
              color: cor,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Linha com duração, ano de lançamento e nota do filme.
class LinhaInfoFilme extends StatelessWidget {
  const LinhaInfoFilme({super.key, required this.filme});

  final Filme filme;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        InfoFilme(
          icone: Icons.schedule_rounded,
          texto: filme.duracaoFormatada,
          rotulo: 'Duração: ${filme.duracaoFormatada}',
        ),
        InfoFilme(
          icone: Icons.calendar_today_rounded,
          texto: filme.anoTexto,
          rotulo: 'Ano de lançamento: ${filme.anoTexto}',
        ),
        InfoFilme(
          icone: Icons.star_rounded,
          texto: filme.nota == null ? 'Sem nota' : '${filme.notaTexto}/5',
          cor: AppColors.dourado,
          rotulo:
              filme.nota == null ? 'Sem nota' : 'Nota ${filme.notaTexto} de 5',
        ),
      ],
    );
  }
}

/// Cinco estrelas preenchidas de acordo com a nota (1 a 5).
class AvaliacaoEstrelas extends StatelessWidget {
  const AvaliacaoEstrelas({super.key, required this.nota, this.tamanho = 20});

  final double? nota;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final valor = (nota ?? 0).clamp(0, 5);
    return Semantics(
      label: nota == null ? 'Sem nota' : 'Nota $valor de 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (indice) {
          final IconData icone;
          if (valor >= indice + 1) {
            icone = Icons.star_rounded;
          } else if (valor > indice) {
            icone = Icons.star_half_rounded;
          } else {
            icone = Icons.star_outline_rounded;
          }
          return Icon(icone, size: tamanho, color: AppColors.dourado);
        }),
      ),
    );
  }
}
