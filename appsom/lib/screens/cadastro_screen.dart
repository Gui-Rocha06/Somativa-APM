import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../core/theme/app_colors.dart';
import '../services/api_exception.dart';
import '../widgets/botao_gradiente.dart';
import '../widgets/estado_tela.dart';
import '../widgets/fundo_por_do_sol.dart';
import '../widgets/viceflix_logo.dart';

/// Cadastro de novo usuário em `POST /api/usuarios/cadastro/`.
/// Ao concluir, volta para o login com o usuário já preenchido.
class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key});

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formulario = GlobalKey<FormState>();
  final _usuario = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();

  bool _carregando = false;
  bool _ocultarSenha = true;
  ApiException? _erro;

  @override
  void dispose() {
    _usuario.dispose();
    _email.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  /// Erro que a API devolveu para um campo (ex.: e-mail já cadastrado).
  String? _erroApi(List<String> campos) {
    for (final campo in campos) {
      final mensagem = _erro?.errosPorCampo[campo];
      if (mensagem != null) return mensagem;
    }
    return null;
  }

  Future<void> _cadastrar() async {
    FocusScope.of(context).unfocus();
    setState(() => _erro = null);
    if (!_formulario.currentState!.validate()) return;

    setState(() => _carregando = true);
    try {
      final usuario = await AppScope.of(context).sessao.cadastrar(
            usuario: _usuario.text,
            email: _email.text,
            senha: _senha.text,
            confirmacaoSenha: _confirmacao.text,
          );
      if (!mounted) return;
      Navigator.of(context).pop(usuario.username);
    } on ApiException catch (erro) {
      if (!mounted) return;
      setState(() => _erro = erro);
      // Mostra os erros vindos da API embaixo de cada campo.
      _formulario.currentState!.validate();
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  InputDecoration _decoracao(String rotulo, IconData icone, {Widget? sufixo}) =>
      InputDecoration(
        labelText: rotulo,
        prefixIcon: Icon(icone),
        suffixIcon: sufixo,
      );

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final olho = IconButton(
      tooltip: _ocultarSenha ? 'Mostrar senha' : 'Ocultar senha',
      onPressed: () => setState(() => _ocultarSenha = !_ocultarSenha),
      icon: Icon(_ocultarSenha
          ? Icons.visibility_outlined
          : Icons.visibility_off_outlined),
    );
    // Mensagem geral só quando o erro não pertence a um campo do formulário.
    final camposDoFormulario = {
      'username',
      'nome',
      'email',
      'password',
      'confirmacao_senha',
    };
    final erroGeral = _erro != null &&
        !_erro!.errosPorCampo.keys.any(camposDoFormulario.contains);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: BackButton(
          onPressed: _carregando ? null : () => Navigator.of(context).pop(),
        ),
      ),
      body: FundoPorDoSol(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _formulario,
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const ViceFlixLogo(altura: 104),
                        const SizedBox(height: 12),
                        Text(
                          'Criar conta',
                          textAlign: TextAlign.center,
                          style: textos.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Cadastre-se e comece a assistir!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textoSecundario),
                        ),
                        const SizedBox(height: 26),
                        TextFormField(
                          controller: _usuario,
                          enabled: !_carregando,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.newUsername],
                          decoration: _decoracao(
                              'Usuário', Icons.person_outline_rounded),
                          validator: (valor) {
                            final texto = valor?.trim() ?? '';
                            if (texto.isEmpty) return 'Informe um usuário.';
                            if (texto.length < 3) {
                              return 'Use pelo menos 3 caracteres.';
                            }
                            if (!RegExp(r'^[\w.@+-]+$').hasMatch(texto)) {
                              return 'Use letras, números e . _ - (sem espaços).';
                            }
                            return _erroApi(['username', 'nome']);
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _email,
                          enabled: !_carregando,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          autofillHints: const [AutofillHints.email],
                          decoration:
                              _decoracao('E-mail', Icons.mail_outline_rounded),
                          validator: (valor) {
                            final texto = valor?.trim() ?? '';
                            if (texto.isEmpty) return 'Informe seu e-mail.';
                            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(texto)) {
                              return 'Digite um e-mail válido.';
                            }
                            return _erroApi(['email']);
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _senha,
                          enabled: !_carregando,
                          obscureText: _ocultarSenha,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                          decoration: _decoracao(
                            'Senha',
                            Icons.lock_outline_rounded,
                            sufixo: olho,
                          ),
                          validator: (valor) {
                            if ((valor ?? '').isEmpty) {
                              return 'Crie uma senha.';
                            }
                            if (valor!.length < 8) {
                              return 'A senha precisa ter pelo menos 8 caracteres.';
                            }
                            return _erroApi(['password']);
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _confirmacao,
                          enabled: !_carregando,
                          obscureText: _ocultarSenha,
                          textInputAction: TextInputAction.done,
                          decoration: _decoracao(
                              'Confirmar senha', Icons.lock_reset_rounded),
                          validator: (valor) {
                            if ((valor ?? '').isEmpty) {
                              return 'Repita a senha.';
                            }
                            if (valor != _senha.text) {
                              return 'As senhas não conferem.';
                            }
                            return _erroApi(['confirmacao_senha']);
                          },
                          onFieldSubmitted: (_) => _cadastrar(),
                        ),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 200),
                          child: erroGeral
                              ? Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 18),
                                  child: AvisoErro(
                                    mensagem: _erro!.mensagem,
                                    semConexao: _erro!.semConexao,
                                  ),
                                )
                              : const SizedBox(height: 24),
                        ),
                        BotaoGradiente(
                          texto: 'Cadastrar',
                          icone: Icons.person_add_alt_1_rounded,
                          carregando: _carregando,
                          aoPressionar: _cadastrar,
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Já possui uma conta?',
                              style:
                                  TextStyle(color: AppColors.textoSecundario),
                            ),
                            TextButton(
                              onPressed: _carregando
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: const Text('Entrar'),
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
        ),
      ),
    );
  }
}
