import 'package:eldercare_mobile/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('menolak kosong dan format salah', () {
      expect(Validators.email(null), 'Email wajib diisi.');
      expect(Validators.email('   '), 'Email wajib diisi.');
      expect(Validators.email('bukan-email'), 'Format email tidak valid.');
      expect(Validators.email('a@b'), 'Format email tidak valid.');
    });

    test('menerima email valid (spasi di tepi diabaikan)', () {
      expect(Validators.email('budi@contoh.id'), isNull);
      expect(Validators.email('  budi@contoh.id '), isNull);
    });
  });

  group('Validators.loginPassword', () {
    test('hanya meminta tidak kosong', () {
      expect(Validators.loginPassword(null), isNotNull);
      expect(Validators.loginPassword(''), isNotNull);
      expect(Validators.loginPassword('x'), isNull);
    });
  });

  group('Validators.name', () {
    test('batas 2 sampai 100 karakter', () {
      expect(Validators.name(''), 'Nama lengkap wajib diisi.');
      expect(Validators.name('A'), 'Nama minimal 2 karakter.');
      expect(Validators.name('Al'), isNull);
      expect(Validators.name('a' * 100), isNull);
      expect(Validators.name('a' * 101), 'Nama maksimal 100 karakter.');
    });
  });

  group('Validators.newPassword', () {
    test('minimal 8 karakter (sama dengan backend)', () {
      expect(Validators.newPassword(''), 'Password wajib diisi.');
      expect(Validators.newPassword('1234567'), 'Password minimal 8 karakter.');
      expect(Validators.newPassword('12345678'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('harus sama dengan password asli (dibaca saat validasi, bukan saat dibuat)', () {
      var original = 'rahasia123';
      final validate = Validators.confirmPassword(() => original);
      expect(validate(''), 'Konfirmasi password wajib diisi.');
      expect(validate('beda'), 'Konfirmasi password tidak sesuai.');
      expect(validate('rahasia123'), isNull);
      original = 'baru12345';
      expect(validate('rahasia123'), 'Konfirmasi password tidak sesuai.');
    });
  });
}
