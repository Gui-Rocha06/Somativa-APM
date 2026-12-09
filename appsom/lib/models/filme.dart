import '../core/utils/formatadores.dart';

/// Filme do catálogo.
///
/// A API devolve `titulo`, `duracao`, `ano_lancamento` e `nota`; o JSON de
/// referência do enunciado usa `nome`, `duração`, `ano de lançamento` e `nota`.
/// [Filme.fromJson] aceita os dois formatos.
class Filme {
  const Filme({
    required this.id,
    required this.titulo,
    required this.imagem,
    required this.duracao,
    required this.anoLancamento,
    required this.nota,
    this.genero = '',
    this.sinopse = '',
  });

  final int? id;
  final String titulo;
  final String imagem;
  final String duracao;
  final int? anoLancamento;

  /// Nota de 1 a 5 (pode ser nula quando o filme ainda não foi avaliado).
  final double? nota;
  final String genero;
  final String sinopse;

  factory Filme.fromJson(Map<String, dynamic> json) {
    String texto(List<String> chaves) {
      for (final chave in chaves) {
        final valor = json[chave];
        if (valor != null && valor.toString().trim().isNotEmpty) {
          return valor.toString().trim();
        }
      }
      return '';
    }

    final titulo = texto(['titulo', 'nome']);
    return Filme(
      id: paraInteiro(json['id']),
      titulo: titulo.isEmpty ? 'Sem título' : titulo,
      imagem: texto(['imagem', 'poster', 'image']),
      duracao: texto(['duracao', 'duração']),
      anoLancamento: paraInteiro(
        json['ano_lancamento'] ?? json['ano de lançamento'] ?? json['ano'],
      ),
      nota: paraDecimal(json['nota']),
      genero: texto(['genero', 'gênero']),
      sinopse: texto(['sinopse', 'descricao']),
    );
  }

  String get duracaoFormatada => formatarDuracao(duracao);

  String get anoTexto => anoLancamento?.toString() ?? 'Ano n/d';

  /// "4.5" ou "5" quando inteiro; "—" quando não há nota.
  String get notaTexto {
    final valor = nota;
    if (valor == null) return '—';
    return valor == valor.roundToDouble()
        ? valor.toInt().toString()
        : valor.toStringAsFixed(1);
  }

  @override
  bool operator ==(Object other) =>
      other is Filme && other.id == id && other.titulo == titulo;

  @override
  int get hashCode => Object.hash(id, titulo);
}
