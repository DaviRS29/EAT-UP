import 'package:flutter/material.dart';
import '../../domain/entities/comanda.dart';
import '../widgets/mesa_card.dart';

class ViewMesas extends StatelessWidget {
  final List<Comanda> comandas;
  final int? mesaSelecionada;
  final Function(int) onSelecionarMesa;

  const ViewMesas({
    super.key,
    required this.comandas,
    this.mesaSelecionada,
    required this.onSelecionarMesa,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 5,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
        ),
        itemCount: comandas.length,
        itemBuilder: (context, index) {
          return MesaCard(
            comanda: comandas[index],
            selected: mesaSelecionada == index,
            onTap: () => onSelecionarMesa(index),
          );
        },
      ),
    );
  }
}
