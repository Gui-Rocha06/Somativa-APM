/// Erro de comunicação com a API, já com uma mensagem pronta para o usuário.
class ApiException implements Exception {
  const ApiException(
    this.mensagem, {
    this.statusCode,
    this.errosPorCampo = const {},
    this.semConexao = false,
  });

  /// Mensagem amigável, em português, para mostrar na tela.
  final String mensagem;

  /// Código HTTP, quando o servidor chegou a responder.
  final int? statusCode;

  /// Erros de validação do DRF por campo, por exemplo
  /// `{'email': 'Este e-mail já está cadastrado.'}`.
  final Map<String, String> errosPorCampo;

  /// `true` quando nem foi possível falar com o servidor.
  final bool semConexao;

  @override
  String toString() => mensagem;
}
