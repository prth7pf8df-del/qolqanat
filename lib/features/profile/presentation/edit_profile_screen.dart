import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';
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
      text: u?.customerProfile?.city ?? ref.read(locationControllerProvider).city.apiName,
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
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.editProfile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _first,
            decoration: InputDecoration(labelText: context.l10n.firstName),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _last,
            decoration: InputDecoration(labelText: context.l10n.lastName),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _phone,
            decoration: InputDecoration(labelText: context.l10n.phone),
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _city,
            decoration: InputDecoration(labelText: context.l10n.settingsCity),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _address,
            decoration: InputDecoration(labelText: context.l10n.defaultAddress),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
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
                : Text(context.l10n.save),
          ),
        ],
      ),
    );
  }
}
