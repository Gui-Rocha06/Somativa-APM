import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'api_exception.dart';
import 'sessao_storage.dart';

/// Cliente HTTP da API Django REST Framework.
///
/// - monta as URLs a partir do endereço base configurado;
/// - envia o token JWT (`Authorization: Bearer ...`) nas rotas protegidas;
/// - renova o token com `POST /api/token/refresh/` quando a API responde 401;
/// - converte qualquer falha em [ApiException] com mensagem em português.
class ApiService {
  ApiService({
    required this.sessao,
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = ApiConfig.normalizar(
          baseUrl ?? sessao.apiUrlPersonalizada ?? ApiConfig.padrao,
        );

  final SessaoStorage sessao;
  final http.Client _client;
  String _baseUrl;

  /// Chamado quando o token expirou e não foi possível renová-lo.
  void Function()? aoExpirarSessao;

  String get baseUrl => _baseUrl;

  /// Troca o servidor em tempo de execução (engrenagem da tela de login).
  Future<void> definirBaseUrl(String? url) async {
    final limpo = url == null ? '' : ApiConfig.normalizar(url);
    if (limpo.isEmpty || limpo == ApiConfig.padrao) {
      _baseUrl = ApiConfig.padrao;
      await sessao.salvarApiUrl(null);
    } else {
      _baseUrl = limpo;
      await sessao.salvarApiUrl(limpo);
    }
  }

  Uri uri(String caminho) {
    final relativo = caminho.startsWith('/') ? caminho.substring(1) : caminho;
    return Uri.parse('$_baseUrl$relativo');
  }

  Future<dynamic> get(String caminho, {bool autenticado = false}) =>
      _enviar('GET', caminho, autenticado: autenticado);

  Future<dynamic> post(
    String caminho,
    Map<String, dynamic> corpo, {
    bool autenticado = false,
  }) =>
      _enviar('POST', caminho, corpo: corpo, autenticado: autenticado);

  Future<dynamic> delete(String caminho, {bool autenticado = true}) =>
      _enviar('DELETE', caminho, autenticado: autenticado);

  Future<dynamic> _enviar(
    String metodo,
    String caminho, {
    Map<String, dynamic>? corpo,
    required bool autenticado,
    bool podeRenovar = true,
  }) async {
    final resposta = await _requisicao(metodo, caminho, corpo, autenticado);

    if (resposta.statusCode == 401 && autenticado && podeRenovar) {
      if (await _renovarToken()) {
        return _enviar(
          metodo,
          caminho,
          corpo: corpo,
          autenticado: autenticado,
          podeRenovar: false,
        );
      }
      await sessao.limparSessao();
      aoExpirarSessao?.call();
      throw const ApiException(
        'Sua sessão expirou. Faça login novamente.',
        statusCode: 401,
      );
    }

    final dados = _decodificar(resposta);
    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      return dados;
    }
    throw _erroDaResposta(resposta.statusCode, dados);
  }

  Future<http.Response> _requisicao(
    String metodo,
    String caminho,
    Map<String, dynamic>? corpo,
    bool autenticado,
  ) async {
    final cabecalhos = <String, String>{
      'Accept': 'application/json',
      if (corpo != null) 'Content-Type': 'application/json; charset=utf-8',
      if (autenticado && sessao.temSessao)
        'Authorization': 'Bearer ${sessao.accessToken}',
    };

    try {
      final requisicao = http.Request(metodo, uri(caminho))
        ..headers.addAll(cabecalhos);
      if (corpo != null) requisicao.body = jsonEncode(corpo);
      final enviada =
          await _client.send(requisicao).timeout(ApiConfig.tempoLimite);
      return await http.Response.fromStream(enviada)
          .timeout(ApiConfig.tempoLimite);
    } on TimeoutException {
      throw const ApiException(
        'O servidor demorou para responder. Verifique sua internet e tente novamente.',
        semConexao: true,
      );
    } on FormatException {
      throw const ApiException(
        'O endereço da API é inválido. Confira a URL do servidor.',
        semConexao: true,
      );
    } on Exception {
      // http.ClientException, SocketException, HandshakeException...
      throw const ApiException(
        'Não foi possível conectar ao servidor. Verifique sua internet ou o endereço da API.',
        semConexao: true,
      );
    }
  }

  Future<bool> _renovarToken() async {
    final refresh = sessao.refreshToken;
    if (refresh == null || refresh.isEmpty) return false;
    try {
      final resposta = await _requisicao(
        'POST',
        'token/refresh/',
        {'refresh': refresh},
        false,
      );
      if (resposta.statusCode != 200) return false;
      final dados = _decodificar(resposta);
      final novo = dados is Map ? dados['access'] as String? : null;
      if (novo == null || novo.isEmpty) return false;
      await sessao.atualizarAccess(novo);
      return true;
    } on ApiException {
      return false;
    }
  }

  dynamic _decodificar(http.Response resposta) {
    if (resposta.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(resposta.bodyBytes));
    } on FormatException {
      return null; // página HTML de erro, por exemplo
    }
  }

  /// Transforma a resposta de erro do DRF em uma [ApiException].
  ///
  /// O DRF responde `{"detail": "..."}` ou `{"campo": ["mensagem", ...]}`.
  ApiException _erroDaResposta(int status, dynamic dados) {
    final porCampo = <String, String>{};
    String? detalhe;

    if (dados is Map) {
      dados.forEach((chave, valor) {
        final mensagem = _primeiraMensagem(valor);
        if (mensagem == null) return;
        if (chave == 'detail' || chave == 'non_field_errors') {
          detalhe ??= mensagem;
        } else {
          porCampo[chave.toString()] = mensagem;
        }
      });
    } else if (dados is List) {
      detalhe = _primeiraMensagem(dados);
    }

    final mensagem = detalhe ??
        (porCampo.isNotEmpty
            ? porCampo.values.first
            : _mensagemPorStatus(status));
    return ApiException(mensagem, statusCode: status, errosPorCampo: porCampo);
  }

  String? _primeiraMensagem(dynamic valor) {
    if (valor is String) return valor;
    if (valor is List && valor.isNotEmpty) {
      return _primeiraMensagem(valor.first);
    }
    if (valor is Map && valor.isNotEmpty) {
      return _primeiraMensagem(valor.values.first);
    }
    return null;
  }

  String _mensagemPorStatus(int status) {
    if (status == 400) return 'Confira os dados informados.';
    if (status == 401) return 'Usuário ou senha incorretos.';
    if (status == 403) return 'Você não tem permissão para esta ação.';
    if (status == 404) {
      return 'Endereço da API não encontrado. Confira a URL do servidor.';
    }
    if (status >= 500) {
      return 'O servidor está com problemas no momento. Tente novamente em instantes.';
    }
    return 'Erro inesperado ($status). Tente novamente.';
  }
}
