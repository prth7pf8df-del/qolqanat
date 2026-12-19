import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/widgets/settings_sheets.dart';
import '../../../l10n/l10n.dart';
import '../../auth/data/auth_controller.dart';
import '../../location/data/location_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).user;
    if (user == null) return const _GuestProfile();
    final isProviderMode = user.activeRole == 'provider';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.softGreen,
                child: Text(
                  user.displayName.isNotEmpty
                      ? user.displayName[0].toUpperCase()
                      : 'Q',
                  style: const TextStyle(
                    fontSize: 23,
                    color: AppColors.primary,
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
                    Expanded(
                      child: Text(
                        l10n.profileAppMode,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      isProviderMode ? l10n.roleProvider : l10n.roleCustomer,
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
                          ? l10n.profileSwitchToCustomer
                          : l10n.profileBecomeProvider,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Tile(
            icon: Icons.person_outline,
            title: l10n.profilePersonalData,
            onTap: () => context.push('/edit-profile'),
          ),
          if (user.activeRole == 'provider' || user.isProvider)
            _Tile(
              icon: Icons.badge_outlined,
              title: l10n.profileProviderProfile,
              onTap: () => context.push('/edit-provider-profile'),
            ),
          _Tile(
            icon: Icons.home_work_outlined,
            title: l10n.profileMyHome,
            onTap: () => context.push('/my-home'),
          ),
          _Tile(
            icon: Icons.smart_toy_outlined,
            title: l10n.aiAssistant,
            onTap: () => context.push('/assistant'),
          ),
          _Tile(
            icon: Icons.notifications_outlined,
            title: l10n.notifications,
            onTap: () => context.push('/notifications'),
          ),
          const _SettingsTiles(),
          const SizedBox(height: 8),
          _Tile(
            icon: Icons.logout,
            title: l10n.logout,
            color: AppColors.danger,
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.logoutConfirm),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l10n.cancel),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(l10n.logout),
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

/// Language, city and "about" rows, shared by guests and signed-in users.
class _SettingsTiles extends ConsumerWidget {
  const _SettingsTiles();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeControllerProvider);
    final city = ref.watch(locationControllerProvider).city;
    return Column(
      children: [
        _Tile(
          icon: Icons.translate_rounded,
          title: l10n.settingsLanguage,
          value: languageNativeName(locale),
          onTap: () => showLanguageSheet(context, ref),
        ),
        _Tile(
          icon: Icons.location_city_rounded,
          title: l10n.settingsCity,
          value: city.localizedName(l10n),
          onTap: () => showCitySheet(context, ref),
        ),
        _Tile(
          icon: Icons.info_outline,
          title: l10n.aboutApp,
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'Qolqanat',
              applicationVersion: '1.0.0',
              applicationLegalese: l10n.aboutLegalese,
            );
          },
        ),
      ],
    );
  }
}

class _GuestProfile extends StatelessWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.softGreen,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.guestProfileTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.guestProfileMessage,
                  style: const TextStyle(color: AppColors.muted, height: 1.4),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => context.push('/login'),
                        child: Text(l10n.signIn),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                        ),
                        onPressed: () => context.push('/register'),
                        child: Text(l10n.createAccount),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Tile(
            icon: Icons.handyman_outlined,
            title: l10n.guestBecomeProvider,
            onTap: () => context.push(
              Uri(path: '/register', queryParameters: {'role': 'provider'})
                  .toString(),
            ),
          ),
          const _SettingsTiles(),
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
  final String? value;
  const _Tile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.color,
    this.value,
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
        trailing: value == null
            ? const Icon(Icons.chevron_right)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(value!, style: const TextStyle(color: AppColors.muted)),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right),
                ],
              ),
        onTap: onTap,
      ),
    );
  }
}
