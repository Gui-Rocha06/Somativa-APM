import 'dart:async';

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/theme/app_colors.dart';
import '../models/filme.dart';
import '../services/api_exception.dart';
import '../widgets/estado_tela.dart';
import '../widgets/filme_card.dart';
import '../widgets/info_filme.dart';
import '../widgets/poster_imagem.dart';
import 'detalhes_filme_screen.dart';

/// Tela de filmes (requisito M): consulta `GET /api/filmes/` e mostra cada
/// filme com pôster, título, duração, ano de lançamento e nota.
///
/// A lista é buscada na API sempre que a tela é criada (inclusive depois de
/// reiniciar o app) e pode ser atualizada puxando a lista para baixo.
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key});

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  List<Filme> _filmes = const [];
  bool _carregando = true;
  ApiException? _erro;
  bool _iniciou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_iniciou) {
      _iniciou = true;
      _carregarFilmes();
    }
  }

  Future<void> _carregarFilmes() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final filmes = await AppScope.of(context).filmes.listar();
      if (!mounted) return;
      setState(() => _filmes = filmes);
    } on ApiException catch (erro) {
      if (!mounted) return;
      setState(() => _erro = erro);
      if (_filmes.isNotEmpty) {
        // Já havia filmes na tela: mantém a lista e só avisa.
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(erro.mensagem)));
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  /// Os mais bem avaliados aparecem no carrossel "Filmes em Destaque".
  List<Filme> get _destaques {
    final ordenados = [..._filmes]
      ..sort((a, b) => (b.nota ?? 0).compareTo(a.nota ?? 0));
    return ordenados.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando && _filmes.isEmpty) {
      return const CarregandoTela(mensagem: 'Buscando filmes no servidor...');
    }
    if (_erro != null && _filmes.isEmpty) {
      return EstadoMensagem.erro(
        erro: _erro!,
        aoTentarNovamente: _carregarFilmes,
      );
    }
    if (_filmes.isEmpty) {
      return EstadoMensagem(
        icone: Icons.movie_filter_outlined,
        titulo: 'Nenhum filme por aqui',
        mensagem: 'O catálogo ainda está vazio. Volte mais tarde!',
        textoBotao: 'Atualizar',
        aoPressionar: _carregarFilmes,
      );
    }

    final usuario = AppScope.of(context).sessao.usuario;
    final textos = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: _carregarFilmes,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: _filmes.length + 1,
            itemBuilder: (context, indice) {
              if (indice == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Olá, ${usuario?.nomeExibicao ?? 'cinéfilo'}!',
                      style: textos.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'O que vamos assistir hoje em Vice City?',
                      style: TextStyle(color: AppColors.textoSecundario),
                    ),
                    const SizedBox(height: 20),
                    _TituloSecao(titulo: 'Filmes em Destaque'),
                    const SizedBox(height: 12),
                    _CarrosselDestaques(filmes: _destaques),
                    const SizedBox(height: 26),
                    _TituloSecao(
                      titulo: 'Catálogo de Filmes',
                      complemento: '${_filmes.length} filmes',
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              }
              final filme = _filmes[indice - 1];
              final tag = 'inicio-${filme.id ?? filme.titulo}';
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: FilmeCard(
                  filme: filme,
                  heroTag: tag,
                  aoTocar: () => abrirDetalhes(context, filme, heroTag: tag),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TituloSecao extends StatelessWidget {
  const _TituloSecao({required this.titulo, this.complemento});

  final String titulo;
  final String? complemento;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            gradient: AppColors.gradienteBotao,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            titulo,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (complemento != null)
          Text(
            complemento!,
            style: const TextStyle(
              color: AppColors.textoSecundario,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

/// Banner deslizante com os filmes mais bem avaliados.
class _CarrosselDestaques extends StatefulWidget {
  const _CarrosselDestaques({required this.filmes});

  final List<Filme> filmes;

  @override
  State<_CarrosselDestaques> createState() => _CarrosselDestaquesState();
}

class _CarrosselDestaquesState extends State<_CarrosselDestaques> {
  final _paginas = PageController(viewportFraction: 0.92);
  Timer? _rotacao;
  int _atual = 0;

  @override
  void initState() {
    super.initState();
    _rotacao = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!_paginas.hasClients || widget.filmes.length < 2) return;
      final proxima = (_atual + 1) % widget.filmes.length;
      _paginas.animateToPage(
        proxima,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _rotacao?.cancel();
    _paginas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 210,
          child: PageView.builder(
            controller: _paginas,
            padEnds: false,
            itemCount: widget.filmes.length,
            onPageChanged: (pagina) => setState(() => _atual = pagina),
            itemBuilder: (context, indice) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _BannerDestaque(filme: widget.filmes[indice]),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.filmes.length, (indice) {
            final ativo = indice == _atual;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: ativo ? 22 : 7,
              height: 7,
              decoration: BoxDecoration(
                gradient: ativo ? AppColors.gradienteBotao : null,
                color: ativo ? null : AppColors.borda,
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _BannerDestaque extends StatelessWidget {
  const _BannerDestaque({required this.filme});

  final Filme filme;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => abrirDetalhes(context, filme),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PosterImagem(url: filme.imagem, titulo: filme.titulo, raio: 0),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0x00120B24), Color(0xE6120B24)],
                  stops: [0.25, 1],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: AppColors.gradienteBotao,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'DESTAQUE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filme.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      shadows: const [
                        Shadow(color: Colors.black54, blurRadius: 8),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  LinhaInfoFilme(filme: filme),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
