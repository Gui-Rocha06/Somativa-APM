import '../models/filme.dart';
import 'api_exception.dart';
import 'api_service.dart';

/// Consulta do catálogo: `GET /api/filmes/`.
class FilmesService {
  FilmesService(this._api);

  final ApiService _api;

  Future<List<Filme>> listar() async {
    final dados = await _api.get('filmes/', autenticado: _api.sessao.temSessao);
    // Aceita lista simples ou resposta paginada do DRF ({"results": [...]}).
    final lista = dados is Map ? dados['results'] : dados;
    if (lista is! List) {
      throw const ApiException('Resposta inesperada ao carregar os filmes.');
    }
    return lista
        .whereType<Map>()
        .map((item) => Filme.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
