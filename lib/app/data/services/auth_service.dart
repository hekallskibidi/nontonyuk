import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../core/errors/error_mapper.dart';
import '../../core/errors/failures.dart';
import '../../routes/app_routes.dart';

abstract class PendingIntent {}

class TabIntent extends PendingIntent {
  final int index;
  TabIntent(this.index);
}

class RouteIntent extends PendingIntent {
  final String name;
  RouteIntent(this.name);
}

/// Dicatat agar tujuan tidak hilang. TIDAK memicu penyimpanan otomatis.
class SaveIntent extends PendingIntent {
  final int showId;
  SaveIntent(this.showId);
}

class AuthService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final Rxn<User> user = Rxn<User>();
  PendingIntent? _pending;

  bool get isLoggedIn => user.value != null;
  String? get uid => user.value?.uid;
  String? get email => user.value?.email;

  @override
  void onInit() {
    super.onInit();
    user.value = _auth.currentUser;
    user.bindStream(_auth.authStateChanges());
  }

  void setPending(PendingIntent intent) => _pending = intent;

  /// Dipanggil saat pengguna membatalkan Login agar intent privat tidak dijalankan.
  void clearPending() => _pending = null;

  PendingIntent? takePending() {
    final p = _pending;
    _pending = null;
    return p;
  }

  /// Guard interaksi INTERNAL (tab & tombol simpan). Bukan GetMiddleware.
  bool requireAuth(PendingIntent intent) {
    if (isLoggedIn) return true;
    setPending(intent);
    Get.toNamed(Routes.login);
    return false;
  }

  Future<Failure?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      user.value = _auth.currentUser;
      return null;
    } catch (e) {
      return ErrorMapper.fromAuth(e);
    }
  }

  Future<Failure?> register(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      user.value = _auth.currentUser;
      return null;
    } catch (e) {
      return ErrorMapper.fromAuth(e);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    user.value = null;
  }
}
