import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';

class MetricsRow extends StatelessWidget {
  final double roi;
  final double netProfit;
  final double abi;

  const MetricsRow({
    super.key,
    required this.roi,
    required this.netProfit,
    required this.abi,
  });

  @override
  Widget build(BuildContext context) {
    final currFmt = NumberFormat.currency(locale: 'pt_BR', symbol: '€', decimalDigits: 2);
    return Row(children: [
      Expanded(child: _MetricCard(
        label: 'ROI',
        value: '${roi >= 0 ? '+' : ''}${roi.toStringAsFixed(1)}%',
        icon: Icons.trending_up,
        color: roi >= 0 ? AppColors.profit : AppColors.loss,
      )),
      const SizedBox(width: 10),
      Expanded(child: _MetricCard(
        label: 'Lucro líquido',
        value: '${netProfit >= 0 ? '+' : ''}${currFmt.format(netProfit)}',
        icon: Icons.account_balance_outlined,
        color: netProfit >= 0 ? AppColors.profit : AppColors.loss,
      )),
      const SizedBox(width: 10),
      Expanded(child: _MetricCard(
        label: 'ABI',
        value: currFmt.format(abi),
        icon: Icons.casino_outlined,
        color: AppColors.brightBlue,
      )),
    ]);
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.label, required this.value,
    required this.icon, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
