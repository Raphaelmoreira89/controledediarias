enum RegimeTrabalho { clt, diarista, empreitada }

class Colaborador {
  final String id;
  final String nome;
  final RegimeTrabalho regime;
  final double valorBase; 
  final List<String> locaisAtribuidos; // Agora suporta múltiplas obras
  final String chavePix;
  final String telefone;
  final String cpf;

  Colaborador({
    required this.id,
    required this.nome,
    required this.regime,
    required this.valorBase,
    this.locaisAtribuidos = const [],
    this.chavePix = '',
    this.telefone = '',
    this.cpf = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'regime': regime.name,
      'valorBase': valorBase,
      'locaisAtribuidos': locaisAtribuidos,
      'chavePix': chavePix,
      'telefone': telefone,
      'cpf': cpf,
    };
  }

  factory Colaborador.fromMap(String id, Map<String, dynamic> map) {
    return Colaborador(
      id: id,
      nome: map['nome'] ?? '',
      regime: RegimeTrabalho.values.byName(map['regime'] ?? 'diarista'),
      valorBase: (map['valorBase'] ?? 0.0).toDouble(),
      locaisAtribuidos: List<String>.from(map['locaisAtribuidos'] ?? []),
      chavePix: map['chavePix'] ?? '',
      telefone: map['telefone'] ?? '',
      cpf: map['cpf'] ?? '',
    );
  }
}
