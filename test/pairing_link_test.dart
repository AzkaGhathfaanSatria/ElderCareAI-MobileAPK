import 'package:eldercare_mobile/core/pairing_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parsePairingLink', () {
    test('QR valid -> alamat server dan device key terbaca', () {
      final r = parsePairingLink('eldercare://pair?u=http://192.168.1.10:4000&k=ecw_abc123');
      expect(r.error, isNull);
      expect(r.info!.url, 'http://192.168.1.10:4000');
      expect(r.info!.key, 'ecw_abc123');
    });

    test('alamat yang di-encode dan garis miring di akhir dirapikan', () {
      final r = parsePairingLink(
        'eldercare://pair?u=${Uri.encodeComponent("https://api.contoh.id/")}&k=ecw_x',
      );
      expect(r.info!.url, 'https://api.contoh.id');
    });

    test('bukan tautan ElderCare ditolak', () {
      expect(parsePairingLink('https://contoh.id').error, contains('bukan kode pairing'));
      expect(parsePairingLink('eldercare://lain?u=http://a.b&k=ecw_x').error, contains('bukan kode pairing'));
    });

    test('key bukan wearable (tanpa awalan ecw_) ditolak', () {
      final r = parsePairingLink('eldercare://pair?u=http://192.168.1.10:4000&k=ecc_abc');
      expect(r.info, isNull);
      expect(r.error, contains('ecw_'));
    });

    test('alamat server tidak valid ditolak', () {
      expect(parsePairingLink('eldercare://pair?k=ecw_x').error, contains('Alamat server tidak valid'));
      expect(parsePairingLink('eldercare://pair?u=ftp://a.b&k=ecw_x').error, contains('Alamat server tidak valid'));
    });
  });

  group('validatePairing (isian manual)', () {
    test('spasi di tepi diabaikan', () {
      final r = validatePairing('  http://10.0.0.2:4000/ ', ' ecw_k ');
      expect(r.info!.url, 'http://10.0.0.2:4000');
      expect(r.info!.key, 'ecw_k');
    });
  });
}
