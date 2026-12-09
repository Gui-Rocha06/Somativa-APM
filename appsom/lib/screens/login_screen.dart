import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../config/api_config.dart';
import '../core/theme/app_colors.dart';
import '../services/api_exception.dart';
import '../widgets/botao_gradiente.dart';
import '../widgets/estado_tela.dart';
import '../widgets/fundo_por_do_sol.dart';
import '../widgets/viceflix_logo.dart';
import 'rotas.dart';

/// Tela inicial: usuário e senha, autenticando em `POST /api/token/`.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formulario = GlobalKey<FormState>();
  final _usuario = TextEditingController();
  final _senha = TextEditingController();
  final _focoSenha = FocusNode();

  bool _carregando = false;
  bool _ocultarSenha = true;
  ApiException? _erro;

  @override
  void dispose() {
    _usuario.dispose();
    _senha.dispose();
    _focoSenha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    FocusScope.of(context).unfocus();
    if (!_formulario.currentState!.validate()) return;

    setState(() {
      _carregando = true;
      _erro = null;
    });
    final dependencias = AppScope.of(context);
    try {
      await dependencias.sessao.login(_usuario.text, _senha.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(Rotas.inicio);
    } on ApiException catch (erro) {
      if (mounted) setState(() => _erro = erro);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  Future<void> _abrirCadastro() async {
    setState(() => _erro = null);
    final usuarioCriado = await Navigator.of(context).pushNamed(Rotas.cadastro);
    if (!mounted || usuarioCriado is! String) return;
    _usuario.text = usuarioCriado;
    _senha.clear();
    _focoSenha.requestFocus();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Conta criada com sucesso! Digite sua senha para entrar.'),
    ));
  }

  Future<void> _configurarServidor() async {
    final api = AppScope.of(context).api;
    final controlador = TextEditingController(text: api.baseUrl);
    final novo = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Endereço da API'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Use o domínio público do backend Django. No emulador Android, '
              'o computador local é 10.0.2.2.',
              style: TextStyle(color: AppColors.textoSecundario, fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controlador,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'URL da API'),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Railway'),
                  onPressed: () => controlador.text = ApiConfig.producao,
                ),
                ActionChip(
                  label: const Text('Emulador local'),
                  onPressed: () => controlador.text = ApiConfig.emuladorLocal,
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controlador.text),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    controlador.dispose();
    if (novo == null) return;
    await api.definirBaseUrl(novo);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Servidor: ${api.baseUrl}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      body: FundoPorDoSol(
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Form(
                      key: _formulario,
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const ViceFlixLogo(altura: 150),
                            const SizedBox(height: 12),
                            Text(
                              'Bem-vindo de volta',
                              textAlign: TextAlign.center,
                              style: textos.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Faça login para continuar',
                              textAlign: TextAlign.center,
                              style:
                                  TextStyle(color: AppColors.textoSecundario),
                            ),
                            const SizedBox(height: 28),
                            TextFormField(
                              controller: _usuario,
                              enabled: !_carregando,
                              textInputAction: TextInputAction.next,
                              autocorrect: false,
                              autofillHints: const [AutofillHints.username],
                              decoration: const InputDecoration(
                                labelText: 'Usuário',
                                hintText: 'Seu usuário ou e-mail',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              validator: (valor) =>
                                  (valor == null || valor.trim().isEmpty)
                                      ? 'Informe seu usuário.'
                                      : null,
                              onFieldSubmitted: (_) =>
                                  _focoSenha.requestFocus(),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _senha,
                              focusNode: _focoSenha,
                              enabled: !_carregando,
                              obscureText: _ocultarSenha,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              decoration: InputDecoration(
                                labelText: 'Senha',
                                prefixIcon:
                                    const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: _ocultarSenha
                                      ? 'Mostrar senha'
                                      : 'Ocultar senha',
                                  onPressed: () => setState(
                                    () => _ocultarSenha = !_ocultarSenha,
                                  ),
                                  icon: Icon(_ocultarSenha
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined),
                                ),
                              ),
                              validator: (valor) =>
                                  (valor == null || valor.isEmpty)
                                      ? 'Informe sua senha.'
                                      : null,
                              onFieldSubmitted: (_) => _entrar(),
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 200),
                              child: _erro == null
                                  ? const SizedBox(height: 24)
                                  : Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 18),
                                      child: AvisoErro(
                                        mensagem: _erro!.mensagem,
                                        semConexao: _erro!.semConexao,
                                      ),
                                    ),
                            ),
                            BotaoGradiente(
                              texto: 'Entrar',
                              icone: Icons.login_rounded,
                              carregando: _carregando,
                              aoPressionar: _entrar,
                            ),
                            const SizedBox(height: 20),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                const Text(
                                  'Não tem uma conta?',
                                  style: TextStyle(
                                      color: AppColors.textoSecundario),
                                ),
                                TextButton(
                                  onPressed:
                                      _carregando ? null : _abrirCadastro,
                                  child: const Text('Cadastre-se'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: 'Configurar servidor',
                  onPressed: _carregando ? null : _configurarServidor,
                  icon: const Icon(Icons.settings_outlined,
                      color: AppColors.textoApagado),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
