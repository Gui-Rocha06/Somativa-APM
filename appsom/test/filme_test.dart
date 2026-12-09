import 'package:flutter_test/flutter_test.dart';
import 'package:viceflix/core/utils/formatadores.dart';
import 'package:viceflix/models/filme.dart';

void main() {
  group('Filme.fromJson', () {
    test('lê o formato da API Django', () {
      final filme = Filme.fromJson({
        'id': 2,
        'titulo': 'Ponyo',
        'ano_lancamento': 2006,
        'imagem': 'https://img/ponyo.jpg',
        'duracao': '2.3 horas',
        'nota': 3,
        'genero': 'Animação',
      });
      expect(filme.id, 2);
      expect(filme.titulo, 'Ponyo');
      expect(filme.anoLancamento, 2006);
      expect(filme.duracaoFormatada, '2h18min');
      expect(filme.nota, 3);
      expect(filme.notaTexto, '3');
    });

    test('lê o formato do JSON de referência (chaves com acento)', () {
      final filme = Filme.fromJson({
        'nome': 'Eu sou o Rocky',
        'imagem': 'https://img/rocky.webp',
        'duração': '2,8 horas',
        'ano de lançamento': '2026',
        'nota': '5',
      });
      expect(filme.id, isNull);
      expect(filme.titulo, 'Eu sou o Rocky');
      expect(filme.anoLancamento, 2026);
      expect(filme.duracaoFormatada, '2h48min');
      expect(filme.nota, 5);
    });

    test('campos ausentes não quebram a tela', () {
      final filme = Filme.fromJson({'id': 9});
      expect(filme.titulo, 'Sem título');
      expect(filme.anoTexto, 'Ano n/d');
      expect(filme.notaTexto, '—');
      expect(filme.duracaoFormatada, 'Duração n/d');
    });
  });

  group('formatadores', () {
    test('formatarDuracao', () {
      expect(formatarDuracao('2 horas'), '2h');
      expect(formatarDuracao('3 horas'), '3h');
      expect(formatarDuracao('95 min'), '1h35min');
      expect(formatarDuracao('45 minutos'), '45min');
      expect(formatarDuracao('longa'), 'longa');
    });

    test('iniciais', () {
      expect(iniciais('Ana Clara'), 'AC');
      expect(iniciais('vice_fan'), 'VF');
      expect(iniciais('marcos'), 'MA');
      expect(iniciais(''), '?');
    });
  });
}
