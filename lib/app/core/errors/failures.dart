class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure() : super('Koneksi internet bermasalah. Periksa jaringanmu, lalu coba lagi.');
}

class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(this.statusCode) : super('Server sedang bermasalah. Coba lagi beberapa saat.');
}

class NotFoundFailure extends Failure {
  const NotFoundFailure() : super('Data tidak ditemukan.');
}

class ParseFailure extends Failure {
  const ParseFailure() : super('Data tidak dapat dibaca. Coba lagi.');
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class PermissionFailure extends Failure {
  const PermissionFailure() : super('Akses ditolak. Pastikan kamu sudah masuk.');
}

/// Sinyal kontrol, BUKAN kegagalan. Tidak boleh ditampilkan sebagai error jaringan.
class RequestCancelled implements Exception {
  const RequestCancelled();
}
