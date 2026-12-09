import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/formatadores.dart';
import 'rotas.dart';

/// Dados da conta, resumo dos favoritos e botão de sair.
class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  Future<void> _sair(BuildContext context) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text(
          'Seus favoritos continuam salvos e voltam quando você entrar de novo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmou != true || !context.mounted) return;
    final dependencias = AppScope.of(context);
    await dependencias.sessao.logout();
    dependencias.favoritos.limpar();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(Rotas.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final dependencias = AppScope.of(context);
    final usuario = dependencias.sessao.usuario;
    final nome = usuario?.nomeExibicao ?? 'Visitante';
    final textos = Theme.of(context).textTheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.gradientePorDoSol,
                ),
                alignment: Alignment.center,
                child: Text(
                  iniciais(nome),
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              nome,
              textAlign: TextAlign.center,
              style:
                  textos.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            if (usuario != null)
              Text(
                '@${usuario.username}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textoSecundario),
              ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  if ((usuario?.email ?? '').isNotEmpty)
                    ListTile(
                      leading: const Icon(Icons.mail_outline_rounded,
                          color: AppColors.rosa),
                      title: const Text('E-mail'),
                      subtitle: Text(usuario!.email),
                    ),
                  ListenableBuilder(
                    listenable: dependencias.favoritos,
                    builder: (context, _) => ListTile(
                      leading: const Icon(Icons.favorite_rounded,
                          color: AppColors.rosa),
                      title: const Text('Favoritos'),
                      subtitle: Text(
                        '${dependencias.favoritos.favoritos.length} filme(s) na sua lista',
                      ),
                    ),
                  ),
                  ListTile(
                    leading:
                        const Icon(Icons.dns_outlined, color: AppColors.rosa),
                    title: const Text('Servidor'),
                    subtitle: Text(
                      dependencias.api.baseUrl,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () => _sair(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.erro,
                side: BorderSide(color: AppColors.erro.withValues(alpha: 0.6)),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sair da conta'),
            ),
            const SizedBox(height: 24),
            const Text(
              'ViceFlix • Situação de Aprendizagem Mange Flix\n'
              'Flutter + Django REST Framework',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textoApagado, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
