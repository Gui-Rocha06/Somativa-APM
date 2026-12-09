import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:viceflix/app.dart';
import 'package:viceflix/app_scope.dart';
import 'package:viceflix/core/theme/app_theme.dart';
import 'package:viceflix/services/sessao_storage.dart';

const urlTeste = 'https://api.teste/api/';

/// Filmes no formato que a API Django devolve.
final filmesApi = [
  {
    'id': 1,
    'titulo': 'A Viagem de Chihiro',
    'sinopse': 'Chihiro entra em um mundo mágico.',
    'genero': 'Animação / Fantasia',
    'ano_lancamento': 2004,
    'imagem': 'https://img.teste/chihiro.jpg',
    'duracao': '2 horas',
    'nota': 5,
  },
  {
    'id': 2,
    'titulo': 'Ponyo',
    'sinopse': 'Uma peixinha que sonha em ser humana.',
    'genero': 'Animação',
    'ano_lancamento': 2006,
    'imagem': 'https://img.teste/ponyo.jpg',
    'duracao': '2.3 horas',
    'nota': 3,
  },
];

http.Response json(Object? corpo, [int status = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(corpo)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// API falsa: o teste registra respostas por "MÉTODO caminho".
class ApiFalsa {
  final Map<String, Future<http.Response> Function(http.Request)> rotas = {};
  final List<http.Request> chamadas = [];

  void quando(String rota, Object? corpo, [int status = 200]) {
    rotas[rota] = (_) async => json(corpo, status);
  }

  int vezes(String rota) => chamadas
      .where(
          (r) => '${r.method} ${r.url.path.replaceFirst('/api/', '')}' == rota)
      .length;

  MockClient get client => MockClient((requisicao) async {
        chamadas.add(requisicao);
        final chave =
            '${requisicao.method} ${requisicao.url.path.replaceFirst('/api/', '')}';
        final resposta = rotas[chave];
        if (resposta == null) return json({'detail': 'Não encontrado.'}, 404);
        return resposta(requisicao);
      });
}

Future<AppDependencias> criarDependencias(
  ApiFalsa api, {
  Map<String, Object> salvos = const {},
}) async {
  SharedPreferences.setMockInitialValues(salvos);
  final storage = SessaoStorage();
  await storage.carregar();
  return AppDependencias(
      storage: storage, client: api.client, baseUrl: urlTeste);
}

Future<void> abrirApp(
  WidgetTester tester,
  AppDependencias dependencias, {
  String rota = '/login',
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ViceFlixApp(
    dependencias: dependencias,
    tema: AppTheme.criar(fontesGoogle: false),
    rotaInicial: rota,
  ));
  await tester.pump();
}
