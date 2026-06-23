import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/comanda.dart';
import '../../domain/entities/garcom.dart';

class ViewGarcons extends StatelessWidget {
  final List<Garcom> garcons;
  final List<Comanda> comandas;
  final VoidCallback onNovoGarcom;
  final Function(String) onRemoverGarcom;

  const ViewGarcons({
    super.key,
    required this.garcons,
    required this.comandas,
    required this.onNovoGarcom,
    required this.onRemoverGarcom,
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
                'EQUIPE DE GARÇONS',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              ElevatedButton.icon(
                onPressed: onNovoGarcom,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('NOVO GARÇOM'),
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
              itemCount: garcons.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (context, index) {
                final g = garcons[index];
                final mesasAtivas = comandas.where((c) => c.garcom?.id == g.id && c.estaAberta).length;
                
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.orangeMid,
                    child: Text(
                      g.iniciais,
                      style: const TextStyle(color: AppColors.orangeDark, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  title: Text(g.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Código: ${g.codigo}', style: const TextStyle(fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _mesasBadge(mesasAtivas),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.red),
                        onPressed: () => onRemoverGarcom(g.id),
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

  Widget _mesasBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: count > 0 ? AppColors.greenLight : AppColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: count > 0 ? AppColors.green : AppColors.border),
      ),
      child: Text(
        '$count mesas ativas',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: count > 0 ? AppColors.green : AppColors.muted,
        ),
      ),
    );
  }
}
