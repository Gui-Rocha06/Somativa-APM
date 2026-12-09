import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:viceflix/screens/movies_screen.dart';

import 'apoio.dart';

final _respostaLogin = {
  'access': 'acc',
  'refresh': 'ref',
  'user': {
    'id': 1,
    'username': 'vice_fan',
    'nome': 'Vice Fan',
    'email': 'vice@viceflix.com',
  },
};

Future<void> _digitar(WidgetTester tester, String rotulo, String texto) =>
    tester.enterText(find.widgetWithText(TextFormField, rotulo), texto);

void main() {
  testWidgets('login valida campos obrigatórios', (tester) async {
    final deps = await criarDependencias(ApiFalsa());
    await abrirApp(tester, deps);

    await tester.tap(find.text('Entrar'));
    await tester.pump();

    expect(find.text('Informe seu usuário.'), findsOneWidget);
    expect(find.text('Informe sua senha.'), findsOneWidget);
  });

  testWidgets('login com senha errada mostra mensagem de erro', (tester) async {
    final api = ApiFalsa()
      ..quando(
          'POST token/',
          {'detail': 'No active account found with the given credentials'},
          401);
    final deps = await criarDependencias(api);
    await abrirApp(tester, deps);

    await _digitar(tester, 'Usuário', 'vice_fan');
    await _digitar(tester, 'Senha', 'errada');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Usuário ou senha incorretos.'), findsOneWidget);
    expect(find.byType(MoviesScreen), findsNothing);
  });

  testWidgets('login com sucesso abre a tela de filmes com os dados da API',
      (tester) async {
    final api = ApiFalsa()
      ..quando('POST token/', _respostaLogin)
      ..quando('GET filmes/', filmesApi)
      ..quando('GET favoritos/', []);
    final deps = await criarDependencias(api);
    await abrirApp(tester, deps);

    await _digitar(tester, 'Usuário', 'vice_fan');
    await _digitar(tester, 'Senha', 'SenhaForte123!');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.text('Olá, Vice Fan!'), findsOneWidget);
    expect(find.text('Filmes em Destaque'), findsOneWidget);
    expect(find.text('Catálogo de Filmes'), findsOneWidget);
    // Título, duração, ano e nota de cada filme (destaque + lista).
    expect(find.text('Ponyo'), findsWidgets);
    expect(find.text('2h18min'), findsWidgets);
    expect(find.text('2006'), findsWidgets);
    expect(find.text('3/5'), findsWidgets);
    expect(find.byType(Card), findsWidgets);
    expect(find.byType(Image), findsWidgets);
    expect(api.vezes('GET filmes/'), 1);
  });

  testWidgets('MoviesScreen mostra carregamento e depois os filmes',
      (tester) async {
    final api = ApiFalsa();
    final resposta = Completer<http.Response>();
    api.rotas['GET filmes/'] = (_) => resposta.future;
    api.quando('GET favoritos/', []);
    final deps = await criarDependencias(api, salvos: {
      'viceflix_access': 'acc',
      'viceflix_usuario': '{"username":"vice_fan","nome":"Vice Fan"}',
    });
    await abrirApp(tester, deps, rota: '/inicio');

    expect(find.byType(CircularProgressIndicator), findsWidgets);
    expect(find.text('Buscando filmes no servidor...'), findsOneWidget);

    resposta.complete(json(filmesApi));
    await tester.pumpAndSettle();

    expect(find.text('Buscando filmes no servidor...'), findsNothing);
    expect(find.text('A Viagem de Chihiro'), findsWidgets);
  });

  testWidgets('erro de conexão mostra aviso e "Tentar novamente" recarrega',
      (tester) async {
    final api = ApiFalsa()..quando('GET favoritos/', []);
    api.rotas['GET filmes/'] =
        (_) async => throw http.ClientException('Failed host lookup');
    final deps = await criarDependencias(api, salvos: {
      'viceflix_access': 'acc',
      'viceflix_usuario': '{"username":"vice_fan"}',
    });
    await abrirApp(tester, deps, rota: '/inicio');
    await tester.pumpAndSettle();

    expect(find.text('Sem conexão com o servidor'), findsOneWidget);

    api.quando('GET filmes/', filmesApi);
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Sem conexão com o servidor'), findsNothing);
    expect(find.text('Ponyo'), findsWidgets);
    expect(api.vezes('GET filmes/'), 2);
  });

  testWidgets('cadastro mostra erro da API no campo e volta ao login',
      (tester) async {
    final api = ApiFalsa()
      ..quando(
          'POST usuarios/cadastro/',
          {
            'email': ['Este e-mail já está cadastrado.'],
          },
          400);
    final deps = await criarDependencias(api);
    await abrirApp(tester, deps);

    await tester.tap(find.text('Cadastre-se'));
    await tester.pumpAndSettle();
    expect(find.text('Criar conta'), findsOneWidget);

    await _digitar(tester, 'Usuário', 'novo_fan');
    await _digitar(tester, 'E-mail', 'repetido@viceflix.com');
    await _digitar(tester, 'Senha', 'SenhaForte123!');
    await _digitar(tester, 'Confirmar senha', 'Diferente123!');
    await tester.ensureVisible(find.text('Cadastrar'));
    await tester.tap(find.text('Cadastrar'));
    await tester.pump();
    expect(find.text('As senhas não conferem.'), findsOneWidget);
    expect(api.chamadas, isEmpty);

    await _digitar(tester, 'Confirmar senha', 'SenhaForte123!');
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();
    expect(find.text('Este e-mail já está cadastrado.'), findsOneWidget);

    api.quando(
        'POST usuarios/cadastro/',
        {
          'id': 5,
          'username': 'novo_fan',
          'nome': 'novo_fan',
          'email': 'novo@viceflix.com',
        },
        201);
    await _digitar(tester, 'E-mail', 'novo@viceflix.com');
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(find.text('novo_fan'), findsOneWidget); // usuário já preenchido
    expect(find.textContaining('Conta criada com sucesso'), findsOneWidget);
  });

  testWidgets('sessão salva abre direto o catálogo ao reiniciar o app',
      (tester) async {
    final api = ApiFalsa()
      ..quando('GET filmes/', filmesApi)
      ..quando('GET favoritos/', [
        {'id': 9, 'filme': filmesApi.first},
      ]);
    final deps = await criarDependencias(api, salvos: {
      'viceflix_access': 'acc',
      'viceflix_usuario': '{"username":"vice_fan","nome":"Vice Fan"}',
    });
    await abrirApp(tester, deps, rota: '/');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(api.vezes('GET filmes/'), 1);

    // Aba Favoritos lista o filme salvo na conta.
    await tester.tap(find.text('Favoritos'));
    await tester.pumpAndSettle();
    expect(find.text('1 filme salvo na sua conta'), findsOneWidget);

    // Sair volta para o login.
    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sair da conta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(deps.sessao.estaLogado, isFalse);
  });
}
