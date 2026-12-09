import 'package:flutter/foundation.dart';

import '../models/usuario.dart';
import '../services/auth_service.dart';
import '../services/sessao_storage.dart';

/// Estado de autenticação compartilhado pelas telas.
class SessaoController extends ChangeNotifier {
  SessaoController({required this.auth, required this.storage});

  final AuthService auth;
  final SessaoStorage storage;

  Usuario? get usuario => storage.usuario;
  bool get estaLogado => storage.temSessao;

  Future<Usuario> login(String usuario, String senha) async {
    final logado = await auth.login(usuario: usuario, senha: senha);
    notifyListeners();
    return logado;
  }

  Future<Usuario> cadastrar({
    required String usuario,
    required String email,
    required String senha,
    required String confirmacaoSenha,
  }) =>
      auth.cadastrar(
        usuario: usuario,
        email: email,
        senha: senha,
        confirmacaoSenha: confirmacaoSenha,
      );

  Future<void> logout() async {
    await auth.logout();
    notifyListeners();
  }
}
