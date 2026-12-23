import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  Future<bool> verify(String reason) async {
    if (kIsWeb ||
        !const {
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
        }.contains(defaultTargetPlatform)) {
      throw StateError('Biometrik tidak tersedia di perangkat ini.');
    }
    final auth = LocalAuthentication();
    try {
      if (!await auth.canCheckBiometrics) {
        throw StateError('Perangkat ini tidak mendukung biometrik.');
      }
      if ((await auth.getAvailableBiometrics()).isEmpty) {
        throw StateError(
          'Daftarkan sidik jari atau biometrik terlebih dahulu di pengaturan perangkat.',
        );
      }
      return await auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
    } on LocalAuthException catch (error) {
      switch (error.code) {
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.userRequestedFallback:
          return false;
        case LocalAuthExceptionCode.temporaryLockout:
        case LocalAuthExceptionCode.biometricLockout:
          throw StateError(
            'Biometrik terkunci. Gunakan kata sandi atau coba lagi nanti.',
          );
        default:
          throw StateError(
            'Biometrik tidak dapat digunakan. Masuk dengan kata sandi.',
          );
      }
    }
  }
}
