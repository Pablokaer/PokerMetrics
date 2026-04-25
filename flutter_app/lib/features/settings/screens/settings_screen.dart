import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/settings_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(darkModeProvider);
    final user   = ref.watch(authProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile card
          if (user != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  CircleAvatar(
                    backgroundColor: AppColors.brightBlue,
                    radius: 26,
                    child: Text(
                      (user.name.isEmpty ? user.email : user.name)[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(user.name.isEmpty ? 'Jogador' : user.name,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(user.email, style: Theme.of(context).textTheme.bodySmall),
                  ])),
                ]),
              ),
            ),
          const SizedBox(height: 20),
          _SectionHeader('Aparência'),
          _SettingsTile(
            icon: Icons.dark_mode_outlined,
            label: 'Modo escuro',
            trailing: Switch(
              value: isDark,
              onChanged: (_) => ref.read(darkModeProvider.notifier).toggle(),
              activeColor: AppColors.brightBlue,
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeader('Bankroll'),
          _SettingsTile(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Bankroll inicial',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showEditDialog(context, 'Bankroll inicial', ''),
          ),
          _SettingsTile(
            icon: Icons.flag_outlined,
            label: 'Meta mensal',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showEditDialog(context, 'Meta mensal', ''),
          ),
          _SettingsTile(
            icon: Icons.shield_outlined,
            label: 'Tolerância ao risco',
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          const SizedBox(height: 16),
          _SectionHeader('Geral'),
          _SettingsTile(
            icon: Icons.attach_money,
            label: 'Moeda',
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('EUR', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right),
            ]),
            onTap: () {},
          ),
          const SizedBox(height: 16),
          _SectionHeader('Conta'),
          _SettingsTile(
            icon: Icons.logout,
            label: 'Sair',
            iconColor: AppColors.loss,
            labelColor: AppColors.loss,
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Sair'),
                  content: const Text('Deseja realmente sair?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Sair', style: TextStyle(color: AppColors.loss)),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                await ref.read(authProvider.notifier).logout();
                context.go('/login');
              }
            },
          ),
          const SizedBox(height: 32),
          Center(
            child: Text('PokerMetrics v1.0.0',
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, String title, String initial) {
    final ctrl = TextEditingController(text: initial);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number,
            decoration: InputDecoration(hintText: 'Valor em €')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Salvar')),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(title,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600, color: AppColors.textSecondary,
          letterSpacing: 0.5,
        )),
  );
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? labelColor;

  const _SettingsTile({
    required this.icon, required this.label,
    this.trailing = const SizedBox.shrink(),
    this.onTap, this.iconColor, this.labelColor,
  });

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.brightBlue, size: 22),
      title: Text(label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: labelColor)),
      trailing: trailing,
      onTap: onTap,
    ),
  );
}
