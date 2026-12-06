import 'package:flutter_test/flutter_test.dart';
import 'package:nontonyuk_app/app/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('accepts a basic valid email', () {
      expect(Validators.email('user@example.com'), isNull);
    });

    test('rejects empty and malformed email', () {
      expect(Validators.email('  '), 'Email wajib diisi.');
      expect(Validators.email('not-an-email'), 'Format email tidak valid.');
    });
  });

  group('Validators.password', () {
    test('requires at least six characters', () {
      expect(Validators.password('12345'), 'Password minimal 6 karakter.');
      expect(Validators.password('123456'), isNull);
    });
  });

  test('confirm requires exact match', () {
    expect(Validators.confirm('other', 'original'), 'Konfirmasi password tidak sama.');
    expect(Validators.confirm('original', 'original'), isNull);
  });
}
