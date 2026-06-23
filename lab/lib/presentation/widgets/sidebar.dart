import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class AppSidebar extends StatelessWidget {
  final int navIndex;
  final ValueChanged<int> onNavTap;
  final VoidCallback onConfigurar;

  const AppSidebar({
    super.key,
    required this.navIndex,
    required this.onNavTap,
    required this.onConfigurar,
  });

  static const _items = [
    (Icons.grid_view_rounded, 'Mesas'),
    (Icons.menu_book_rounded, 'Cardápio'),
    (Icons.people_rounded, 'Equipe'),
    (Icons.bar_chart_rounded, 'Caixa'),
    (Icons.qr_code_2_rounded, 'QR Code'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      color: AppColors.sidebar,
      child: Column(
        children: [
          const SizedBox(height: 16),
          _logo(),
          const SizedBox(height: 16),
          ..._items.asMap().entries.map(
                (e) => _NavItem(
                  icon: e.value.$1,
                  label: e.value.$2,
                  active: navIndex == e.key,
                  onTap: () => onNavTap(e.key),
                ),
              ),
          const Spacer(),
          _NavItem(
            icon: Icons.settings_rounded,
            label: 'Config',
            active: false,
            onTap: onConfigurar,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _logo() => Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.orange,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: const Text(
          'EU',
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 0.5),
        ),
      );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: active ? AppColors.orange : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  color: active ? Colors.white : AppColors.muted, size: 22),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 8,
                  color: active ? Colors.white : AppColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
