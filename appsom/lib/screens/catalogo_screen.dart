import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/theme/app_colors.dart';
import '../models/filme.dart';
import '../services/api_exception.dart';
import '../widgets/estado_tela.dart';
import '../widgets/poster_imagem.dart';
import 'detalhes_filme_screen.dart';

/// Catálogo completo em grade, com busca por título e filtro por gênero.
class CatalogoScreen extends StatefulWidget {
  const CatalogoScreen({super.key});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final _busca = TextEditingController();
  List<Filme> _filmes = const [];
  bool _carregando = true;
  ApiException? _erro;
  String? _genero;
  bool _iniciou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_iniciou) {
      _iniciou = true;
      _carregar();
    }
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final filmes = await AppScope.of(context).filmes.listar();
      if (mounted) setState(() => _filmes = filmes);
    } on ApiException catch (erro) {
      if (mounted) setState(() => _erro = erro);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  /// Gêneros simples ("Animação / Fantasia" vira "Animação" e "Fantasia").
  List<String> get _generos {
    final todos = <String>{};
    for (final filme in _filmes) {
      for (final parte in filme.genero.split(RegExp(r'[/,|]'))) {
        final limpo = parte.trim();
        if (limpo.isNotEmpty) todos.add(limpo);
      }
    }
    return todos.toList()..sort();
  }

  List<Filme> get _filtrados {
    final termo = _busca.text.trim().toLowerCase();
    return _filmes.where((filme) {
      final combinaBusca = termo.isEmpty ||
          filme.titulo.toLowerCase().contains(termo) ||
          filme.genero.toLowerCase().contains(termo);
      final combinaGenero = _genero == null ||
          filme.genero.toLowerCase().contains(_genero!.toLowerCase());
      return combinaBusca && combinaGenero;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando && _filmes.isEmpty) {
      return const CarregandoTela(mensagem: 'Carregando catálogo...');
    }
    if (_erro != null && _filmes.isEmpty) {
      return EstadoMensagem.erro(erro: _erro!, aoTentarNovamente: _carregar);
    }

    final filtrados = _filtrados;
    final generos = _generos;

    return RefreshIndicator(
      onRefresh: _carregar,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: TextField(
                controller: _busca,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Buscar por título ou gênero',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _busca.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpar busca',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(_busca.clear),
                        ),
                ),
              ),
            ),
          ),
          if (generos.isNotEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 58,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  children: [
                    _ChipGenero(
                      rotulo: 'Todos',
                      selecionado: _genero == null,
                      aoSelecionar: () => setState(() => _genero = null),
                    ),
                    for (final genero in generos)
                      _ChipGenero(
                        rotulo: genero,
                        selecionado: _genero == genero,
                        aoSelecionar: () => setState(
                          () => _genero = _genero == genero ? null : genero,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (filtrados.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EstadoMensagem(
                icone: Icons.search_off_rounded,
                titulo: 'Nada encontrado',
                mensagem: 'Tente buscar por outro título ou gênero.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 180,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.52,
                ),
                itemCount: filtrados.length,
                itemBuilder: (context, indice) {
                  final filme = filtrados[indice];
                  final tag = 'catalogo-${filme.id ?? filme.titulo}';
                  return _PosterGrade(
                    filme: filme,
                    heroTag: tag,
                    aoTocar: () => abrirDetalhes(context, filme, heroTag: tag),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ChipGenero extends StatelessWidget {
  const _ChipGenero({
    required this.rotulo,
    required this.selecionado,
    required this.aoSelecionar,
  });

  final String rotulo;
  final bool selecionado;
  final VoidCallback aoSelecionar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(rotulo),
        selected: selecionado,
        showCheckmark: false,
        onSelected: (_) => aoSelecionar(),
        side: BorderSide(
          color: selecionado ? AppColors.rosa : AppColors.borda,
        ),
      ),
    );
  }
}

class _PosterGrade extends StatelessWidget {
  const _PosterGrade({
    required this.filme,
    required this.heroTag,
    required this.aoTocar,
  });

  final Filme filme;
  final String heroTag;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: aoTocar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Hero(
                  tag: heroTag,
                  child: PosterImagem(
                    url: filme.imagem,
                    titulo: filme.titulo,
                    raio: 14,
                  ),
                ),
                if (filme.nota != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.vidro,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star_rounded,
                              size: 14, color: AppColors.dourado),
                          const SizedBox(width: 2),
                          Text(
                            filme.notaTexto,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            filme.titulo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, height: 1.2),
          ),
          const SizedBox(height: 2),
          Text(
            '${filme.anoTexto} • ${filme.duracaoFormatada}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textoSecundario,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
