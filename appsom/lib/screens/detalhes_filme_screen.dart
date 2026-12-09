import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/theme/app_colors.dart';
import '../models/filme.dart';
import '../widgets/botao_gradiente.dart';
import '../widgets/favorito_botao.dart';
import '../widgets/info_filme.dart';
import '../widgets/poster_imagem.dart';

/// Abre a tela de detalhes do [filme].
void abrirDetalhes(BuildContext context, Filme filme, {String? heroTag}) {
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => DetalhesFilmeScreen(filme: filme, heroTag: heroTag),
  ));
}

/// Pôster grande, informações, sinopse e botão de favoritar.
class DetalhesFilmeScreen extends StatelessWidget {
  const DetalhesFilmeScreen({super.key, required this.filme, this.heroTag});

  final Filme filme;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final largura = MediaQuery.sizeOf(context).width;
    final alturaPoster = (largura * 1.2).clamp(360.0, 560.0);
    final favoritos = AppScope.of(context).favoritos;

    final poster = PosterImagem(
      url: filme.imagem,
      titulo: filme.titulo,
      raio: 0,
      largura: double.infinity,
      altura: alturaPoster,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: alturaPoster,
            backgroundColor: AppColors.fundo,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: CircleAvatar(
                backgroundColor: AppColors.vidro,
                child: BackButton(onPressed: () => Navigator.of(context).pop()),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.vidro,
                  child: FavoritoBotao(filme: filme),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  heroTag == null ? poster : Hero(tag: heroTag!, child: poster),
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: AppColors.sombraPoster),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (filme.genero.isNotEmpty)
                        Text(
                          filme.genero.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.rosa,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            fontSize: 12,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        filme.titulo,
                        style: textos.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _Etiqueta(
                            icone: Icons.schedule_rounded,
                            titulo: 'Duração',
                            valor: filme.duracaoFormatada,
                          ),
                          _Etiqueta(
                            icone: Icons.calendar_today_rounded,
                            titulo: 'Lançamento',
                            valor: filme.anoTexto,
                          ),
                          _Etiqueta(
                            icone: Icons.star_rounded,
                            titulo: 'Nota',
                            valor: filme.nota == null
                                ? 'Sem nota'
                                : '${filme.notaTexto} / 5',
                            cor: AppColors.dourado,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AvaliacaoEstrelas(nota: filme.nota, tamanho: 26),
                      const SizedBox(height: 24),
                      Text(
                        'Sinopse',
                        style: textos.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        filme.sinopse.isEmpty
                            ? 'Sinopse ainda não disponível para este filme.'
                            : filme.sinopse,
                        style: const TextStyle(
                          color: AppColors.textoSecundario,
                          height: 1.55,
                        ),
                      ),
                      const SizedBox(height: 28),
                      ListenableBuilder(
                        listenable: favoritos,
                        builder: (context, _) {
                          final ativo = favoritos.ehFavorito(filme);
                          return BotaoGradiente(
                            texto: ativo
                                ? 'Remover dos favoritos'
                                : 'Adicionar aos favoritos',
                            icone: ativo
                                ? Icons.heart_broken_rounded
                                : Icons.favorite_rounded,
                            carregando: favoritos.processando(filme),
                            aoPressionar: () =>
                                FavoritoBotao.alternar(context, filme),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({
    required this.icone,
    required this.titulo,
    required this.valor,
    this.cor = AppColors.texto,
  });

  final IconData icone;
  final String titulo;
  final String valor;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cartao,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borda),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, color: cor, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  color: AppColors.textoApagado,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                valor,
                style: TextStyle(color: cor, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
