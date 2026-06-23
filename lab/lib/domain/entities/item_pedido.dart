import 'produto.dart';

class ItemPedido {
  final Produto produto;
  int quantidade;

  ItemPedido({required this.produto, this.quantidade = 1});

  double get totalItem => produto.preco * quantidade;

  Map<String, dynamic> toMap() => {
        'produto': produto.toMap(),
        'quantidade': quantidade,
        'total': totalItem,
      };
}
