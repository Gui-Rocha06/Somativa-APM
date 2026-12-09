import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/theme/app_colors.dart';
import '../models/filme.dart';
import '../services/api_exception.dart';

/// Coração que adiciona ou remove o filme dos favoritos da conta.
class FavoritoBotao extends StatelessWidget {
  const FavoritoBotao({super.key, required this.filme, this.tamanho = 24});

  final Filme filme;
  final double tamanho;

  static Future<void> alternar(BuildContext context, Filme filme) async {
    final favoritos = AppScope.of(context).favoritos;
    final mensageiro = ScaffoldMessenger.of(context);
    try {
      final adicionado = await favoritos.alternar(filme);
      mensageiro
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(adicionado
              ? '"${filme.titulo}" foi adicionado aos favoritos.'
              : '"${filme.titulo}" saiu dos favoritos.'),
        ));
    } on ApiException catch (erro) {
      mensageiro
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(erro.mensagem)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final favoritos = AppScope.of(context).favoritos;
    return ListenableBuilder(
      listenable: favoritos,
      builder: (context, _) {
        final ativo = favoritos.ehFavorito(filme);
        if (favoritos.processando(filme)) {
          return SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: SizedBox(
                width: tamanho * 0.75,
                height: tamanho * 0.75,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }
        return IconButton(
          tooltip: ativo ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
          onPressed: () => alternar(context, filme),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animacao) =>
                ScaleTransition(scale: animacao, child: child),
            child: Icon(
              ativo ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(ativo),
              size: tamanho,
              color: ativo ? AppColors.rosa : AppColors.textoSecundario,
            ),
          ),
        );
      },
    );
  }
}
