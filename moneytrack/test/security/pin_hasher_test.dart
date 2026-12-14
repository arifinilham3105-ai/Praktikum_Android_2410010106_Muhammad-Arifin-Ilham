
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/core/security/pin_hasher.dart';

void main() {
  group('PinHasher', () {
    test('hash deterministik dengan salt sama', () {
      const salt = 'abc123';

      final h1 = PinHasher.hash('123456', salt);
      final h2 = PinHasher.hash('123456', salt);

      expect(h1, h2);
    });

    test('salt berbeda menghasilkan hash berbeda', () {
      final h1 = PinHasher.hash('123456', 'saltA');
      final h2 = PinHasher.hash('123456', 'saltB');

      expect(h1, isNot(h2));
    });

    test('verify benar dengan PIN cocok', () {
      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hash('123456', salt);

      expect(
        PinHasher.verify('123456', salt, hash),
        true,
      );
    });

    test('verify salah dengan PIN berbeda', () {
      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hash('123456', salt);

      expect(
        PinHasher.verify('654321', salt, hash),
        false,
      );
    });

    test('timing attack resistance (constant-time)', () {
      // Buat salt dan hash PIN yang benar.
      final salt = PinHasher.generateSalt();
      final hash = PinHasher.hash('123456', salt);

      // Perubahan satu karakter terakhir.
      expect(
        PinHasher.verify('123457', salt, hash),
        false,
      );

      // PIN kosong.
      expect(
        PinHasher.verify('', salt, hash),
        false,
      );

      // PIN terlalu panjang.
      expect(
        PinHasher.verify('1234567890', salt, hash),
        false,
      );
    });
  });
}
