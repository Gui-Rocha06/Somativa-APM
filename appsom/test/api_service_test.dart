import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:viceflix/config/api_config.dart';
import 'package:viceflix/services/api_exception.dart';
import 'package:viceflix/services/sessao_storage.dart';

import 'apoio.dart';

void main() {
  group('ApiConfig.normalizar', () {
    test('completa protocolo, barra e /api/', () {
      expect(ApiConfig.normalizar('backend-somativa-production.up.railway.app'),
          'https://backend-somativa-production.up.railway.app/api/');
      expect(ApiConfig.normalizar('http://10.0.2.2:8000/api'),
          'http://10.0.2.2:8000/api/');
      expect(
          ApiConfig.normalizar(' https://x.app/api/ '), 'https://x.app/api/');
    });
  });

  group('Login (POST /api/token/)', () {
    test('salva tokens e usuário no aparelho', () async {
      final api = ApiFalsa()
        ..quando('POST token/', {
          'access': 'acc-1',
          'refresh': 'ref-1',
          'user': {
            'id': 7,
            'username': 'vice_fan',
            'nome': 'Vice Fan',
            'email': 'vice@viceflix.com',
          },
        });
      final deps = await criarDependencias(api);

      final usuario = await deps.sessao.login('vice_fan', 'SenhaForte123!');

      expect(usuario.nomeExibicao, 'Vice Fan');
      expect(deps.sessao.estaLogado, isTrue);
      final corpo = jsonDecode(api.chamadas.single.body);
      expect(corpo, {'username': 'vice_fan', 'password': 'SenhaForte123!'});

      // Sessão continua depois de "reiniciar" o app.
      final novaLeitura = SessaoStorage();
      await novaLeitura.carregar();
      expect(novaLeitura.accessToken, 'acc-1');
      expect(novaLeitura.usuario?.username, 'vice_fan');
    });

    test('credenciais erradas viram mensagem amigável', () async {
      final api = ApiFalsa()
        ..quando(
            'POST token/',
            {'detail': 'No active account found with the given credentials'},
            401);
      final deps = await criarDependencias(api);

      await expectLater(
        deps.sessao.login('vice_fan', 'errada'),
        throwsA(isA<ApiException>().having(
            (e) => e.mensagem, 'mensagem', 'Usuário ou senha incorretos.')),
      );
      expect(deps.sessao.estaLogado, isFalse);
    });

    test('sem internet informa falha de conexão', () async {
      final api = ApiFalsa();
      api.rotas['POST token/'] =
          (_) async => throw http.ClientException('Failed host lookup');
      final deps = await criarDependencias(api);

      await expectLater(
        deps.sessao.login('vice_fan', 'SenhaForte123!'),
        throwsA(isA<ApiException>()
            .having((e) => e.semConexao, 'semConexao', isTrue)
            .having((e) => e.mensagem, 'mensagem',
                contains('Não foi possível conectar'))),
      );
      expect(deps.sessao.estaLogado, isFalse);
    });
  });

  group('Cadastro (POST /api/usuarios/cadastro/)', () {
    test('envia os campos esperados pelo backend', () async {
      final api = ApiFalsa()
        ..quando(
            'POST usuarios/cadastro/',
            {
              'id': 3,
              'username': 'novo',
              'nome': 'novo',
              'email': 'novo@viceflix.com',
            },
            201);
      final deps = await criarDependencias(api);

      final usuario = await deps.sessao.cadastrar(
        usuario: 'novo',
        email: 'novo@viceflix.com',
        senha: 'SenhaForte123!',
        confirmacaoSenha: 'SenhaForte123!',
      );

      expect(usuario.username, 'novo');
      expect(jsonDecode(api.chamadas.single.body), {
        'username': 'novo',
        'nome': 'novo',
        'email': 'novo@viceflix.com',
        'password': 'SenhaForte123!',
        'confirmacao_senha': 'SenhaForte123!',
      });
    });

    test('erros de validação do DRF chegam por campo', () async {
      final api = ApiFalsa()
        ..quando(
            'POST usuarios/cadastro/',
            {
              'email': ['Este e-mail já está cadastrado.'],
              'password': ['Esta senha é muito comum.'],
            },
            400);
      final deps = await criarDependencias(api);

      try {
        await deps.sessao.cadastrar(
          usuario: 'novo',
          email: 'repetido@viceflix.com',
          senha: '12345678',
          confirmacaoSenha: '12345678',
        );
        fail('deveria lançar ApiException');
      } on ApiException catch (erro) {
        expect(erro.statusCode, 400);
        expect(erro.errosPorCampo['email'], 'Este e-mail já está cadastrado.');
        expect(erro.errosPorCampo['password'], 'Esta senha é muito comum.');
      }
    });
  });

  group('Filmes (GET /api/filmes/)', () {
    test('converte a lista da API', () async {
      final api = ApiFalsa()..quando('GET filmes/', filmesApi);
      final deps = await criarDependencias(api);

      final filmes = await deps.filmes.listar();

      expect(filmes.map((f) => f.titulo), ['A Viagem de Chihiro', 'Ponyo']);
      expect(filmes.last.duracaoFormatada, '2h18min');
    });

    test('servidor fora do ar gera mensagem clara', () async {
      final api = ApiFalsa()
        ..rotas['GET filmes/'] =
            (_) async => http.Response('<html>502</html>', 502);
      final deps = await criarDependencias(api);

      await expectLater(
        deps.filmes.listar(),
        throwsA(isA<ApiException>().having((e) => e.mensagem, 'mensagem',
            contains('servidor está com problemas'))),
      );
    });
  });

  group('Favoritos com JWT', () {
    test('envia o token e renova quando expira', () async {
      final api = ApiFalsa();
      var tentativas = 0;
      api.rotas['GET favoritos/'] = (requisicao) async {
        tentativas++;
        if (requisicao.headers['Authorization'] == 'Bearer novo-access') {
          return json([
            {'id': 10, 'filme': filmesApi.first},
          ]);
        }
        return json({'detail': 'Token inválido'}, 401);
      };
      api.quando('POST token/refresh/', {'access': 'novo-access'});

      final deps = await criarDependencias(api, salvos: {
        'viceflix_access': 'velho',
        'viceflix_refresh': 'ref',
        'viceflix_usuario': '{"username":"vice_fan"}',
      });

      await deps.favoritos.carregar();

      expect(tentativas, 2);
      expect(
          deps.favoritos.favoritos.single.filme.titulo, 'A Viagem de Chihiro');
      expect(deps.storage.accessToken, 'novo-access');
    });

    test('alternar adiciona e remove na API', () async {
      final api = ApiFalsa()
        ..quando('GET filmes/', filmesApi)
        ..quando('GET favoritos/', [])
        ..quando('POST favoritos/', {'id': 55, 'filme': filmesApi[1]}, 201)
        ..quando('DELETE favoritos/55/', null, 204);
      final deps = await criarDependencias(api, salvos: {
        'viceflix_access': 'acc',
        'viceflix_usuario': '{"username":"vice_fan"}',
      });
      final ponyo = (await deps.filmes.listar())[1];
      await deps.favoritos.carregar();
      expect(deps.favoritos.ehFavorito(ponyo), isFalse);

      expect(await deps.favoritos.alternar(ponyo), isTrue);
      expect(jsonDecode(api.chamadas.last.body), {'filme': 2});
      expect(api.chamadas.last.headers['Authorization'], 'Bearer acc');
      expect(deps.favoritos.ehFavorito(ponyo), isTrue);

      expect(await deps.favoritos.alternar(ponyo), isFalse);
      expect(api.vezes('DELETE favoritos/55/'), 1);
      expect(deps.favoritos.ehFavorito(ponyo), isFalse);
    });
  });
}
