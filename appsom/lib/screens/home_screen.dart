import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/theme/app_colors.dart';
import '../widgets/viceflix_logo.dart';
import 'catalogo_screen.dart';
import 'favoritos_screen.dart';
import 'movies_screen.dart';
import 'perfil_screen.dart';

/// Área logada: barra inferior com Início, Catálogo, Favoritos e Perfil.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _aba = 0;

  /// Abas já abertas. Cada aba só é montada (e só busca dados) na
  /// primeira vez em que é visitada; depois mantém o estado.
  final Set<int> _visitadas = {0};
  bool _iniciou = false;

  static const _titulos = ['Início', 'Catálogo', 'Meus Favoritos', 'Perfil'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_iniciou) {
      _iniciou = true;
      // Corações dos cartões já aparecem preenchidos.
      AppScope.of(context).favoritos.carregar();
    }
  }

  void _irPara(int aba) => setState(() {
        _aba = aba;
        _visitadas.add(aba);
      });

  @override
  Widget build(BuildContext context) {
    final abas = <Widget>[
      const MoviesScreen(),
      const CatalogoScreen(),
      FavoritosScreen(aoExplorar: () => _irPara(1)),
      const PerfilScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 12,
        title: Row(
          children: [
            const ViceFlixLogo(altura: 44),
            const SizedBox(width: 10),
            Container(width: 1, height: 22, color: AppColors.borda),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _titulos[_aba],
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        actions: [
          if (_aba != 1)
            IconButton(
              tooltip: 'Buscar filmes',
              onPressed: () => _irPara(1),
              icon: const Icon(Icons.search_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: IndexedStack(
        index: _aba,
        children: [
          for (var i = 0; i < abas.length; i++)
            _visitadas.contains(i) ? abas[i] : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: _irPara,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_movies_outlined),
            selectedIcon: Icon(Icons.local_movies_rounded),
            label: 'Catálogo',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favoritos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
