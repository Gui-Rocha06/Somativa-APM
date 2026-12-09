import '../models/filme.dart';
import 'api_service.dart';

/// Favorito salvo na conta: o id do registro e o filme completo.
class Favorito {
  const Favorito({required this.id, required this.filme});

  final int id;
  final Filme filme;
}

/// Favoritos do usuário logado (`/api/favoritos/`, exige JWT).
/// A API identifica o usuário pelo token; o app nunca envia o id dele.
class FavoritosService {
  FavoritosService(this._api);

  final ApiService _api;

  Future<List<Favorito>> listar() async {
    final dados = await _api.get('favoritos/', autenticado: true);
    final lista = dados is Map ? dados['results'] : dados;
    if (lista is! List) return const [];
    return lista.whereType<Map>().map(_converter).toList();
  }

  Future<Favorito> adicionar(Filme filme) async {
    final dados = await _api.post(
      'favoritos/',
      {'filme': filme.id},
      autenticado: true,
    );
    return dados is Map && dados['filme'] is Map
        ? _converter(dados)
        : Favorito(id: (dados as Map)['id'] as int, filme: filme);
  }

  Future<void> remover(int favoritoId) => _api.delete('favoritos/$favoritoId/');

  Favorito _converter(Map item) => Favorito(
        id: item['id'] as int,
        filme: Filme.fromJson(Map<String, dynamic>.from(item['filme'] as Map)),
      );
}
