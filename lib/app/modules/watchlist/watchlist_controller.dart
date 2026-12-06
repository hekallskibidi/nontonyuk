import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/errors/failures.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/watchlist_item.dart';
import '../../data/repositories/watchlist_repository.dart';
import '../../data/services/auth_service.dart';

class WatchlistController extends GetxController {
  final repo = Get.find<WatchlistRepository>();
  final auth = Get.find<AuthService>();

  final items = <WatchlistItem>[].obs;
  final isLoading = false.obs;
  final failure = Rxn<Failure>();
  final statusFilter = 'Semua'.obs;

  StreamSubscription<List<WatchlistItem>>? _sub;
  Worker? _authWorker;
  int _bindGeneration = 0;

  static const filters = ['Semua', 'Mau ditonton', 'Sedang ditonton', 'Selesai'];

  @override
  void onInit() {
    super.onInit();
    _bind(auth.uid);
    _authWorker = ever<User?>(auth.user, (u) => _bind(u?.uid));
  }

  void _bind(String? uid) {
    final generation = ++_bindGeneration;
    _sub?.cancel();
    _sub = null;
    items.clear();
    failure.value = null;
    if (uid == null) {
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    _sub = repo.watch(uid).listen((data) {
      if (generation != _bindGeneration || auth.uid != uid) return;
      items.assignAll(data);
      isLoading.value = false;
      failure.value = null;
    }, onError: (Object e) {
      if (generation != _bindGeneration || auth.uid != uid) return;
      isLoading.value = false;
      failure.value = e is Failure ? e : const Failure('Gagal memuat watchlist. Coba lagi.');
    });
  }

  void retry() => _bind(auth.uid);

  List<WatchlistItem> get filtered {
    if (statusFilter.value == 'Semua') return items;
    return items.where((e) => WatchStatus.label(e.status) == statusFilter.value).toList();
  }

  int get total => items.length;
  int get watching => items.where((e) => e.status == WatchStatus.watching).length;
  int get completed => items.where((e) => e.status == WatchStatus.completed).length;

  Future<void> updateStatus(WatchlistItem item, String status) async {
    final uid = auth.uid;
    if (uid == null) return;
    try {
      await repo.status(uid, item.showId, status);
    } on Failure catch (f) {
      Get.snackbar('Gagal memperbarui', f.message, snackPosition: SnackPosition.BOTTOM);
    }
  }

  
Future<void> editNote(WatchlistItem item) async {
  final result = await Get.dialog<String>(
    _NoteEditorDialog(initialNote: item.note),
    barrierDismissible: false,
  );

  final uid = auth.uid;
  if (result == null || uid == null) return;

  try {
    await repo.note(uid, item.showId, result);
    Get.snackbar(
      'Berhasil',
      'Catatan berhasil disimpan.',
      snackPosition: SnackPosition.BOTTOM,
    );
  } on Failure catch (f) {
    Get.snackbar(
      'Gagal menyimpan catatan',
      f.message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

  Future<void> confirmDelete(WatchlistItem item) async {
    final ok = await Get.defaultDialog<bool>(
      title: 'Hapus dari watchlist?',
      middleText: item.name,
      titleStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
      middleTextStyle: const TextStyle(color: AppColors.textSecondary),
      backgroundColor: AppColors.backgroundElevated,
      textConfirm: 'Hapus', textCancel: 'Batal',
      confirmTextColor: AppColors.background, buttonColor: AppColors.error,
      cancelTextColor: AppColors.textSecondary,
      onConfirm: () => Get.back(result: true),
    );
    final uid = auth.uid;
    if (ok != true || uid == null) return;
    try {
      await repo.remove(uid, item.showId);
      Get.snackbar('Dihapus', '${item.name} keluar dari watchlist.',
          snackPosition: SnackPosition.BOTTOM);
    } on Failure catch (f) {
      Get.snackbar('Gagal menghapus', f.message, snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> logout() async {
    final ok = await Get.defaultDialog<bool>(
      title: 'Keluar dari akun?',
      middleText: 'Watchlist pribadi tidak akan tampil sampai kamu masuk lagi.',
      titleStyle: const TextStyle(color: AppColors.textPrimary, fontSize: 16),
      middleTextStyle: const TextStyle(color: AppColors.textSecondary),
      backgroundColor: AppColors.backgroundElevated,
      textConfirm: 'Keluar', textCancel: 'Batal',
      confirmTextColor: AppColors.background, buttonColor: AppColors.error,
      cancelTextColor: AppColors.textSecondary,
      onConfirm: () => Get.back(result: true),
    );
    if (ok != true) return;
    await auth.signOut();
    Get.snackbar('Berhasil keluar', 'Katalog tetap bisa dijelajahi.',
        snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    _bindGeneration++;
    _sub?.cancel();
    _authWorker?.dispose();
    super.onClose();
  }
}




class _NoteEditorDialog extends StatefulWidget {
  final String initialNote;

  const _NoteEditorDialog({required this.initialNote});

  @override
  State<_NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<_NoteEditorDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.backgroundElevated,
      title: const Text(
        'Catatan pribadi',
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
        ),
      ),
      content: TextField(
        controller: _controller,
        maxLength: 2000,
        maxLines: 5,
        autofocus: true,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: const InputDecoration(
          hintText: 'Tulis catatanmu...',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text(
            'Batal',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        ElevatedButton(
          onPressed: () => Get.back(result: _controller.text),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.hotPink,
            foregroundColor: AppColors.background,
          ),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

