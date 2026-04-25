import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';

class BankrollHeroCard extends StatelessWidget {
  final double currentBankroll;
  final double changeToday;
  final double change7d;

  const BankrollHeroCard({
    super.key,
    required this.currentBankroll,
    required this.changeToday,
    required this.change7d,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'pt_BR', symbol: '€', decimalDigits: 2);
    final fmtCompact = NumberFormat.currency(locale: 'pt_BR', symbol: '€', decimalDigits: 0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bankroll atual', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  fmt.format(currentBankroll),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 10),
                _ChangeBadge(value: changeToday / (currentBankroll == 0 ? 1 : currentBankroll) * 100),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _StatPill(
                  label: 'Hoje',
                  value: changeToday,
                  formatter: fmtCompact,
                ),
                const SizedBox(width: 16),
                _StatPill(
                  label: '7 dias',
                  value: change7d,
                  formatter: fmtCompact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangeBadge extends StatelessWidget {
  final double value;
  const _ChangeBadge({required this.value});

  @override
  Widget build(BuildContext context) {
    final isPos = value >= 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPos ? AppColors.profitLight : AppColors.lossLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(
          isPos ? Icons.arrow_upward : Icons.arrow_downward,
          size: 12,
          color: isPos ? AppColors.profit : AppColors.loss,
        ),
        const SizedBox(width: 2),
        Text(
          '${value.abs().toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isPos ? AppColors.profit : AppColors.loss,
          ),
        ),
      ]),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final double value;
  final NumberFormat formatter;
  const _StatPill({required this.label, required this.value, required this.formatter});

  @override
  Widget build(BuildContext context) {
    final isPos = value >= 0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: Theme.of(context).textTheme.bodySmall),
      Text(
        '${isPos ? '+' : ''}${formatter.format(value)}',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isPos ? AppColors.profit : AppColors.loss,
        ),
      ),
    ]);
  }
}
