import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/widgets/settings_sheets.dart';
import '../../../ds/components.dart';
import '../../../ds/logo.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../home/presentation/app_shell.dart' show shellTabProvider;
import '../../auth/data/auth_controller.dart';
import '../../location/data/location_controller.dart';

const _c = QColors.light;

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(authControllerProvider).user;
    if (user == null) return const _GuestProfile();
    final isProviderMode = user.activeRole == 'provider';

    Future<void> switchRole() async {
      try {
        await ref.read(authControllerProvider.notifier).switchRole(isProviderMode ? 'customer' : 'provider');
        // The tab sets differ between modes, so start on the first tab.
        ref.read(shellTabProvider.notifier).state = 0;
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
          );
        }
      }
    }

    Future<void> logout() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.logoutConfirm),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _c.danger),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.logout),
            ),
          ],
        ),
      );
      if (ok == true) await ref.read(authControllerProvider.notifier).logout();
    }

    return Scaffold(
      backgroundColor: _c.surface50,
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(QSpace.page, 4, QSpace.page, 32 + MediaQuery.paddingOf(context).bottom),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: _c.forest, borderRadius: BorderRadius.circular(QRadius.lg)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    QAvatar(name: user.displayName, size: 60),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.displayName, style: QType.titleL.copyWith(color: Colors.white)),
                          const SizedBox(height: 2),
                          Text(user.email, maxLines: 1, overflow: TextOverflow.ellipsis, style: QType.body.copyWith(color: const Color(0xFFB9D9C7))),
                          if (user.phone.isNotEmpty)
                            Text(user.phone, style: QType.body.copyWith(color: const Color(0xFFB9D9C7))),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    QBadge(
                      label: isProviderMode ? l10n.roleProvider : l10n.roleCustomer,
                      kind: QBadgeKind.neutral,
                      icon: isProviderMode ? LucideIcons.wrench : LucideIcons.userRound,
                      onDark: true,
                    ),
                    const SizedBox(width: 8),
                    // Takes the rest of the row, right-aligned, so a long label
                    // ("Перейти в режим клиента") shrinks instead of overflowing.
                    Expanded(
                      child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                      onPressed: switchRole,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: const Color(0x1FFFFFFF),
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      icon: const Icon(LucideIcons.repeat, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(isProviderMode ? l10n.profileSwitchToCustomer : l10n.profileBecomeProvider, maxLines: 1),
                      ),
                    ),
                    ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _Group(
            title: l10n.account,
            children: [
              _Row(icon: LucideIcons.userRound, title: l10n.profilePersonalData, onTap: () => context.push('/edit-profile')),
              if (isProviderMode || user.isProvider)
                _Row(icon: LucideIcons.idCard, title: l10n.profileProviderProfile, onTap: () => context.push('/edit-provider-profile')),
              _Row(icon: LucideIcons.bell, title: l10n.notifications, onTap: () => context.push('/notifications')),
            ],
          ),
          _Group(
            title: l10n.tools,
            children: [
              _Row(icon: LucideIcons.house, title: l10n.profileMyHome, onTap: () => context.push('/my-home')),
              _Row(icon: LucideIcons.calculator, title: l10n.priceEstimate, onTap: () => context.push('/price-estimate')),
              _Row(icon: LucideIcons.creditCard, title: l10n.myCards, onTap: () => context.push('/cards')),
            ],
          ),
          const _PreferencesGroup(),
          const SizedBox(height: 16),
          QCard(
            padding: EdgeInsets.zero,
            child: _Row(icon: LucideIcons.logOut, title: l10n.logout, danger: true, onTap: logout),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: _c.danger),
              icon: const Icon(LucideIcons.trash2, size: 18),
              label: Text(l10n.deleteAccount),
              onPressed: () async {
                final deleted = await showDialog<bool>(
                  context: context,
                  builder: (_) => _DeleteAccountDialog(hasPassword: user.hasPassword, isProvider: user.isProvider),
                );
                if (deleted == true && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.deleteAccountDone)));
                  ref.read(shellTabProvider.notifier).state = 0;
                  context.go('/home');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Language, city and "about" rows, shared by guests and signed-in users.
class _PreferencesGroup extends ConsumerWidget {
  const _PreferencesGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeControllerProvider);
    final city = ref.watch(locationControllerProvider).city;
    return _Group(
      title: l10n.preferences,
      children: [
        _Row(icon: LucideIcons.languages, title: l10n.settingsLanguage, value: languageNativeName(locale), onTap: () => showLanguageSheet(context, ref)),
        _Row(icon: LucideIcons.mapPin, title: l10n.settingsCity, value: city.localizedName(l10n), onTap: () => showCitySheet(context, ref)),
        _Row(
          icon: LucideIcons.info,
          title: l10n.aboutApp,
          onTap: () => showAboutDialog(
            context: context,
            applicationName: 'Qolqanat',
            applicationVersion: '1.0.0',
            applicationIcon: const QLogoMark(size: 48),
            applicationLegalese: l10n.aboutLegalese,
          ),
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
      backgroundColor: _c.surface50,
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(QSpace.page, 4, QSpace.page, 32 + MediaQuery.paddingOf(context).bottom),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: _c.forest, borderRadius: BorderRadius.circular(QRadius.lg)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const QLogoMark(size: 48),
                const SizedBox(height: 16),
                Text(l10n.guestProfileTitle, style: QType.titleL.copyWith(color: Colors.white)),
                const SizedBox(height: 6),
                Text(l10n.guestProfileMessage, style: QType.body.copyWith(color: const Color(0xFFB9D9C7))),
                const SizedBox(height: 18),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: _c.forest),
                      onPressed: () => context.push('/login'),
                      child: Text(l10n.signIn),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.transparent,
                          side: const BorderSide(color: Color(0x66FFFFFF)),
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
          const SizedBox(height: 16),
          QCard(
            padding: EdgeInsets.zero,
            child: _Row(
              icon: LucideIcons.wrench,
              title: l10n.guestBecomeProvider,
              onTap: () => context.push(Uri(path: '/register', queryParameters: {'role': 'provider'}).toString()),
            ),
          ),
          const _PreferencesGroup(),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title.toUpperCase(), style: QType.overline.copyWith(color: _c.inkMuted)),
        ),
        QCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 56, color: _c.line),
                children[i],
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, required this.onTap, this.value, this.danger = false});
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;
  final bool danger;
  @override
  Widget build(BuildContext context) {
    final fg = danger ? _c.danger : _c.ink;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(QRadius.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: danger ? _c.dangerTint : _c.brandTint,
                  borderRadius: BorderRadius.circular(QRadius.sm),
                ),
                child: Icon(icon, size: 18, color: danger ? _c.danger : _c.brand),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: QType.bodyL.copyWith(color: fg, fontWeight: FontWeight.w500, fontSize: 15))),
              if (value != null) ...[
                Text(value!, style: QType.body.copyWith(color: _c.inkMuted)),
                const SizedBox(width: 4),
              ],
              if (!danger) Icon(LucideIcons.chevronRight, color: _c.inkSubtle),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks for the password (or an explicit tick for Google-only accounts)
/// and deletes the account. Pops true once the server has deleted it.
class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog({required this.hasPassword, required this.isProvider});
  final bool hasPassword;
  final bool isProvider;

  @override
  ConsumerState<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _confirmed = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  bool get _canDelete =>
      !_busy && (widget.hasPassword ? _password.text.isNotEmpty : _confirmed);

  Future<void> _delete() async {
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .deleteAccount(password: widget.hasPassword ? _password.text : null);
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.response?.statusCode == 400 ? l10n.deleteAccountWrongPassword : l10n.errorGeneric;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.errorGeneric;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.deleteAccountTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.isProvider ? l10n.deleteAccountBody : l10n.deleteAccountBodyCustomer),
            const SizedBox(height: 16),
            if (widget.hasPassword)
              TextField(
                controller: _password,
                obscureText: true,
                autofocus: true,
                enabled: !_busy,
                onChanged: (_) => setState(() => _error = null),
                decoration: InputDecoration(labelText: l10n.deleteAccountPassword, errorText: _error),
              )
            else ...[
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _confirmed,
                onChanged: _busy ? null : (v) => setState(() => _confirmed = v ?? false),
                title: Text(l10n.deleteAccountConfirm),
              ),
              if (_error != null) Text(_error!, style: TextStyle(color: _c.danger)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: Text(l10n.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: _c.danger),
          onPressed: _canDelete ? _delete : null,
          child: _busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l10n.deleteAccount),
        ),
      ],
    );
  }
}
