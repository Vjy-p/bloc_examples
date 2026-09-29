import 'package:bloc_examples/auth/data/app_lock_services.dart';
import 'package:flutter/material.dart';

class AppLockGate extends StatefulWidget {
  const AppLockGate({
    super.key,
    required this.child,
    required this.onAccountLogin,
    this.lockAfter = const Duration(seconds: 0),
  });

  final Widget child;

  // Navigate to your existing account-login/recovery screen.
  final VoidCallback onAccountLogin;

  // Zero means relock whenever the app returns from background.
  final Duration lockAfter;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  final _service = AppLockService.instance;

  bool _loading = true;
  bool _enabled = false;
  bool _locked = false;
  bool _authenticating = false;

  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadPreference();
  }

  Future<void> _loadPreference() async {
    final enabled = await _service.isEnabled();

    if (!mounted) return;

    setState(() {
      _enabled = enabled;
      _locked = enabled;
      _loading = false;
    });

    if (enabled) {
      await _unlock();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_enabled) return;

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgroundedAt ??= DateTime.now();
    }

    if (state == AppLifecycleState.resumed) {
      final backgroundedAt = _backgroundedAt;
      _backgroundedAt = null;

      if (backgroundedAt == null) return;

      final elapsed = DateTime.now().difference(backgroundedAt);

      if (elapsed >= widget.lockAfter) {
        setState(() => _locked = true);
        _unlock();
      }
    }
  }

  Future<void> _unlock() async {
    if (_authenticating || !_enabled) return;

    setState(() {
      _authenticating = true;
      _locked = true;
    });

    final success = await _service.authenticate();

    if (!mounted) return;

    setState(() {
      _authenticating = false;
      _locked = !success;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_enabled || !_locked) {
      return widget.child;
    }

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 72),
              const SizedBox(height: 16),
              const Text(
                'App locked',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Authenticate to continue.'),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _authenticating ? null : _unlock,
                icon: const Icon(Icons.fingerprint),
                label: const Text('Unlock'),
              ),
              TextButton(
                onPressed: widget.onAccountLogin,
                child: const Text('Use account login instead'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
