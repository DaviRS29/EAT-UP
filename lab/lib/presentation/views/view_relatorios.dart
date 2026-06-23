import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/historico_venda.dart';

class ViewRelatorios extends StatelessWidget {
  final List<HistoricoVenda> historico;
  final double totalFaturado;
  final int itensTotais;

  const ViewRelatorios({
    super.key,
    required this.historico,
    required this.totalFaturado,
    required this.itensTotais,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RESUMO DE VENDAS',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 24),
          _buildCards(),
          const SizedBox(height: 24),
          const Text(
            'ÚLTIMAS VENDAS',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          Expanded(child: _buildLista()),
        ],
      ),
    );
  }

  Widget _buildCards() {
    return Row(
      children: [
        _StatCard(
          title: 'Total Faturado',
          value: AppFormatters.formatCurrency(totalFaturado),
          icon: Icons.payments_rounded,
          color: AppColors.green,
        ),
        const SizedBox(width: 16),
        _StatCard(
          title: 'Mesas Atendidas',
          value: historico.length.toString(),
          icon: Icons.check_circle_rounded,
          color: AppColors.orange,
        ),
        const SizedBox(width: 16),
        _StatCard(
          title: 'Itens Vendidos',
          value: itensTotais.toString(),
          icon: Icons.shopping_bag_rounded,
          color: Colors.blue,
        ),
      ],
    );
  }

  Widget _buildLista() {
    if (historico.isEmpty) {
      return const Center(child: Text('Nenhuma venda registrada hoje.'));
    }
    return ListView.separated(
      itemCount: historico.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final venda = historico[index];
        return ListTile(
          leading: const Icon(Icons.receipt_long, color: AppColors.muted),
          title: Text('Mesa ${venda.numeroMesa} - ${AppFormatters.formatCurrency(venda.total)}'),
          subtitle: Text('Garçom: ${venda.nomeGarcom ?? "Não atribuído"} • ${venda.quantidadeItens} itens'),
          trailing: Text(
            AppFormatters.formatDateTime(venda.hora),
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
