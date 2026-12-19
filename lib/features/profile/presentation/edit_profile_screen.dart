import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/network/api_client.dart';
import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../auth/data/auth_controller.dart';
import '../../location/data/location_controller.dart';
import '../../../l10n/l10n.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _phone;
  late final TextEditingController _city;
  late final TextEditingController _address;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = ref.read(authControllerProvider).user;
    _first = TextEditingController(text: u?.firstName ?? '');
    _last = TextEditingController(text: u?.lastName ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
    _city = TextEditingController(
      text:
          u?.customerProfile?.city ??
          ref.read(locationControllerProvider).city.apiName,
    );
    _address = TextEditingController(
      text: u?.customerProfile?.defaultAddress ?? '',
    );
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _phone.dispose();
    _city.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(
            firstName: _first.text.trim(),
            lastName: _last.text.trim(),
            phone: _phone.text.trim(),
            city: _city.text.trim(),
            defaultAddress: _address.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.profileSaved)));
        context.pop();
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(friendlyApiError(e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = QColors.light;
    final u = ref.watch(authControllerProvider).user;
    final name = [
      u?.firstName ?? '',
      u?.lastName ?? '',
    ].where((e) => e.trim().isNotEmpty).join(' ');
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfile)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(QSpace.page, 8, QSpace.page, 24),
        children: [
          Center(
            child: QAvatar(
              name: name.isEmpty ? (u?.email ?? '?') : name,
              url: u?.avatar,
              size: 84,
            ),
          ),
          if ((u?.email ?? '').isNotEmpty) ...[
            const SizedBox(height: 10),
            Center(
              child: Text(
                u!.email,
                style: QType.body.copyWith(color: c.inkMuted),
              ),
            ),
          ],
          const SizedBox(height: 24),
          TextField(
            controller: _first,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.firstName,
              prefixIcon: const Icon(LucideIcons.user),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _last,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.lastName,
              prefixIcon: const Icon(LucideIcons.user),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _phone,
            decoration: InputDecoration(
              labelText: l10n.phone,
              prefixIcon: const Icon(LucideIcons.phone),
            ),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _city,
            decoration: InputDecoration(
              labelText: l10n.settingsCity,
              prefixIcon: const Icon(LucideIcons.building2),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _address,
            decoration: InputDecoration(
              labelText: l10n.defaultAddress,
              prefixIcon: const Icon(LucideIcons.mapPin),
            ),
          ),
        ],
      ),
      bottomNavigationBar: QActionBar(
        child: FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(l10n.save),
        ),
      ),
    );
  }
}
