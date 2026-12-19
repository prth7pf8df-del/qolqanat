import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';

/// Shown in place of a screen that needs an account (orders, chats) while
/// the person is browsing as a guest. Explains why, and offers sign-in and
/// registration without leaving the tab.
class GuestGate extends StatelessWidget {
  const GuestGate({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.appBarTitle,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? appBarTitle;

  @override
  Widget build(BuildContext context) {
    const c = QColors.light;
    final l10n = context.l10n;
    final body = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: c.brandTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: c.brand),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                textAlign: TextAlign.center,
                style: QType.titleM.copyWith(color: c.ink),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: QType.body.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => context.push('/login'),
                  child: Text(l10n.signIn),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => context.push('/register'),
                  child: Text(l10n.createAccount),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Scaffold(
      appBar: appBarTitle == null ? null : AppBar(title: Text(appBarTitle!)),
      body: body,
    );
  }
}
