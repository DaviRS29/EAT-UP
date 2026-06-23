import 'garcom.dart';
import 'item_pedido.dart';

class Comanda {
  final int numeroMesa;
  List<ItemPedido> itens;
  bool estaAberta;
  Garcom? garcom;

  Comanda({
    required this.numeroMesa,
    List<ItemPedido>? itens,
    this.estaAberta = false,
    this.garcom,
  }) : itens = itens ?? [];

  double get totalComanda =>
      itens.fold(0, (soma, item) => soma + item.totalItem);
}
