import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pokermetrics/features/tournaments/screens/tournaments_screen.dart' show _TournamentTile;

import '../../tournaments/providers/tournament_provider.dart';
import '../../tournaments/screens/tournaments_screen.dart' show _TournamentTile, TournamentsScreen;
import '../../../core/theme/app_colors.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String? _selectedType;
  String? _selectedPlatform;

  @override
  Widget build(BuildContext context) {
    final tourAsync = ref.watch(tournamentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico'),
        actions: [
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: (_selectedType != null || _selectedPlatform != null)
                  ? AppColors.brightBlue
                  : null,
            ),
            onPressed: _showFilters,
          ),
        ],
      ),
      body: tourAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (paged) {
          var items = paged.content;

          // Client-side filter
          if (_selectedType != null) {
            items = items.where((t) => t.tournamentType == _selectedType).toList();
          }
          if (_selectedPlatform != null) {
            items = items.where((t) =>
                (t.platform ?? '').toLowerCase().contains(_selectedPlatform!.toLowerCase())
            ).toList();
          }

          if (items.isEmpty) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.search_off, size: 48, color: AppColors.textHint),
                const SizedBox(height: 12),
                Text('Nenhum resultado encontrado',
                    style: Theme.of(context).textTheme.titleMedium),
                if (_selectedType != null || _selectedPlatform != null)
                  TextButton(
                    onPressed: () => setState(() {
                      _selectedType     = null;
                      _selectedPlatform = null;
                    }),
                    child: const Text('Limpar filtros'),
                  ),
              ]),
            );
          }

          return RefreshIndicator(
            onRefresh: () => ref.refresh(tournamentsProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) => TournamentsScreen(),
                tournament: items[i],
                onTap: () => context.go('/tournaments/${items[i].id}'),
              ),
            );

        },
      ),
    );
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Filtros', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            Text('Tipo', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: ['MTT', 'SNG', 'CASH'].map((t) =>
              FilterChip(
                label: Text(t),
                selected: _selectedType == t,
                onSelected: (v) {
                  setModalState(() => _selectedType = v ? t : null);
                  setState(() => _selectedType = v ? t : null);
                },
                selectedColor: AppColors.lightBlue,
                checkmarkColor: AppColors.brightBlue,
              ),
            ).toList()),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              TextButton(
                onPressed: () {
                  setState(() { _selectedType = null; _selectedPlatform = null; });
                  Navigator.pop(ctx);
                },
                child: const Text('Limpar tudo'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Aplicar'),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
