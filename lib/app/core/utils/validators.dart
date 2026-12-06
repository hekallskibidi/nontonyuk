class Validators {
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  static String? email(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Email wajib diisi.';
    if (!_email.hasMatch(s)) return 'Format email tidak valid.';
    return null;
  }

  static String? password(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Password wajib diisi.';
    if (s.length < 6) return 'Password minimal 6 karakter.';
    return null;
  }

  static String? confirm(String? v, String original) {
    if ((v ?? '').isEmpty) return 'Konfirmasi password wajib diisi.';
    if (v != original) return 'Konfirmasi password tidak sama.';
    return null;
  }
}
