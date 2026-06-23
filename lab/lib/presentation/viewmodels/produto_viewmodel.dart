import 'package:flutter/material.dart';
import '../../domain/entities/produto.dart';
import '../../domain/repositories/i_repositories.dart';

class ProdutoViewModel extends ChangeNotifier {
  final IProdutoRepository _repo;
  List<Produto> _produtos = [];

  ProdutoViewModel(this._repo) {
    carregarProdutos();
  }

  List<Produto> get produtos => _produtos;

  List<String> get categorias =>
      _produtos.map((p) => p.categoria).toSet().toList()..sort();

  Future<void> carregarProdutos() async {
    _produtos = await _repo.listarTodos();
    notifyListeners();
  }

  Future<void> adicionar(String nome, double preco, String categoria) async {
    await _repo.adicionar(Produto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      nome: nome,
      preco: preco,
      categoria: categoria,
    ));
    await carregarProdutos();
  }

  Future<void> atualizar(Produto produto) async {
    await _repo.atualizar(produto);
    await carregarProdutos();
  }

  Future<void> remover(String id) async {
    await _repo.remover(id);
    await carregarProdutos();
  }
}
