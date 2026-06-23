import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/comanda.dart';

class MesaCard extends StatelessWidget {
  final Comanda comanda;
  final bool selected;
  final VoidCallback onTap;

  const MesaCard({
    super.key,
    required this.comanda,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? AppColors.orangeLight : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.orange
                : (comanda.estaAberta ? AppColors.orangeMid : AppColors.border),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.orange.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.table_restaurant_rounded,
              color: comanda.estaAberta ? AppColors.orange : AppColors.muted,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              'Mesa ${comanda.numeroMesa}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: comanda.estaAberta ? AppColors.orangeDark : Colors.black87,
              ),
            ),
            if (comanda.estaAberta) ...[
              const SizedBox(height: 4),
              Text(
                AppFormatters.formatCurrency(comanda.totalComanda),
                style: const TextStyle(
                  color: AppColors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
