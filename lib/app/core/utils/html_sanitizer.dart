import 'package:html/parser.dart' as html_parser;

class HtmlSanitizer {
  /// TVMaze mengirim summary sebagai HTML. Parser men-decode entity dengan benar.
  static String plain(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Ringkasan belum tersedia.';
    final doc = html_parser.parse(raw);
    final text = (doc.body?.text ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
    return text.isEmpty ? 'Ringkasan belum tersedia.' : text;
  }
}
