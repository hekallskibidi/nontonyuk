import 'package:flutter_test/flutter_test.dart';
import 'package:nontonyuk_app/app/core/utils/html_sanitizer.dart';

void main() {
  group('HtmlSanitizer.plain', () {
    test('strips markup and normalizes whitespace', () {
      expect(HtmlSanitizer.plain('<p>a <b>bold</b></p>'), 'a bold');
    });

    test('decodes HTML entities', () {
      expect(HtmlSanitizer.plain('<p>A &amp; B</p>'), 'A & B');
    });

    test('returns fallback for null or empty content', () {
      expect(HtmlSanitizer.plain(null), 'Ringkasan belum tersedia.');
      expect(HtmlSanitizer.plain('  '), 'Ringkasan belum tersedia.');
    });
  });
}
