import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'failures.dart';

class ErrorMapper {
  static Failure fromDio(Object e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.cancel:
          throw const RequestCancelled();
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return const NetworkFailure();
        case DioExceptionType.badResponse:
          final code = e.response?.statusCode;
          if (code == 404) return const NotFoundFailure();
          if (code == 429) return const ServerFailure(429);
          return ServerFailure(code);
        default:
          return const NetworkFailure();
      }
    }
    if (e is FormatException || e is TypeError) return const ParseFailure();
    return const Failure('Terjadi kesalahan. Coba lagi.');
  }

  static Failure fromAuth(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return const AuthFailure('Format email tidak valid.');
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return const AuthFailure('Email atau password salah.');
        case 'email-already-in-use':
          return const AuthFailure('Email sudah terdaftar. Silakan masuk.');
        case 'weak-password':
          return const AuthFailure(
              'Password terlalu lemah. Minimal 6 karakter.');
        case 'too-many-requests':
          return const AuthFailure(
              'Terlalu banyak percobaan. Coba lagi nanti.');
        case 'network-request-failed':
          return const AuthFailure('Koneksi internet bermasalah. Coba lagi.');
        default:
          return AuthFailure('Gagal memproses akun (${e.code}). Coba lagi.');
      }
    }
    return const AuthFailure('Terjadi kesalahan. Coba lagi.');
  }

  static Failure fromFirestore(Object e) {
    if (e is FirebaseException) {
      switch (e.code) {
        case 'permission-denied':
          return const PermissionFailure();
        case 'unavailable':
        case 'deadline-exceeded':
          return const NetworkFailure();
        case 'not-found':
          return const NotFoundFailure();
        default:
          return Failure('Gagal memproses data (${e.code}). Coba lagi.');
      }
    }
    if (e is FormatException || e is TypeError) return const ParseFailure();
    return const Failure('Terjadi kesalahan. Coba lagi.');
  }
}
