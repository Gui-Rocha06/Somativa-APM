import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Pôster do filme carregado da internet.
///
/// Enquanto baixa, mostra um quadro com indicador de carregamento; se o link
/// estiver quebrado, mostra um pôster genérico com o título.
class PosterImagem extends StatelessWidget {
  const PosterImagem({
    super.key,
    required this.url,
    required this.titulo,
    this.largura,
    this.altura,
    this.raio = 12,
    this.ajuste = BoxFit.cover,
  });

  final String url;
  final String titulo;
  final double? largura;
  final double? altura;
  final double raio;
  final BoxFit ajuste;

  @override
  Widget build(BuildContext context) {
    final conteudo = url.isEmpty
        ? _PosterGenerico(titulo: titulo)
        : Image.network(
            url,
            width: largura,
            height: altura,
            fit: ajuste,
            semanticLabel: 'Pôster de $titulo',
            loadingBuilder: (context, child, progresso) {
              if (progresso == null) return child;
              final total = progresso.expectedTotalBytes;
              return _Carregando(
                valor: total == null
                    ? null
                    : progresso.cumulativeBytesLoaded / total,
              );
            },
            errorBuilder: (context, erro, pilha) =>
                _PosterGenerico(titulo: titulo),
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(raio),
      child: SizedBox(width: largura, height: altura, child: conteudo),
    );
  }
}

class _Carregando extends StatelessWidget {
  const _Carregando({this.valor});

  final double? valor;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.cartaoElevado,
      alignment: Alignment.center,
      child: SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2, value: valor),
      ),
    );
  }
}

class _PosterGenerico extends StatelessWidget {
  const _PosterGenerico({required this.titulo});

  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.cartaoElevado, Color(0xFF4A2357)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.movie_filter_rounded,
              color: AppColors.rosa, size: 30),
          const SizedBox(height: 6),
          Flexible(
            child: Text(
              titulo,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textoSecundario,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
