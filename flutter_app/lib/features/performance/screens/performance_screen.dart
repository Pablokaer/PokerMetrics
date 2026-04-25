import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/period_selector.dart';
import '../../../shared/widgets/loading_skeleton.dart';
import '../../bankroll/widgets/bankroll_chart.dart';
import '../../bankroll/models/dashboard_model.dart';

// ---------- Model ----------
class PerformanceModel {
  final double roi;
  final double itm;
  final double netProfit;
  final int tournamentsPlayed;
  final double abi;
  final String trend;
  final double previousRoi;
  final double previousNetProfit;
  final int previousTournamentsPlayed;
  final String period;
  final List<ChartPoint> chartPoints;

  const PerformanceModel({
    required this.roi, required this.itm, required this.netProfit,
    required this.tournamentsPlayed, required this.abi, required this.trend,
    required this.previousRoi, required this.previousNetProfit,
    required this.previousTournamentsPlayed, required this.period,
    required this.chartPoints,
  });

  factory PerformanceModel.fromJson(Map<String, dynamic> json) => PerformanceModel(
    roi:                      (json['roi']                      as num).toDouble(),
    itm:                      (json['itm']                      as num).toDouble(),
    netProfit:                (json['netProfit']                as num).toDouble(),
    tournamentsPlayed:        (json['tournamentsPlayed']        as num).toInt(),
    abi:                      (json['abi']                      as num).toDouble(),
    trend:                    json['trend']                     as String,
    previousRoi:              (json['previousRoi']              as num).toDouble(),
    previousNetProfit:        (json['previousNetProfit']        as num).toDouble(),
    previousTournamentsPlayed:(json['previousTournamentsPlayed'] as num).toInt(),
    period:                   json['period']                    as String,
    chartPoints: (json['chartPoints'] as List)
        .map((e) => ChartPoint.fromJson(e as Map<String, dynamic>))
        .toList(),
  );

  bool get isPositive => trend == 'POSITIVE';
}

// ---------- Provider ----------
final perfPeriodProvider  = StateProvider<String>((ref) => '30D');

final performanceProvider = FutureProvider.autoDispose<PerformanceModel>((ref) async {
  final dio    = ref.watch(dioProvider);
  final period = ref.watch(perfPeriodProvider);
  final resp   = await dio.get('/performance', queryParameters: {'period': period});
  return PerformanceModel.fromJson(resp.data['data'] as Map<String, dynamic>);
});

// ---------- Screen ----------
class PerformanceScreen extends ConsumerWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfAsync = ref.watch(performanceProvider);
    final period    = ref.watch(perfPeriodProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Desempenho'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
        ],
      ),
      body: perfAsync.when(
        loading: () => const BankrollSkeleton(),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (perf) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Period selector
            PeriodSelector(
              selected: period,
              onChanged: (p) => ref.read(perfPeriodProvider.notifier).state = p,
            ),
            const SizedBox(height: 16),
            // Chart header
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Evolução da Bankroll', style: Theme.of(context).textTheme.titleMedium),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(
                  '${perf.netProfit >= 0 ? '+' : ''}€${perf.netProfit.toStringAsFixed(0)}',
                  style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700,
                    color: perf.netProfit >= 0 ? AppColors.profit : AppColors.loss,
                  ),
                ),
                Text(
                  '${perf.roi >= 0 ? '+' : ''}${perf.roi.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: perf.roi >= 0 ? AppColors.profit : AppColors.loss,
                  ),
                ),
              ]),
            ]),
            const SizedBox(height: 12),
            BankrollChart(points: perf.chartPoints),
            const SizedBox(height: 20),
            // Stats grid
            Row(children: [
              Expanded(child: _StatCard(
                label: 'ROI',
                value: '${perf.roi >= 0 ? '+' : ''}${perf.roi.toStringAsFixed(1)}%',
                subLabel: 'vs período anterior',
                subValue: '${(perf.roi - perf.previousRoi) >= 0 ? '+' : ''}${(perf.roi - perf.previousRoi).toStringAsFixed(1)} p.p.',
                icon: Icons.show_chart,
                color: perf.roi >= 0 ? AppColors.profit : AppColors.loss,
              )),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(
                label: 'ITM',
                value: '${perf.itm.toStringAsFixed(1)}%',
                subLabel: 'dos torneios',
                subValue: '${perf.tournamentsPlayed} jogados',
                icon: Icons.emoji_events_outlined,
                color: AppColors.brightBlue,
              )),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _StatCard(
                label: 'Lucro líquido',
                value: '€${perf.netProfit.toStringAsFixed(0)}',
                subLabel: 'vs período anterior',
                subValue: '${(perf.netProfit - perf.previousNetProfit) >= 0 ? '+' : ''}€${(perf.netProfit - perf.previousNetProfit).toStringAsFixed(0)}',
                icon: Icons.account_balance_outlined,
                color: perf.netProfit >= 0 ? AppColors.profit : AppColors.loss,
              )),
              const SizedBox(width: 12),
              Expanded(child: _StatCard(
                label: 'Torneios',
                value: perf.tournamentsPlayed.toString(),
                subLabel: 'vs período anterior',
                subValue: '${perf.tournamentsPlayed - perf.previousTournamentsPlayed >= 0 ? '+' : ''}${perf.tournamentsPlayed - perf.previousTournamentsPlayed}',
                icon: Icons.casino_outlined,
                color: AppColors.brightBlue,
              )),
            ]),
            const SizedBox(height: 16),
            // Trend card
            Card(
              color: perf.isPositive ? AppColors.profitLight : AppColors.lossLight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Icon(
                    perf.isPositive ? Icons.trending_up : Icons.trending_down,
                    color: perf.isPositive ? AppColors.profit : AppColors.loss,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text('Tendência',
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: perf.isPositive ? AppColors.profit : AppColors.loss,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          perf.isPositive ? 'Positiva' : 'Negativa',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    Text(
                      perf.isPositive
                          ? 'Sua bankroll cresceu no período. Seu ROI está acima da média.'
                          : 'Atenção: desempenho abaixo do esperado. Revise sua estratégia.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ])),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String subLabel;
  final String subValue;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label, required this.value, required this.subLabel,
    required this.subValue, required this.icon, required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Icon(icon, size: 16, color: color),
          ]),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: color)),
          const SizedBox(height: 4),
          Text(subLabel, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11)),
          Text(subValue,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11, fontWeight: FontWeight.w600, color: color,
              )),
        ]),
      ),
    );
  }
}
