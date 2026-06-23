import 'package:flutter/material.dart';
import '../../domain/entities/produto.dart';

class MenuDigitalViewModel extends ChangeNotifier {
  List<Produto> _produtos = [];
  String _categoriaSelecionada = 'Todos';
  List<String> _categorias = [];

  // Getters
  List<Produto> get produtos => _produtos;
  String get categoriaSelecionada => _categoriaSelecionada;
  List<String> get categorias => _categorias;

  // Produtos filtrados por categoria
  List<Produto> get produtosFiltrados {
    if (_categoriaSelecionada == 'Todos') {
      return _produtos;
    }
    return _produtos
        .where((p) => p.categoria == _categoriaSelecionada)
        .toList();
  }

  /// Carregar cardápio para a mesa
  void carregarCardapio(List<Produto> produtos) {
    _produtos = produtos;
    _extrairCategorias();
    notifyListeners();
  }

  /// Extrair categorias únicas dos produtos
  void _extrairCategorias() {
    final cats = <String>{'Todos'};
    for (var p in _produtos) {
      if (p.categoria.isNotEmpty) {
        cats.add(p.categoria);
      }
    }
    _categorias = cats.toList();
  }

  /// Filtrar por categoria
  void filtrarPorCategoria(String categoria) {
    _categoriaSelecionada = categoria;
    notifyListeners();
  }

  /// Buscar produto por nome
  List<Produto> buscarProdutos(String termo) {
    if (termo.isEmpty) {
      return produtosFiltrados;
    }
    return produtosFiltrados
        .where((p) =>
            p.nome.toLowerCase().contains(termo.toLowerCase()) ||
            p.descricao.toLowerCase().contains(termo.toLowerCase()))
        .toList();
  }
}
