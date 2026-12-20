import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../ds/logo.dart';
import '../../../ds/tokens.dart';
import '../../../core/network/api_client.dart';
import '../data/auth_controller.dart';
import 'after_auth.dart';
import '../../../l10n/l10n.dart';

const _c = QColors.light;

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.from});

  /// Where to return after signing in (a protected screen the guest tried
  /// to open). Handled by the router redirect.
  final String? from;
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _error = null);
    final leave = authExit(context, ref, widget.from);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .login(email: _email.text.trim(), password: _password.text);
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
      // A guest can always leave without signing in.
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/home'),
            child: Text(context.l10n.continueAsGuest),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(alignment: Alignment.centerLeft, child: QLogo(size: 40)),
                    const SizedBox(height: 36),
                    Text(
                      context.l10n.loginTitle,
                      style: QType.display.copyWith(color: _c.ink),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.from != null
                          ? context.l10n.loginSubtitleForAction
                          : context.l10n.loginSubtitle,
                      style: QType.bodyL.copyWith(color: _c.inkMuted),
                    ),
                    const SizedBox(height: 28),
                    if (_error != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: _c.dangerTint,
                          borderRadius: BorderRadius.circular(QRadius.sm),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(LucideIcons.circleAlert, size: 20, color: _c.danger),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _error!,
                                style: QType.body.copyWith(color: _c.danger),
                              ),
                            ),
                          ],
                        ),
                      ),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: context.l10n.emailLabel,
                        hintText: 'name@example.com',
                        prefixIcon: const Icon(LucideIcons.mail),
                      ),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? context.l10n.validationEmail
                          : null,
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
                      validator: (v) => (v == null || v.length < 6)
                          ? context.l10n.validationPasswordMin6
                          : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: loading ? null : _submit,
                      child: loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(context.l10n.signIn),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(child: Divider(color: _c.line)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(context.l10n.orContinue, style: QType.caption.copyWith(color: _c.inkSubtle)),
                        ),
                        Expanded(child: Divider(color: _c.line)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton.icon(
                      onPressed: loading ? null : _googleSignIn,
                      icon: const Icon(Icons.g_mobiledata_rounded, size: 24),
                      label: Text(context.l10n.continueWithGoogle),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      // Wrap: on narrow phones with large text the link moves to the next line.
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          context.l10n.noAccount,
                          style: QType.body.copyWith(color: _c.inkMuted),
                        ),
                        GestureDetector(
                          onTap: () => context.pushReplacement(
                            Uri(
                              path: '/register',
                              queryParameters: {'from': ?widget.from},
                            ).toString(),
                          ),
                          child: Text(
                            context.l10n.register,
                            style: QType.label.copyWith(color: _c.brand, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
