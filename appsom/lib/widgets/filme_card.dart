import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/filme.dart';
import 'favorito_botao.dart';
import 'info_filme.dart';
import 'poster_imagem.dart';

/// Cartão de um filme na lista: pôster, título, duração, ano e nota.
class FilmeCard extends StatelessWidget {
  const FilmeCard({
    super.key,
    required this.filme,
    required this.aoTocar,
    this.heroTag,
  });

  final Filme filme;
  final VoidCallback aoTocar;

  /// Tag da animação do pôster até a tela de detalhes.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final poster = PosterImagem(
      url: filme.imagem,
      titulo: filme.titulo,
      largura: 92,
      altura: 138, // proporção 2:3
    );

    return Card(
      child: InkWell(
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heroTag == null ? poster : Hero(tag: heroTag!, child: poster),
              const SizedBox(width: 14),
              Expanded(
                child: SizedBox(
                  height: 138,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        filme.titulo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  height: 1.2,
                                ),
                      ),
                      if (filme.genero.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          filme.genero,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.rosa,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const Spacer(),
                      LinhaInfoFilme(filme: filme),
                      const SizedBox(height: 8),
                      AvaliacaoEstrelas(nota: filme.nota, tamanho: 17),
                      const SizedBox(height: 2),
                    ],
                  ),
                ),
              ),
              FavoritoBotao(filme: filme),
            ],
          ),
        ),
      ),
    );
  }
}
