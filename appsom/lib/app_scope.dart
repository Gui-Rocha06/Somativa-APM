import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import 'controllers/favoritos_controller.dart';
import 'controllers/sessao_controller.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/favoritos_service.dart';
import 'services/filmes_service.dart';
import 'services/sessao_storage.dart';

/// Reúne os serviços do app. É criado uma vez no `main` (ou nos testes,
/// com um `http.Client` falso) e entregue às telas pelo [AppScope].
class AppDependencias {
  AppDependencias._({
    required this.storage,
    required this.api,
    required this.filmes,
    required this.sessao,
    required this.favoritos,
  });

  factory AppDependencias({
    required SessaoStorage storage,
    http.Client? client,
    String? baseUrl,
  }) {
    final api = ApiService(sessao: storage, client: client, baseUrl: baseUrl);
    return AppDependencias._(
      storage: storage,
      api: api,
      filmes: FilmesService(api),
      sessao: SessaoController(auth: AuthService(api), storage: storage),
      favoritos: FavoritosController(FavoritosService(api)),
    );
  }

  /// Lê a sessão salva no aparelho antes de abrir o app.
  static Future<AppDependencias> iniciar() async {
    final storage = SessaoStorage();
    await storage.carregar();
    return AppDependencias(storage: storage);
  }

  final SessaoStorage storage;
  final ApiService api;
  final FilmesService filmes;
  final SessaoController sessao;
  final FavoritosController favoritos;
}

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.dependencias,
    required super.child,
  });

  final AppDependencias dependencias;

  static AppDependencias of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore de widgets.');
    return scope!.dependencias;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      dependencias != oldWidget.dependencias;
}
