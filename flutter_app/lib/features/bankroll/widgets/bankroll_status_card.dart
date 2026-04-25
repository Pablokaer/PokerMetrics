import 'package:flutter/material.dart';
import '../models/dashboard_model.dart';
import '../../../core/theme/app_colors.dart';

class BankrollStatusCard extends StatelessWidget {
  final BankrollStatus status;
  const BankrollStatusCard({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final cfg = _config[status]!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cfg.bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(cfg.icon, color: cfg.color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Status da Bankroll', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  cfg.label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: cfg.color,
                  ),
                ),
                Text(cfg.description, style: Theme.of(context).textTheme.bodySmall),
              ]),
            ),
            Icon(Icons.chevron_right, color: Theme.of(context).textTheme.bodySmall?.color),
          ],
        ),
      ),
    );
  }

  static final _config = {
    BankrollStatus.healthy: _StatusConfig(
      label: 'Saudável',
      description: 'Você está dentro da faixa segura.',
      icon: Icons.verified_outlined,
      color: AppColors.profit,
      bgColor: AppColors.profitLight,
    ),
    BankrollStatus.warning: _StatusConfig(
      label: 'Atenção',
      description: 'Considere jogar stakes menores.',
      icon: Icons.warning_amber_outlined,
      color: AppColors.warning,
      bgColor: AppColors.warningLight,
    ),
    BankrollStatus.risk: _StatusConfig(
      label: 'Em Risco',
      description: 'Reduza os stakes imediatamente.',
      icon: Icons.dangerous_outlined,
      color: AppColors.loss,
      bgColor: AppColors.lossLight,
    ),
  };
}

class _StatusConfig {
  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final Color bgColor;
  const _StatusConfig({
    required this.label, required this.description,
    required this.icon, required this.color, required this.bgColor,
  });
}
