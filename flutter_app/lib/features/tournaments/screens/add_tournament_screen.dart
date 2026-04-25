import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../providers/tournament_provider.dart';
import '../../../shared/widgets/pm_text_field.dart';
import '../../../shared/widgets/pm_button.dart';
import '../../../core/theme/app_colors.dart';

class AddTournamentScreen extends ConsumerStatefulWidget {
  const AddTournamentScreen({super.key});

  @override
  ConsumerState<AddTournamentScreen> createState() => _AddTournamentScreenState();
}

class _AddTournamentScreenState extends ConsumerState<AddTournamentScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _platformCtrl = TextEditingController();
  final _buyInCtrl   = TextEditingController();
  final _prizeCtrl   = TextEditingController();
  final _entriesCtrl = TextEditingController(text: '1');
  final _posCtrl     = TextEditingController();
  final _notesCtrl   = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String _type = 'MTT';

  @override
  void dispose() {
    _nameCtrl.dispose(); _platformCtrl.dispose(); _buyInCtrl.dispose();
    _prizeCtrl.dispose(); _entriesCtrl.dispose(); _posCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final data = {
      'playedAt':       DateFormat('yyyy-MM-dd').format(_selectedDate),
      'name':           _nameCtrl.text.trim().isEmpty ? null : _nameCtrl.text.trim(),
      'platform':       _platformCtrl.text.trim().isEmpty ? null : _platformCtrl.text.trim(),
      'buyIn':          double.parse(_buyInCtrl.text.replaceAll(',', '.')),
      'prizeWon':       double.tryParse(_prizeCtrl.text.replaceAll(',', '.')) ?? 0.0,
      'entries':        int.tryParse(_entriesCtrl.text) ?? 1,
      'tournamentType': _type,
      'resultPosition': _posCtrl.text.trim().isEmpty ? null : int.tryParse(_posCtrl.text),
      'notes':          _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    };

    await ref.read(tournamentActionsProvider.notifier).add(data);
    final state = ref.read(tournamentActionsProvider);
    if (state.hasValue && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Torneio adicionado!'), backgroundColor: AppColors.profit),
      );
      context.go('/tournaments');
    }
  }

  @override
  Widget build(BuildContext context) {
    final actState = ref.watch(tournamentActionsProvider);
    final isLoading = actState.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar Torneio')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _SectionLabel('Dados gerais'),
            // Date picker
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: Theme.of(context).inputDecorationTheme.fillColor,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 10),
                  Text(
                    DateFormat('dd/MM/yyyy').format(_selectedDate),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ]),
              ),
            ),
            const SizedBox(height: 12),
            PmTextField(controller: _nameCtrl, label: 'Nome do torneio (opcional)',
                prefixIcon: Icons.emoji_events_outlined),
            const SizedBox(height: 12),
            PmTextField(controller: _platformCtrl, label: 'Plataforma (ex: PokerStars)',
                prefixIcon: Icons.computer_outlined),
            const SizedBox(height: 20),
            _SectionLabel('Tipo de torneio'),
            Row(children: ['MTT', 'SNG', 'CASH'].map((t) => Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _TypeChip(
                label: t,
                selected: _type == t,
                onTap: () => setState(() => _type = t),
              ),
            )).toList()),
            const SizedBox(height: 20),
            _SectionLabel('Financeiro'),
            Row(children: [
              Expanded(child: PmTextField(
                controller: _buyInCtrl,
                label: 'Buy-in (€)',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.monetization_on_outlined,
                validator: (v) => (v == null || v.isEmpty) ? 'Obrigatório' : null,
              )),
              const SizedBox(width: 12),
              Expanded(child: PmTextField(
                controller: _entriesCtrl,
                label: 'Entries',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.repeat_outlined,
              )),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: PmTextField(
                controller: _prizeCtrl,
                label: 'Prêmio ganho (€)',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.star_outline,
              )),
              const SizedBox(width: 12),
              Expanded(child: PmTextField(
                controller: _posCtrl,
                label: 'Posição final',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.leaderboard_outlined,
              )),
            ]),
            const SizedBox(height: 20),
            _SectionLabel('Notas'),
            PmTextField(
              controller: _notesCtrl,
              label: 'Observações (opcional)',
              maxLines: 3,
              prefixIcon: Icons.notes_outlined,
            ),
            const SizedBox(height: 28),
            PmButton(label: 'Salvar torneio', isLoading: isLoading, onPressed: _submit),
            if (actState.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  actState.error.toString(),
                  style: const TextStyle(color: AppColors.loss, fontSize: 13),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary)),
  );
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TypeChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.brightBlue : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: selected ? AppColors.brightBlue : AppColors.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.textSecondary,
        ),
      ),
    ),
  );
}
