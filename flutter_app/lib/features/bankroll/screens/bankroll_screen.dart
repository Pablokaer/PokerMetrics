import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/dashboard_provider.dart';
import '../models/dashboard_model.dart';
import '../widgets/bankroll_hero_card.dart';
import '../widgets/bankroll_status_card.dart';
import '../widgets/bankroll_chart.dart';
import '../widgets/metrics_row.dart';
import '../../../shared/widgets/period_selector.dart';
import '../../../shared/widgets/loading_skeleton.dart';
import '../../../core/theme/app_colors.dart';

class BankrollScreen extends ConsumerWidget {
  const BankrollScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardProvider);
    final period    = ref.watch(selectedPeriodProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bankroll'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: dashAsync.when(
        loading: () => const BankrollSkeleton(),
        error: (e, _) => _ErrorView(message: e.toString(), onRetry: () => ref.invalidate(dashboardProvider)),
        data: (dash) => RefreshIndicator(
          onRefresh: () => ref.refresh(dashboardProvider.future),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BankrollHeroCard(
                  currentBankroll: dash.currentBankroll,
                  changeToday: dash.changeToday,
                  change7d: dash.change7d,
                ),
                const SizedBox(height: 12),
                BankrollStatusCard(status: dash.bankrollStatus),
                const SizedBox(height: 12),
                MetricsRow(
                  roi: dash.roi,
                  netProfit: dash.netProfit,
                  abi: dash.abi,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Evolução da Bankroll',
                        style: Theme.of(context).textTheme.titleMedium),
                    PeriodSelector(
                      selected: period,
                      onChanged: (p) =>
                          ref.read(selectedPeriodProvider.notifier).state = p,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                BankrollChart(points: dash.chartPoints),
                const SizedBox(height: 8),
                Text(
                  'Última atualização: ${DateFormat('HH:mm').format(DateTime.now())}',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, color: AppColors.loss, size: 48),
          const SizedBox(height: 16),
          Text('Erro ao carregar dados', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(message, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Tentar novamente'),
          ),
        ]),
      ),
    );
  }
}
