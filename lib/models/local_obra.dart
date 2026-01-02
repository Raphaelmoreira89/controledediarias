class LocalObra {
  final String id;
  final String nome; // O nome da obra deve ser registrado por numero
  final String endereco;
  final String responsavel;

  LocalObra({
    required this.id,
    required this.nome,
    required this.endereco,
    required this.responsavel,
  });

  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'endereco': endereco,
      'responsavel': responsavel,
    };
  }

  factory LocalObra.fromMap(String id, Map<String, dynamic> map) {
    return LocalObra(
      id: id,
      nome: map['nome'] ?? '',
      endereco: map['endereco'] ?? '',
      responsavel: map['responsavel'] ?? '',
    );
  }
}
