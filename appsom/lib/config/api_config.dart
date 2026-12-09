/// Endereço da API Django REST Framework consumida pelo app.
///
/// Ordem de prioridade:
/// 1. Endereço salvo pela engrenagem da tela de login (fica no aparelho);
/// 2. `--dart-define=API_URL=...` informado no `flutter run`/`flutter build`;
/// 3. [producao], o backend publicado no Railway.
class ApiConfig {
  ApiConfig._();

  /// Domínio público do backend no Railway.
  ///
  /// Atenção: endereços `*.railway.internal` só funcionam entre serviços
  /// dentro do próprio Railway. O celular precisa do domínio público
  /// (`*.up.railway.app`), gerado em Settings > Networking > Generate Domain.
  static const String producao =
      'https://backend-som-apw-production.up.railway.app/api/';

  /// Backend rodando no computador, acessado pelo emulador Android.
  static const String emuladorLocal = 'http://10.0.2.2:8000/api/';

  static const String _definidaNoBuild = String.fromEnvironment('API_URL');

  static String get padrao =>
      _definidaNoBuild.isNotEmpty ? normalizar(_definidaNoBuild) : producao;

  /// Tempo máximo de espera por resposta. O Railway pode demorar alguns
  /// segundos para "acordar" o servidor na primeira requisição.
  static const Duration tempoLimite = Duration(seconds: 25);

  /// Garante o formato `https://host/api/` (com barra no final e sem espaços).
  static String normalizar(String url) {
    var limpo = url.trim();
    if (limpo.isEmpty) return limpo;
    if (!limpo.startsWith('http://') && !limpo.startsWith('https://')) {
      limpo = 'https://$limpo';
    }
    if (!limpo.endsWith('/')) limpo = '$limpo/';
    if (!limpo.endsWith('/api/')) limpo = '${limpo}api/';
    return limpo;
  }
}
