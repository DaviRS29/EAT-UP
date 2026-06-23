import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ModalConfigurarMesas {
  static void show(
    BuildContext context, {
    required int quantidadeAtual,
    required ValueChanged<int> onConfirmar,
  }) {
    int novaQtd = quantidadeAtual;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(children: [
            Icon(Icons.table_restaurant, color: AppColors.orange),
            SizedBox(width: 8),
            Text('Configurar mesas'),
          ]),
          content: SizedBox(
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Quantidade atual: $quantidadeAtual mesas',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Quantidade:', style: TextStyle(fontWeight: FontWeight.w500)),
                    const Spacer(),
                    IconButton(
                      onPressed: novaQtd > 1 ? () => setLocal(() => novaQtd--) : null,
                      icon: const Icon(Icons.remove_circle_outline),
                      color: AppColors.orange,
                    ),
                    SizedBox(
                      width: 48,
                      child: Text('$novaQtd', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      onPressed: novaQtd < 100 ? () => setLocal(() => novaQtd++) : null,
                      icon: const Icon(Icons.add_circle_outline),
                      color: AppColors.orange,
                    ),
                  ],
                ),
                Slider(
                  value: novaQtd.toDouble(),
                  min: 1,
                  max: 100,
                  divisions: 99,
                  activeColor: AppColors.orange,
                  label: '$novaQtd mesas',
                  onChanged: (v) => setLocal(() => novaQtd = v.round()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.orange),
              onPressed: () {
                onConfirmar(novaQtd);
                Navigator.pop(ctx);
              },
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
  }
}
