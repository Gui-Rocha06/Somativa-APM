import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../services/api_exception.dart';

/// Indicador de carregamento centralizado, com texto.
class CarregandoTela extends StatelessWidget {
  const CarregandoTela({super.key, this.mensagem = 'Carregando...'});

  final String mensagem;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            mensagem,
            style: const TextStyle(color: AppColors.textoSecundario),
          ),
        ],
      ),
    );
  }
}

/// Mensagem de tela cheia para erros e listas vazias, com ação opcional.
class EstadoMensagem extends StatelessWidget {
  const EstadoMensagem({
    super.key,
    required this.icone,
    required this.titulo,
    required this.mensagem,
    this.textoBotao,
    this.aoPressionar,
    this.corIcone = AppColors.rosa,
  });

  /// Atalho para erros da API (sem conexão, servidor fora do ar...).
  factory EstadoMensagem.erro({
    Key? key,
    required ApiException erro,
    required VoidCallback aoTentarNovamente,
  }) =>
      EstadoMensagem(
        key: key,
        icone: erro.semConexao
            ? Icons.wifi_off_rounded
            : Icons.error_outline_rounded,
        titulo: erro.semConexao
            ? 'Sem conexão com o servidor'
            : 'Não foi possível carregar',
        mensagem: erro.mensagem,
        textoBotao: 'Tentar novamente',
        aoPressionar: aoTentarNovamente,
        corIcone: AppColors.erro,
      );

  final IconData icone;
  final String titulo;
  final String mensagem;
  final String? textoBotao;
  final VoidCallback? aoPressionar;
  final Color corIcone;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: corIcone.withValues(alpha: 0.12),
                ),
                child: Icon(icone, size: 42, color: corIcone),
              ),
              const SizedBox(height: 20),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                mensagem,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textoSecundario,
                  height: 1.4,
                ),
              ),
              if (textoBotao != null && aoPressionar != null) ...[
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: aoPressionar,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(textoBotao!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Caixa de aviso dentro de formulários (erro de login, cadastro...).
class AvisoErro extends StatelessWidget {
  const AvisoErro({super.key, required this.mensagem, this.semConexao = false});

  final String mensagem;
  final bool semConexao;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.erro.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.erro.withValues(alpha: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              semConexao ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
              color: AppColors.erro,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                mensagem,
                style: const TextStyle(color: AppColors.texto, height: 1.35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
