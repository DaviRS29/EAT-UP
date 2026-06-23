import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/produto.dart';

class ViewProdutos extends StatelessWidget {
  final List<Produto> produtos;
  final int? mesaSelecionada;
  final VoidCallback onNovoProduto;
  final Function(Produto) onEditarProduto;
  final Function(String) onRemoverProduto;
  final Function(Produto) onAdicionarAMesa;

  const ViewProdutos({
    super.key,
    required this.produtos,
    this.mesaSelecionada,
    required this.onNovoProduto,
    required this.onEditarProduto,
    required this.onRemoverProduto,
    required this.onAdicionarAMesa,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'GERENCIAR CARDÁPIO',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              ElevatedButton.icon(
                onPressed: onNovoProduto,
                icon: const Icon(Icons.add),
                label: const Text('NOVO PRODUTO'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.separated(
              itemCount: produtos.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final p = produtos[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.orangeLight,
                    child: const Icon(Icons.restaurant, color: AppColors.orange, size: 20),
                  ),
                  title: Text(p.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(p.categoria, style: const TextStyle(fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppFormatters.formatCurrency(p.preco),
                        style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Botão para adicionar à mesa selecionada
                      IconButton(
                        icon: Icon(
                          Icons.add_shopping_cart,
                          color: mesaSelecionada != null ? AppColors.orange : AppColors.border,
                        ),
                        tooltip: 'Adicionar à Mesa ${mesaSelecionada != null ? mesaSelecionada! + 1 : ""}',
                        onPressed: mesaSelecionada != null ? () => onAdicionarAMesa(p) : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: AppColors.muted),
                        onPressed: () => onEditarProduto(p),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.red),
                        onPressed: () => onRemoverProduto(p.id),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
