import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/comanda.dart';
import '../../domain/entities/garcom.dart';
import '../../domain/entities/produto.dart';

class PainelMesa extends StatelessWidget {
  final Comanda? comanda;
  final List<Garcom> garcons;
  final List<Produto> produtos;
  final Function(Produto) onAdicionarItem;
  final Function(int, int) onAlterarQuantidade;
  final Function(Garcom?) onAtribuirGarcom;
  final VoidCallback onFecharConta;

  const PainelMesa({
    super.key,
    required this.comanda,
    required this.garcons,
    required this.produtos,
    required this.onAdicionarItem,
    required this.onAlterarQuantidade,
    required this.onAtribuirGarcom,
    required this.onFecharConta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(left: BorderSide(color: AppColors.border)),
      ),
      child: comanda == null ? _buildEmpty() : _buildContent(context),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.touch_app_outlined, size: 48, color: AppColors.border),
          SizedBox(height: 16),
          Text('Selecione uma mesa\npara ver os detalhes',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      children: [
        _header(),
        _garcomSelector(),
        const Divider(),
        _addProdutoButton(context),
        const SizedBox(height: 8),
        Expanded(child: _listaItens()),
        _footer(),
      ],
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.bg,
      child: Row(
        children: [
          const Icon(Icons.receipt_long, color: AppColors.orange, size: 20),
          const SizedBox(width: 10),
          Text(
            'PEDIDO MESA ${comanda!.numeroMesa}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _garcomSelector() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: DropdownButtonFormField<Garcom>(
        value: comanda!.garcom,
        hint: const Text('Atribuir garçom', style: TextStyle(fontSize: 12)),
        isExpanded: true,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: garcons.map((g) => DropdownMenuItem(value: g, child: Text(g.nome, style: const TextStyle(fontSize: 12)))).toList(),
        onChanged: onAtribuirGarcom,
      ),
    );
  }

  Widget _addProdutoButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: OutlinedButton.icon(
        onPressed: () => _showAddProductModal(context),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('ADICIONAR PRODUTO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 40),
          foregroundColor: AppColors.orange,
          side: const BorderSide(color: AppColors.orange),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  void _showAddProductModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Selecionar Produto'),
        content: SizedBox(
          width: 400,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: produtos.length,
            itemBuilder: (context, index) {
              final p = produtos[index];
              return ListTile(
                title: Text(p.nome),
                subtitle: Text(AppFormatters.formatCurrency(p.preco)),
                trailing: const Icon(Icons.add, color: AppColors.orange),
                onTap: () {
                  onAdicionarItem(p);
                  Navigator.pop(ctx);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('FECHAR')),
        ],
      ),
    );
  }

  Widget _listaItens() {
    if (comanda!.itens.isEmpty) {
      return const Center(child: Text('Nenhum item adicionado', style: TextStyle(color: AppColors.muted, fontSize: 12)));
    }
    return ListView.builder(
      itemCount: comanda!.itens.length,
      itemBuilder: (context, index) {
        final item = comanda!.itens[index];
        return ListTile(
          dense: true,
          title: Text(item.produto.nome, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          subtitle: Text(AppFormatters.formatCurrency(item.produto.preco), style: const TextStyle(fontSize: 10)),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 18, color: AppColors.orange),
                onPressed: () => onAlterarQuantidade(index, -1),
              ),
              Text('${item.quantidade}', style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, size: 18, color: AppColors.orange),
                onPressed: () => onAlterarQuantidade(index, 1),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _footer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.muted)),
              Text(
                AppFormatters.formatCurrency(comanda!.totalComanda),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.green),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: comanda!.itens.isEmpty ? null : onFecharConta,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('FECHAR CONTA', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
