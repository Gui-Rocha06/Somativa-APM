/// Funções de formatação usadas pelas telas.
library;

/// Converte a duração vinda da API em um texto curto.
///
/// Exemplos: "2 horas" → "2h", "2.3 horas" → "2h18min",
/// "2,8 horas" → "2h48min", "95 min" → "1h35min".
/// Textos em outro formato são devolvidos como vieram.
String formatarDuracao(String? bruta) {
  final texto = (bruta ?? '').trim().toLowerCase();
  if (texto.isEmpty) return 'Duração n/d';

  final numero = RegExp(r'(\d+(?:[.,]\d+)?)').firstMatch(texto);
  if (numero == null) return bruta!.trim();
  final valor = double.parse(numero.group(1)!.replaceAll(',', '.'));

  int minutosTotais;
  if (texto.contains('min')) {
    minutosTotais = valor.round();
  } else if (texto.contains('h')) {
    minutosTotais = (valor * 60).round();
  } else {
    return bruta!.trim();
  }

  final horas = minutosTotais ~/ 60;
  final minutos = minutosTotais % 60;
  if (horas == 0) return '${minutos}min';
  if (minutos == 0) return '${horas}h';
  return '${horas}h${minutos.toString().padLeft(2, '0')}min';
}

/// Converte valores que podem chegar como número ou texto ("2004", 5, "4.5").
int? paraInteiro(Object? valor) {
  if (valor == null) return null;
  if (valor is int) return valor;
  if (valor is num) return valor.round();
  final texto = valor.toString().trim().replaceAll(',', '.');
  return int.tryParse(texto) ?? double.tryParse(texto)?.round();
}

double? paraDecimal(Object? valor) {
  if (valor == null) return null;
  if (valor is num) return valor.toDouble();
  return double.tryParse(valor.toString().trim().replaceAll(',', '.'));
}

/// Iniciais para o avatar: "Ana Clara" → "AC", "vice_fan" → "VI".
String iniciais(String nome) {
  final partes = nome
      .trim()
      .split(RegExp(r'[\s._-]+'))
      .where((parte) => parte.isNotEmpty)
      .toList();
  if (partes.isEmpty) return '?';
  if (partes.length == 1) {
    final unico = partes.first;
    return unico.substring(0, unico.length >= 2 ? 2 : 1).toUpperCase();
  }
  return (partes.first[0] + partes.last[0]).toUpperCase();
}
