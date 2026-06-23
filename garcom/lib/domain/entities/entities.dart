/// Produto recebido do servidor.
class Produto {
  final String id;
  final String nome;
  final double preco;
  final String categoria;

  const Produto({
    required this.id,
    required this.nome,
    required this.preco,
    required this.categoria,
  });

  factory Produto.fromMap(Map<String, dynamic> m) => Produto(
        id:        m['id'] as String,
        nome:      m['nome'] as String,
        preco:     (m['preco'] as num).toDouble(),
        categoria: m['categoria'] as String? ?? 'Outros',
      );
}

/// Item dentro de uma comanda.
class ItemComanda {
  final String produtoId;
  final String nome;
  final double preco;
  int quantidade;

  ItemComanda({
    required this.produtoId,
    required this.nome,
    required this.preco,
    required this.quantidade,
  });

  double get total => preco * quantidade;

  factory ItemComanda.fromMap(Map<String, dynamic> m) => ItemComanda(
        produtoId:  m['produto_id'] as String,
        nome:       m['nome'] as String,
        preco:      (m['preco'] as num).toDouble(),
        quantidade: m['quantidade'] as int,
      );
}

/// Estado de uma mesa recebido do servidor.
class MesaEstado {
  final int numero;
  bool aberta;
  String? garcom;
  List<ItemComanda> itens;
  double total;

  MesaEstado({
    required this.numero,
    required this.aberta,
    this.garcom,
    required this.itens,
    required this.total,
  });

  factory MesaEstado.fromMap(int numero, Map<String, dynamic> m) => MesaEstado(
        numero:  numero,
        aberta:  m['aberta'] as bool? ?? false,
        garcom:  m['garcom'] as String?,
        itens:   (m['itens'] as List<dynamic>? ?? [])
            .map((e) => ItemComanda.fromMap(e as Map<String, dynamic>))
            .toList(),
        total:   (m['total'] as num?)?.toDouble() ?? 0.0,
      );
}
