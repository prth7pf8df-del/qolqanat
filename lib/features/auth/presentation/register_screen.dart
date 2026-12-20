import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../ds/tokens.dart';
import '../../../core/network/api_client.dart';
import '../data/auth_controller.dart';
import 'after_auth.dart';
import '../../location/data/location_controller.dart';
import '../../../l10n/l10n.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.from, this.initialRole});

  final String? from;

  /// `provider` when opened from "I'm a pro".
  final String? initialRole;
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late String _role =
      widget.initialRole == 'provider' ? 'provider' : 'customer';
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);
    final leave = authExit(context, ref, widget.from);
    try {
      final email = _email.text.trim();
      final username = email.contains('@') ? email.split('@').first : email;
      await ref
          .read(authControllerProvider.notifier)
          .register(
            email: email,
            username: username,
            firstName: _firstName.text.trim(),
            lastName: _lastName.text.trim(),
            phone: _phone.text.trim(),
            password: _password.text,
            passwordConfirm: _confirm.text,
            role: _role,
          );
      // The city chosen while browsing becomes the profile city.
      final city = ref.read(locationControllerProvider).city;
      try {
        await ref
            .read(authControllerProvider.notifier)
            .updateProfile(city: city.apiName);
      } catch (_) {}
      leave();
    } catch (e) {
      if (mounted) setState(() => _error = friendlyApiError(e));
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _error = null);
    final leave = authExit(context, ref, widget.from);
    try {
      await ref.read(authControllerProvider.notifier).loginWithGoogle();
      leave();
    } catch (error) {
      if (mounted) setState(() => _error = friendlyApiError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.registration)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.l10n.registerTitle,
                  style: QType.display.copyWith(color: AppColors.text),
                ),
                const SizedBox(height: 8),
                Text(
                  context.l10n.registerSubtitle,
                  style: QType.bodyL.copyWith(color: AppColors.muted),
                ),
                const SizedBox(height: 20),
                if (_error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ),
                Text(
                  context.l10n.registerIWant,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _RoleCard(
                        title: context.l10n.registerRoleCustomer,
                        icon: LucideIcons.search,
                        selected: _role == 'customer',
                        onTap: () => setState(() => _role = 'customer'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _RoleCard(
                        title: context.l10n.registerRoleProvider,
                        icon: LucideIcons.wrench,
                        selected: _role == 'provider',
                        onTap: () => setState(() => _role = 'provider'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _firstName,
                        decoration: InputDecoration(labelText: context.l10n.firstName),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? context.l10n.validationFirstName
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _lastName,
                        decoration: InputDecoration(labelText: context.l10n.lastName),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? context.l10n.validationLastName
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(LucideIcons.mail),
                  ),
                  validator: (v) =>
                      (v == null ||
                          !RegExp(
                            r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                          ).hasMatch(v.trim()))
                      ? context.l10n.validationEmail
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: context.l10n.phone,
                    hintText: '+7 ...',
                    prefixIcon: const Icon(LucideIcons.phone),
                  ),
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    if (digits.length < 10 || digits.length > 15) {
                      return context.l10n.validationPhone;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: context.l10n.password,
                    prefixIcon: const Icon(LucideIcons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? LucideIcons.eyeOff
                            : LucideIcons.eye,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.length < 8) ? context.l10n.validationPasswordMin8 : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirm,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: context.l10n.passwordRepeat,
                    prefixIcon: const Icon(LucideIcons.lock),
                  ),
                  validator: (v) =>
                      v != _password.text ? context.l10n.validationPasswordsMismatch : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(context.l10n.createAccount),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: loading ? null : _googleSignIn,
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
                  label: Text(context.l10n.continueWithGoogle),
                ),
                const SizedBox(height: 16),
                Wrap(
                  // Wrap: on narrow phones with large text the link moves to the next line.
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      context.l10n.haveAccount,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    GestureDetector(
                      onTap: () => context.pushReplacement(
                        Uri(
                          path: '/login',
                          queryParameters: {'from': ?widget.from},
                        ).toString(),
                      ),
                      child: Text(
                        context.l10n.signIn,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _RoleCard({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.softGreen : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? AppColors.primary : AppColors.muted),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.primary : AppColors.text,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
