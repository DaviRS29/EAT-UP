import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';

class AppTopBar extends StatelessWidget {
  final int navIndex;
  final int mesasOcupadas;
  final int mesasLivres;
  final double totalEmAberto;
  final int quantidadeMesas;
  final VoidCallback onConfigurarMesas;

  const AppTopBar({
    super.key,
    required this.navIndex,
    required this.mesasOcupadas,
    required this.mesasLivres,
    required this.totalEmAberto,
    required this.quantidadeMesas,
    required this.onConfigurarMesas,
  });

  static const _titles = [
    'MESAS — VISÃO GERAL',
    'CARDÁPIO DE PRODUTOS',
    'EQUIPE DE GARÇONS',
    'RELATÓRIO DE CAIXA',
    'CARDÁPIO VIRTUAL — QR CODE',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(
            _titles[navIndex],
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 0.8,
              color: AppColors.orangeDark,
            ),
          ),
          const Spacer(),
          if (navIndex == 0) ...[
            _StatChip(
              icon: Icons.circle,
              label: '$mesasOcupadas ocupadas',
              color: AppColors.red,
            ),
            const SizedBox(width: 10),
            _StatChip(
              icon: Icons.circle,
              label: '$mesasLivres livres',
              color: AppColors.green,
            ),
            const SizedBox(width: 10),
            _StatChip(
              icon: Icons.attach_money,
              label: '${AppFormatters.formatCurrency(totalEmAberto)} em aberto',
              color: AppColors.orange,
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: onConfigurarMesas,
              icon: const Icon(Icons.table_restaurant, size: 16),
              label: Text('$quantidadeMesas mesas'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.orangeDark,
                side: const BorderSide(color: AppColors.orange),
                visualDensity: VisualDensity.compact,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bg,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 9, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ),
    );
  }
}
