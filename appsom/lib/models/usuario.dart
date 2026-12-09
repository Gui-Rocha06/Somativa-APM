/// Usuário autenticado, como retornado por `POST /api/token/` no campo `user`.
class Usuario {
  const Usuario({
    required this.username,
    this.id,
    this.nome = '',
    this.email = '',
  });

  final int? id;
  final String username;
  final String nome;
  final String email;

  /// Nome para exibição: o nome cadastrado ou, se vazio, o usuário.
  String get nomeExibicao => nome.trim().isNotEmpty ? nome.trim() : username;

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        id: json['id'] is int ? json['id'] as int : null,
        username: (json['username'] ?? '').toString(),
        nome: (json['nome'] ?? json['first_name'] ?? '').toString(),
        email: (json['email'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'nome': nome,
        'email': email,
      };
}
