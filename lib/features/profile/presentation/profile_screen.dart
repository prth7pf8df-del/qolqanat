import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/data/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) return const SizedBox.shrink();
    final isProviderMode = user.activeRole == 'provider';

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            CircleAvatar(radius: 34, backgroundColor: AppColors.primary.withValues(alpha: 0.12), child: Text(user.displayName.isNotEmpty ? user.displayName[0].toUpperCase() : 'U', style: const TextStyle(fontSize: 26, color: AppColors.primary, fontWeight: FontWeight.w700))),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user.displayName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(user.email, style: const TextStyle(color: AppColors.muted)),
              if (user.phone.isNotEmpty) Text(user.phone, style: const TextStyle(color: AppColors.muted)),
            ])),
          ]),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Режим приложения', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(isProviderMode ? 'Вы работаете как специалист.' : 'Вы используете приложение как клиент.', style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: isProviderMode
                    ? OutlinedButton.icon(onPressed: () async { await ref.read(authControllerProvider.notifier).switchRole('customer'); }, icon: const Icon(Icons.search), label: const Text('В режим клиента'))
                    : OutlinedButton.icon(onPressed: () async { await ref.read(authControllerProvider.notifier).switchRole('provider'); }, icon: const Icon(Icons.handyman_outlined), label: const Text('В режим специалиста'))),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          _Tile(icon: Icons.person_outline, title: 'Редактировать профиль', onTap: () => context.push('/edit-profile')),
          if (user.activeRole == 'provider' || user.isProvider)
            _Tile(icon: Icons.badge_outlined, title: 'Профиль специалиста', onTap: () => context.push('/edit-provider-profile')),
          _Tile(icon: Icons.notifications_outlined, title: 'Уведомления', onTap: () => context.push('/notifications')),
          _Tile(icon: Icons.info_outline, title: 'О приложении', onTap: () {
            showAboutDialog(context: context, applicationName: 'Qolqanat', applicationVersion: '1.0.0', applicationLegalese: 'Сервис поиска бытовых специалистов. MVP-версия.');
          }),
          const SizedBox(height: 8),
          _Tile(icon: Icons.logout, title: 'Выйти', color: AppColors.danger, onTap: () async {
            final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
              title: const Text('Выйти из аккаунта?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
                ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Выйти')),
              ],
            ));
            if (ok == true) await ref.read(authControllerProvider.notifier).logout();
          }),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon; final String title; final VoidCallback onTap; final Color? color;
  const _Tile({required this.icon, required this.title, required this.onTap, this.color});
  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.text;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: c),
        title: Text(title, style: TextStyle(color: c, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
