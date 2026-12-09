import 'package:flutter/foundation.dart';

import '../models/filme.dart';
import '../services/api_exception.dart';
import '../services/favoritos_service.dart';

/// Lista "Meus favoritos" do usuário, sincronizada com a API.
///
/// O coração dos cartões e a aba Favoritos escutam este controller, então
/// favoritar em uma tela atualiza as outras na hora.
class FavoritosController extends ChangeNotifier {
  FavoritosController(this._service);

  final FavoritosService _service;

  List<Favorito> _favoritos = const [];
  final Set<int> _emAndamento = {};
  bool carregando = false;
  ApiException? erro;
  bool _carregouUmaVez = false;

  List<Favorito> get favoritos => _favoritos;
  bool get carregouUmaVez => _carregouUmaVez;

  bool ehFavorito(Filme filme) =>
      _favoritos.any((favorito) => favorito.filme.id == filme.id);

  bool processando(Filme filme) => _emAndamento.contains(filme.id);

  Future<void> carregar() async {
    carregando = true;
    erro = null;
    notifyListeners();
    try {
      _favoritos = await _service.listar();
      _carregouUmaVez = true;
    } on ApiException catch (falha) {
      erro = falha;
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  /// Adiciona ou remove o filme. Devolve `true` se ele ficou favoritado.
  Future<bool> alternar(Filme filme) async {
    final id = filme.id;
    if (id == null || _emAndamento.contains(id)) return ehFavorito(filme);

    _emAndamento.add(id);
    notifyListeners();
    try {
      final existente =
          _favoritos.where((favorito) => favorito.filme.id == id).firstOrNull;
      if (existente != null) {
        await _service.remover(existente.id);
        _favoritos = _favoritos.where((f) => f.id != existente.id).toList();
        return false;
      }
      final novo = await _service.adicionar(filme);
      _favoritos = [novo, ..._favoritos];
      return true;
    } finally {
      _emAndamento.remove(id);
      notifyListeners();
    }
  }

  void limpar() {
    _favoritos = const [];
    _carregouUmaVez = false;
    erro = null;
    notifyListeners();
  }
}
