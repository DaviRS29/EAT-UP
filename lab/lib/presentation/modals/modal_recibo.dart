import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/comanda.dart';

class ModalRecibo {
  static void show(
    BuildContext context, {
    required Comanda comanda,
    required VoidCallback onConfirmar,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.receipt_long, color: AppColors.orange),
            const SizedBox(width: 8),
            Text('Recibo Mesa ${comanda.numeroMesa}'),
          ],
        ),
        content: SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (comanda.garcom != null) ...[
                Text('Atendido por: ${comanda.garcom!.nome}',
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                const Divider(height: 24),
              ],
              const Text('Itens do Pedido:',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.muted)),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: comanda.itens.length,
                  itemBuilder: (context, index) {
                    final item = comanda.itens[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.quantidade}x ${item.produto.nome}',
                              style: const TextStyle(fontSize: 13)),
                          Text(AppFormatters.formatCurrency(item.totalItem),
                              style: const TextStyle(fontSize: 13)),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TOTAL A PAGAR',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    AppFormatters.formatCurrency(comanda.totalComanda),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                        color: AppColors.green),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Deseja confirmar o pagamento e liberar a mesa?',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.green),
            onPressed: () {
              onConfirmar();
              Navigator.pop(ctx);
            },
            child: const Text('Confirmar Pagamento'),
          ),
        ],
      ),
    );
  }
}
