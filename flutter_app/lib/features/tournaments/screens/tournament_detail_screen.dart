import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../providers/tournament_provider.dart';
import '../models/tournament_model.dart';
import '../../../core/theme/app_colors.dart';

class TournamentDetailScreen extends ConsumerWidget {
  final String id;
  const TournamentDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tournamentDetailProvider(id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhe'),
        actions: [
          async.whenData((t) => PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'delete') {
                final ok = await _confirmDelete(context);
                if (ok && context.mounted) {
                  await ref.read(tournamentActionsProvider.notifier).delete(id);
                  context.go('/tournaments');
                }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'delete', child: Row(children: [
                Icon(Icons.delete_outline, color: AppColors.loss, size: 18),
                SizedBox(width: 8),
                Text('Excluir', style: TextStyle(color: AppColors.loss)),
              ])),
            ],
          )).valueOrNull ?? const SizedBox.shrink(),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (t) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            _HeroResult(tournament: t),
            const SizedBox(height: 16),
            _InfoCard(tournament: t),
          ]),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir torneio'),
        content: const Text('Esta ação não pode ser desfeita.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir', style: TextStyle(color: AppColors.loss)),
          ),
        ],
      ),
    ) ?? false;
  }
}

class _HeroResult extends StatelessWidget {
  final TournamentModel tournament;
  const _HeroResult({required this.tournament});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'pt_BR', symbol: '€', decimalDigits: 2);
    final isProfit = tournament.netResult > 0;
    final color    = tournament.netResult == 0 ? AppColors.neutral
        : isProfit ? AppColors.profit : AppColors.loss;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Text(tournament.displayName,
              style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            tournament.platform ?? '',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          Text(
            '${isProfit ? '+' : ''}${fmt.format(tournament.netResult)}',
            style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 4),
          Text('Resultado líquido', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _ResultStat('Buy-in', fmt.format(tournament.buyIn)),
            _ResultStat('Prêmio', fmt.format(tournament.prizeWon)),
            if (tournament.resultPosition != null)
              _ResultStat('Posição', '#${tournament.resultPosition}'),
          ]),
        ]),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final String value;
  const _ResultStat(this.label, this.value);

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(label, style: Theme.of(context).textTheme.bodySmall),
    const SizedBox(height: 4),
    Text(value, style: Theme.of(context).textTheme.titleSmall),
  ]);
}

class _InfoCard extends StatelessWidget {
  final TournamentModel tournament;
  const _InfoCard({required this.tournament});

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd/MM/yyyy');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          _Row('Data',    dateFmt.format(tournament.playedAt)),
          _Row('Tipo',    tournament.tournamentType),
          _Row('Entries', tournament.entries.toString()),
          _Row('ITM',     tournament.itm ? 'Sim' : 'Não'),
          if (tournament.notes != null && tournament.notes!.isNotEmpty)
            _Row('Notas', tournament.notes!),
        ]),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Text(label, style: Theme.of(context).textTheme.bodyMedium),
      const Spacer(),
      Text(value, style: Theme.of(context).textTheme.titleSmall),
    ]),
  );
}
