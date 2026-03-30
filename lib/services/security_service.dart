import 'package:local_auth/local_auth.dart';

class SecurityService {
  final LocalAuthentication _localAuthentication = LocalAuthentication();

  Future<bool> isBiometricAvailable() async {
    try {
      return await _localAuthentication.canCheckBiometrics ||
          await _localAuthentication.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometric() async {
    try {
      final bool available = await isBiometricAvailable();
      if (!available) {
        return false;
      }

      return await _localAuthentication.authenticate(
        localizedReason: 'Unlock Smart Meeting Assistant',
        options: const AuthenticationOptions(biometricOnly: false),
      );
    } catch (_) {
      return false;
    }
  }

  bool verifyPin({required String input, required String? savedPin}) {
    if (savedPin == null || savedPin.isEmpty) {
      return false;
    }
    return input == savedPin;
  }
}
