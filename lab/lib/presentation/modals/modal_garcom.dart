import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class ModalGarcom {
  static void show(
    BuildContext context, {
    required Function(String, String) onSalvar,
  }) {
    final nomeController = TextEditingController();
    final codigoController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Novo Garçom'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomeController,
              decoration: const InputDecoration(labelText: 'Nome Completo'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: codigoController,
              decoration: const InputDecoration(labelText: 'Código (ex: G001)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.orange),
            onPressed: () {
              onSalvar(nomeController.text, codigoController.text);
              Navigator.pop(ctx);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }
}
