
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Utilitas hashing PIN.
///
/// Alur keamanan:
/// 1. Saat user membuat PIN:
///    Generate salt acak, lalu hash = SHA-256(salt:pin).
/// 2. Saat user membuka aplikasi:
///    Ambil salt dari database, hitung ulang hash, lalu bandingkan.
///
/// Mengapa menggunakan salt?
/// - PIN yang sama menghasilkan hash berbeda jika salt berbeda.
/// - Membantu mencegah penggunaan rainbow table.
///
/// Catatan:
/// SHA-256 bukan algoritma khusus password hashing.
/// Untuk keamanan produksi, gunakan Argon2id atau PBKDF2
/// dengan konfigurasi yang sesuai.
class PinHasher {
  PinHasher._();

  /// Panjang salt dalam byte.
  static const int _saltLength = 16;

  /// Generate salt kriptografis acak.
  static String generateSalt() {
    final random = Random.secure();

    final bytes = List<int>.generate(
      _saltLength,
          (_) => random.nextInt(256),
    );

    return base64Encode(bytes);
  }

  /// Hash PIN dengan salt.
  ///
  /// Format string yang di-hash: $salt:$pin
  static String hash(String pin, String salt) {
    final bytes = utf8.encode('$salt:$pin');

    return sha256.convert(bytes).toString();
  }

  /// Verifikasi PIN.
  static bool verify(
      String pin,
      String salt,
      String expectedHash,
      ) {
    final actualHash = hash(pin, salt);

    if (actualHash.length != expectedHash.length) {
      return false;
    }

    // Constant-time comparison untuk hash dengan panjang sama.
    var result = 0;

    for (var i = 0; i < actualHash.length; i++) {
      result |= actualHash.codeUnitAt(i) ^
      expectedHash.codeUnitAt(i);
    }

    return result == 0;
  }
}
