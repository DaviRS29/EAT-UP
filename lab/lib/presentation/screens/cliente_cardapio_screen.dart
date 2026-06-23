import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/produto.dart';
import '../viewmodels/menu_digital_viewmodel.dart';

class ClienteCardapioScreen extends StatefulWidget {
  final List<Produto> produtos;
  final int numeroMesa;

  const ClienteCardapioScreen({
    super.key,
    required this.produtos,
    required this.numeroMesa,
  });

  @override
  State<ClienteCardapioScreen> createState() => _ClienteCardapioScreenState();
}

class _ClienteCardapioScreenState extends State<ClienteCardapioScreen> {
  late MenuDigitalViewModel _viewModel;
  final TextEditingController _searchController = TextEditingController();
  bool _mostrarBusca = false;

  @override
  void initState() {
    super.initState();
    _viewModel = MenuDigitalViewModel();
    _viewModel.carregarCardapio(widget.produtos);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.orange,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cardápio Digital'),
            Text(
              'Mesa ${widget.numeroMesa}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        elevation: 0,
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return Column(
            children: [
              // Barra de busca
              Padding(
                padding: const EdgeInsets.all(16),
                child: _mostrarBusca
                    ? TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Buscar produto...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _mostrarBusca = false);
                              _viewModel.carregarCardapio(widget.produtos);
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onChanged: (termo) {
                          setState(() {});
                        },
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Categorias',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.search),
                            onPressed: () {
                              setState(() => _mostrarBusca = true);
                            },
                          ),
                        ],
                      ),
              ),
              // Abas de categorias
              if (!_mostrarBusca)
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _viewModel.categorias.length,
                    itemBuilder: (context, i) {
                      final cat = _viewModel.categorias[i];
                      final isSelected = cat == _viewModel.categoriaSelecionada;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat),
                          selected: isSelected,
                          onSelected: (_) {
                            _viewModel.filtrarPorCategoria(cat);
                          },
                          backgroundColor: Colors.white,
                          selectedColor: AppColors.orange,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.orange
                                : AppColors.border,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 8),
              // Grid de produtos
              Expanded(
                child: _construirGridProdutos(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _construirGridProdutos() {
    final produtos = _mostrarBusca
        ? _viewModel.buscarProdutos(_searchController.text)
        : _viewModel.produtosFiltrados;

    if (produtos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.fastfood_outlined,
              size: 64,
              color: AppColors.muted,
            ),
            const SizedBox(height: 16),
            const Text(
              'Nenhum produto encontrado',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: produtos.length,
      itemBuilder: (context, i) {
        final produto = produtos[i];
        return _CartaoProduto(produto: produto);
      },
    );
  }
}

class _CartaoProduto extends StatelessWidget {
  final Produto produto;

  const _CartaoProduto({required this.produto});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () {
          _mostrarDetalhes(context);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagem ou placeholder
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                color: Colors.grey[200],
                child: produto.imagem != null
                    ? Image.network(
                        produto.imagem!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _construirPlaceholder(),
                      )
                    : _construirPlaceholder(),
              ),
            ),
            // Info do produto
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      produto.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      produto.descricao,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'R\$ ${produto.preco.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirPlaceholder() {
    return Container(
      color: Colors.grey[200],
      child: Icon(
        Icons.fastfood_outlined,
        size: 40,
        color: Colors.grey[400],
      ),
    );
  }

  void _mostrarDetalhes(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  produto.nome,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Categoria: ${produto.categoria}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              produto.descricao,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'R\$ ${produto.preco.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.orange,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${produto.nome} adicionado ao pedido!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  Navigator.pop(context);
                },
                child: const Text(
                  'Adicionar Pedido',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
