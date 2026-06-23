class Produto {
  final String id;
  final String nome;
  final double preco;
  final String categoria;
  final String descricao;
  final String? imagem;

  const Produto({
    required this.id,
    required this.nome,
    required this.preco,
    this.categoria = 'Outros',
    this.descricao = '',
    this.imagem,
  });

  Produto copyWith({
    String? id,
    String? nome,
    double? preco,
    String? categoria,
    String? descricao,
    String? imagem,
  }) {
    return Produto(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      preco: preco ?? this.preco,
      categoria: categoria ?? this.categoria,
      descricao: descricao ?? this.descricao,
      imagem: imagem ?? this.imagem,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'preco': preco,
        'categoria': categoria,
        'descricao': descricao,
        'imagem': imagem,
      };

  factory Produto.fromMap(Map<String, dynamic> map) => Produto(
        id: map['id'] as String,
        nome: map['nome'] as String,
        preco: (map['preco'] as num).toDouble(),
        categoria: map['categoria'] as String? ?? 'Outros',
        descricao: map['descricao'] as String? ?? '',
        imagem: map['imagem'] as String?,
      );
}
