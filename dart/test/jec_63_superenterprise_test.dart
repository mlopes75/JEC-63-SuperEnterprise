import 'package:test/test.dart';
import 'package:jec_63_superenterprise/jec_63_superenterprise.dart';

void main() {
  group('JEC-63 SuperEnterprise (63-Bit Sign-Safe)', () {
    test('Garante Bit 63 = 0 (sempre positivo mesmo no header maximo 63)', () {
      final minH = Jec63SuperEnterprise.pack(
        headerBits: 0, century: 'Z', year: 26, month: 9, day: 30,
        hourUtc: 23, minute: 53, second: 14, microsecond: 421983,
      );
      final maxH = Jec63SuperEnterprise.pack(
        headerBits: 63, century: 'Z', year: 26, month: 9, day: 30,
        hourUtc: 23, minute: 53, second: 14, microsecond: 421983,
      );

      expect(minH, greaterThan(0));
      expect(maxH, greaterThan(0));
      expect(maxH, greaterThan(minH));
    });

    test('Rejeita header >= 64 para proteger o Bit 63', () {
      expect(
        () => Jec63SuperEnterprise.pack(
          headerBits: 64, century: 'Z', year: 26, month: 1, day: 1,
          hourUtc: 0, minute: 0, second: 0,
        ),
        throwsRangeError,
      );
    });

    test('Formatacao UTC e derivacao de fuso horario local', () {
      final packed = Jec63SuperEnterprise.pack(
        headerBits: 42, century: 'Z', year: 26, month: 9, day: 30,
        hourUtc: 23, minute: 53, second: 14, microsecond: 421983,
      );
      final jec = Jec63SuperEnterprise.unpack(packed);

      expect(jec.headerBits, equals(42));
      expect(jec.stringUTC, equals('Z26J0Y5314.421983'));
      expect(jec.stringLocal(offsetHours: 1), equals('Z26KAZ5314.421983'));
    });
  });
}
