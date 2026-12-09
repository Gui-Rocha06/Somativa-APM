import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/usuario.dart';

/// Guarda no aparelho os tokens JWT, o usuário logado e o endereço da API,
/// para que a sessão continue depois que o app é fechado.
class SessaoStorage {
  static const _chaveAccess = 'viceflix_access';
  static const _chaveRefresh = 'viceflix_refresh';
  static const _chaveUsuario = 'viceflix_usuario';
  static const _chaveApiUrl = 'viceflix_api_url';

  String? accessToken;
  String? refreshToken;
  Usuario? usuario;
  String? apiUrlPersonalizada;

  bool get temSessao => (accessToken ?? '').isNotEmpty;

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    accessToken = prefs.getString(_chaveAccess);
    refreshToken = prefs.getString(_chaveRefresh);
    apiUrlPersonalizada = prefs.getString(_chaveApiUrl);
    final usuarioJson = prefs.getString(_chaveUsuario);
    if (usuarioJson != null) {
      try {
        usuario = Usuario.fromJson(
          jsonDecode(usuarioJson) as Map<String, dynamic>,
        );
      } on FormatException {
        usuario = null;
      }
    }
  }

  Future<void> salvarSessao({
    required String access,
    String? refresh,
    required Usuario usuario,
  }) async {
    accessToken = access;
    refreshToken = refresh;
    this.usuario = usuario;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveAccess, access);
    if (refresh != null) await prefs.setString(_chaveRefresh, refresh);
    await prefs.setString(_chaveUsuario, jsonEncode(usuario.toJson()));
  }

  Future<void> atualizarAccess(String access) async {
    accessToken = access;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveAccess, access);
  }

  Future<void> limparSessao() async {
    accessToken = null;
    refreshToken = null;
    usuario = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveAccess);
    await prefs.remove(_chaveRefresh);
    await prefs.remove(_chaveUsuario);
  }

  /// `null` volta para o endereço padrão.
  Future<void> salvarApiUrl(String? url) async {
    apiUrlPersonalizada = url;
    final prefs = await SharedPreferences.getInstance();
    if (url == null) {
      await prefs.remove(_chaveApiUrl);
    } else {
      await prefs.setString(_chaveApiUrl, url);
    }
  }
}
