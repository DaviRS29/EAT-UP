import '../entities/comanda.dart';
import '../entities/produto.dart';
import '../entities/historico_venda.dart';
import '../entities/item_pedido.dart';

class AdicionarItemUseCase {
  void execute(Comanda comanda, Produto produto) {
    comanda.estaAberta = true;
    final index = comanda.itens.indexWhere((i) => i.produto.id == produto.id);
    if (index != -1) {
      comanda.itens[index].quantidade++;
    } else {
      comanda.itens.add(ItemPedido(produto: produto));
    }
  }
}

class AlterarQuantidadeUseCase {
  bool execute(Comanda comanda, int itemIdx, int delta) {
    comanda.itens[itemIdx].quantidade += delta;
    if (comanda.itens[itemIdx].quantidade <= 0) {
      comanda.itens.removeAt(itemIdx);
      if (comanda.itens.isEmpty) comanda.estaAberta = false;
      return true;
    }
    return false;
  }
}

class FecharContaUseCase {
  HistoricoVenda execute(Comanda comanda) {
    final venda = HistoricoVenda(
      numeroMesa: comanda.numeroMesa,
      nomeGarcom: comanda.garcom?.nome,
      total: comanda.totalComanda,
      quantidadeItens: comanda.itens.fold(0, (s, i) => s + i.quantidade),
      hora: DateTime.now(),
    );
    return venda;
  }
}
