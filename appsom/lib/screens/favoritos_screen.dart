import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/theme/app_colors.dart';
import '../widgets/estado_tela.dart';
import '../widgets/filme_card.dart';
import 'detalhes_filme_screen.dart';

/// Filmes favoritados pelo usuário, salvos na conta (`/api/favoritos/`).
class FavoritosScreen extends StatelessWidget {
  const FavoritosScreen({super.key, required this.aoExplorar});

  /// Leva o usuário para o catálogo quando a lista está vazia.
  final VoidCallback aoExplorar;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).favoritos;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.carregando && !controller.carregouUmaVez) {
          return const CarregandoTela(mensagem: 'Carregando seus favoritos...');
        }
        if (controller.erro != null && !controller.carregouUmaVez) {
          return EstadoMensagem.erro(
            erro: controller.erro!,
            aoTentarNovamente: controller.carregar,
          );
        }
        final favoritos = controller.favoritos;
        if (favoritos.isEmpty) {
          return EstadoMensagem(
            icone: Icons.favorite_border_rounded,
            titulo: 'Sua lista está vazia',
            mensagem:
                'Toque no coração de um filme para salvá-lo e assistir depois.',
            textoBotao: 'Explorar catálogo',
            aoPressionar: aoExplorar,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.carregar,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: favoritos.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, indice) {
                  if (indice == 0) {
                    return Text(
                      favoritos.length == 1
                          ? '1 filme salvo na sua conta'
                          : '${favoritos.length} filmes salvos na sua conta',
                      style: const TextStyle(color: AppColors.textoSecundario),
                    );
                  }
                  final filme = favoritos[indice - 1].filme;
                  final tag = 'favoritos-${filme.id}';
                  return FilmeCard(
                    filme: filme,
                    heroTag: tag,
                    aoTocar: () => abrirDetalhes(context, filme, heroTag: tag),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
