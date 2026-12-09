import '../models/usuario.dart';
import 'api_exception.dart';
import 'api_service.dart';

/// Cadastro e login de usuários na API Django.
class AuthService {
  AuthService(this._api);

  final ApiService _api;

  /// `POST /api/token/` com usuário (ou e-mail) e senha.
  /// Guarda os tokens JWT e o usuário no aparelho.
  Future<Usuario> login({
    required String usuario,
    required String senha,
  }) async {
    try {
      final dados = await _api.post('token/', {
        'username': usuario.trim(),
        'password': senha,
      });
      final access = dados is Map ? dados['access'] as String? : null;
      if (access == null || access.isEmpty) {
        throw const ApiException('O servidor não retornou o token de acesso.');
      }
      final usuarioLogado = dados['user'] is Map
          ? Usuario.fromJson(Map<String, dynamic>.from(dados['user'] as Map))
          : Usuario(username: usuario.trim());

      await _api.sessao.salvarSessao(
        access: access,
        refresh: dados['refresh'] as String?,
        usuario: usuarioLogado,
      );
      return usuarioLogado;
    } on ApiException catch (erro) {
      if (erro.statusCode == 401) {
        throw const ApiException(
          'Usuário ou senha incorretos.',
          statusCode: 401,
        );
      }
      rethrow;
    }
  }

  /// `POST /api/usuarios/cadastro/`. Erros de validação voltam em
  /// [ApiException.errosPorCampo] com as chaves usadas abaixo.
  Future<Usuario> cadastrar({
    required String usuario,
    required String email,
    required String senha,
    required String confirmacaoSenha,
  }) async {
    final dados = await _api.post('usuarios/cadastro/', {
      'username': usuario.trim(),
      'nome': usuario.trim(),
      'email': email.trim(),
      'password': senha,
      'confirmacao_senha': confirmacaoSenha,
    });
    return dados is Map
        ? Usuario.fromJson(Map<String, dynamic>.from(dados))
        : Usuario(username: usuario.trim(), email: email.trim());
  }

  Future<void> logout() => _api.sessao.limparSessao();
}
