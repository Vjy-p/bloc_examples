import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AppLockService {
  AppLockService._();

  static final AppLockService instance = AppLockService._();

  final LocalAuthentication _auth = LocalAuthentication();

  static const storage = FlutterSecureStorage();

  static const _enabledKey = 'app_lock_enabled';

  Future<bool> isEnabled() async {
    final resp = await storage.read(key: _enabledKey);
    return jsonDecode(resp ?? "false");
  }

  Future<void> setEnabled(bool enabled) async {
    await storage.write(key: _enabledKey, value: jsonEncode(enabled));
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Authenticate to unlock your app',
        // Allows the OS to offer device PIN/passcode fallback.
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      return false;
    }
  }

  Future<bool> canAuthenticate() async {
    try {
      return await _auth.isDeviceSupported();
    } on LocalAuthException {
      return false;
    }
  }
}
