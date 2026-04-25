import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../providers/tournament_provider.dart';
import '../models/tournament_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/loading_skeleton.dart';

class TournamentsScreen extends ConsumerWidget {
  const TournamentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tourAsync = ref.watch(tournamentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Torneios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/tournaments/add'),
          ),
        ],
      ),
      body: tourAsync.when(
        loading: () => const TournamentsSkeleton(),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (paged) => paged.content.isEmpty
            ? _EmptyState(onAdd: () => context.go('/tournaments/add'))
            : RefreshIndicator(
                onRefresh: () => ref.refresh(tournamentsProvider.future),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: paged.content.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (ctx, i) => _TournamentTile(
                    tournament: paged.content[i],
                    onTap: () => context.go('/tournaments/${paged.content[i].id}'),
                  ),
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/tournaments/add'),
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
        backgroundColor: AppColors.brightBlue,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _TournamentTile extends StatelessWidget {
  final TournamentModel tournament;
  final VoidCallback onTap;

  const _TournamentTile({required this.tournament, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final currFmt = NumberFormat.currency(locale: 'pt_BR', symbol: '€', decimalDigits: 2);
    final dateFmt = DateFormat('dd/MM/yyyy');
    final isProfit = tournament.netResult > 0;
    final isZero   = tournament.netResult == 0;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Type badge
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _typeColor(tournament.tournamentType).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  tournament.tournamentType.substring(0, 3),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _typeColor(tournament.tournamentType),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    tournament.displayName,
                    style: Theme.of(context).textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${tournament.platform ?? 'Sem plataforma'} · ${dateFmt.format(tournament.playedAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    _Chip(label: 'Buy-in: ${currFmt.format(tournament.buyIn)}'),
                    if (tournament.itm) ...[
                      const SizedBox(width: 6),
                      _Chip(label: 'ITM', color: AppColors.profit),
                    ],
                  ]),
                ]),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(
                  '${isProfit ? '+' : ''}${currFmt.format(tournament.netResult)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: isZero ? AppColors.neutral
                        : isProfit ? AppColors.profit : AppColors.loss,
                  ),
                ),
                const SizedBox(height: 4),
                Icon(Icons.chevron_right, size: 18, color: AppColors.textSecondary),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Color _typeColor(String type) {
    return switch (type) {
      'MTT'  => AppColors.brightBlue,
      'SNG'  => AppColors.warning,
      'CASH' => AppColors.profit,
      _      => AppColors.neutral,
    };
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color? color;
  const _Chip({required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: c)),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.emoji_events_outlined, size: 64, color: AppColors.textHint),
          const SizedBox(height: 16),
          Text('Nenhum torneio registrado', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Adicione seu primeiro torneio para começar a acompanhar seu desempenho.',
              style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Adicionar torneio'),
          ),
        ]),
      ),
    );
  }
}
