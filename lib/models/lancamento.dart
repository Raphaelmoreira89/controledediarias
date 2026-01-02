class Lancamento {
  final String id;
  final String colaboradorId;
  final String lancadorId; // Adicionado para Rastreabilidade (Auditoria)
  final DateTime data;
  final double horasNormais;
  final double horasExtras;
  final double vales;
  final bool isFeriado;
  final String localId;
  final bool isFechado;

  Lancamento({
    required this.id,
    required this.colaboradorId,
    required this.lancadorId,
    required this.data,
    this.horasNormais = 8.0,
    this.horasExtras = 0.0,
    this.vales = 0.0,
    this.isFeriado = false,
    required this.localId,
    this.isFechado = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'colaboradorId': colaboradorId,
      'lancadorId': lancadorId,
      'data': data.toIso8601String(),
      'horasNormais': horasNormais,
      'horasExtras': horasExtras,
      'vales': vales,
      'isFeriado': isFeriado,
      'localId': localId,
      'isFechado': isFechado,
    };
  }

  factory Lancamento.fromMap(Map<String, dynamic> map) {
    return Lancamento(
      id: map['id'] ?? '',
      colaboradorId: map['colaboradorId'] ?? '',
      lancadorId: map['lancadorId'] ?? 'Desconhecido',
      data: DateTime.parse(map['data']),
      horasNormais: (map['horasNormais'] ?? 0.0).toDouble(),
      horasExtras: (map['horasExtras'] ?? 0.0).toDouble(),
      vales: (map['vales'] ?? 0.0).toDouble(),
      isFeriado: map['isFeriado'] ?? false,
      localId: map['localId'] ?? '',
      isFechado: map['isFechado'] ?? false,
    );
  }
}
