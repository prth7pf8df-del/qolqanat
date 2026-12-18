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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary,
                child: Text(
                  user.displayName.isNotEmpty
                      ? user.displayName[0].toUpperCase()
                      : 'Q',
                  style: const TextStyle(
                    fontSize: 23,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.displayName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    if (user.phone.isNotEmpty)
                      Text(
                        user.phone,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.swap_horiz_rounded,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Режим приложения',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      isProviderMode ? 'Специалист' : 'Клиент',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        await ref
                            .read(authControllerProvider.notifier)
                            .switchRole(
                              isProviderMode ? 'customer' : 'provider',
                            );
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                e.toString().replaceFirst('Exception: ', ''),
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: Icon(
                      isProviderMode
                          ? Icons.person_search_outlined
                          : Icons.handyman_outlined,
                    ),
                    label: Text(
                      isProviderMode
                          ? 'Перейти в режим клиента'
                          : 'Стать специалистом',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Tile(
            icon: Icons.person_outline,
            title: 'Личные данные',
            onTap: () => context.push('/edit-profile'),
          ),
          if (user.activeRole == 'provider' || user.isProvider)
            _Tile(
              icon: Icons.badge_outlined,
              title: 'Профиль специалиста',
              onTap: () => context.push('/edit-provider-profile'),
            ),
          _Tile(
            icon: Icons.home_work_outlined,
            title: 'Мой дом',
            onTap: () => context.push('/my-home'),
          ),
          _Tile(
            icon: Icons.smart_toy_outlined,
            title: 'AI-помощник',
            onTap: () => context.push('/assistant'),
          ),
          _Tile(
            icon: Icons.notifications_outlined,
            title: 'Уведомления',
            onTap: () => context.push('/notifications'),
          ),
          _Tile(
            icon: Icons.info_outline,
            title: 'О приложении',
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Qolqanat',
                applicationVersion: '1.0.0',
                applicationLegalese:
                    'Сервис поиска бытовых специалистов. MVP-версия.',
              );
            },
          ),
          const SizedBox(height: 8),
          _Tile(
            icon: Icons.logout,
            title: 'Выйти',
            color: AppColors.danger,
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Выйти из аккаунта?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Отмена'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Выйти'),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                await ref.read(authControllerProvider.notifier).logout();
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? color;
  const _Tile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
  });
  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.text;
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        minLeadingWidth: 38,
        leading: Icon(icon, color: c),
        title: Text(
          title,
          style: TextStyle(color: c, fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
