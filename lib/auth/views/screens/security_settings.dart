import 'package:bloc_examples/auth/data/app_lock_services.dart';
import 'package:bloc_examples/utils/glass_card.dart';
import 'package:flutter/material.dart';

class SecuritySettings extends StatefulWidget {
  const SecuritySettings({super.key});

  @override
  State<SecuritySettings> createState() => _SecuritySettingsState();
}

class _SecuritySettingsState extends State<SecuritySettings> {
  bool _enabled = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final enabled = await AppLockService.instance.isEnabled();

    if (!mounted) return;

    setState(() {
      _enabled = enabled;
      _loading = false;
    });
  }

  Future<void> _toggle(bool value) async {
    if (value) {
      // Verify the user before enabling app lock.
      final success = await AppLockService.instance.authenticate();

      if (!success || !mounted) return;
    }

    await AppLockService.instance.setEnabled(value);

    if (!mounted) return;

    setState(() => _enabled = value);
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsetsGeometry.fromLTRB(10, 10, 10, 10),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : Material(
              elevation: 0,
              color: Colors.transparent,
              child: SwitchListTile(
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                contentPadding: EdgeInsets.zero,
                title: const Text('Biometric App Lock'),
                subtitle: const Text('Require authentication to open the app'),
                secondary: const Icon(Icons.fingerprint),
                value: _enabled,
                onChanged: _toggle,
              ),
            ),
    );
  }
}
