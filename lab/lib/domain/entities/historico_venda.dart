class HistoricoVenda {
  final int numeroMesa;
  final String? nomeGarcom;
  final double total;
  final int quantidadeItens;
  final DateTime hora;

  const HistoricoVenda({
    required this.numeroMesa,
    this.nomeGarcom,
    required this.total,
    required this.quantidadeItens,
    required this.hora,
  });

  Map<String, dynamic> toMap() => {
        'numeroMesa': numeroMesa,
        'garcom': nomeGarcom,
        'total': total,
        'quantidadeItens': quantidadeItens,
        'hora': hora.toIso8601String(),
      };
}
