import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/produto.dart';

class ModalProduto {
  static void show(
    BuildContext context, {
    Produto? editar,
    required Function(String, double, String) onSalvar,
  }) {
    final nomeController = TextEditingController(text: editar?.nome);
    final precoController =
        TextEditingController(text: editar?.preco.toString());
    String categoria = editar?.categoria ?? 'Bebidas';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(editar == null ? 'Novo Produto' : 'Editar Produto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomeController,
                  decoration: const InputDecoration(labelText: 'Nome'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: precoController,
                  decoration: const InputDecoration(labelText: 'Preço'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: categoria,
                  items: ['Bebidas', 'Petiscos', 'Pratos', 'Sobremesas', 'Outros']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setLocal(() => categoria = v!),
                  decoration: const InputDecoration(labelText: 'Categoria'),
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
              style:
                  FilledButton.styleFrom(backgroundColor: AppColors.orange),
              onPressed: () {
                final nome = nomeController.text;
                final preco = double.tryParse(precoController.text) ?? 0.0;
                onSalvar(nome, preco, categoria);
                Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
