import 'dart:async';
import 'package:get/get.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/html_sanitizer.dart';
import '../../data/models/episode_model.dart';
import '../../data/models/show_model.dart';
import '../../data/models/watchlist_item.dart';
import '../../data/repositories/show_repository.dart';
import '../../data/repositories/watchlist_repository.dart';
import '../../data/services/auth_service.dart';

class DetailController extends GetxController {
  final repo = Get.find<ShowRepository>();
  final watchRepo = Get.find<WatchlistRepository>();
  final auth = Get.find<AuthService>();

  final show = Rxn<ShowModel>();
  final episodes = <EpisodeModel>[].obs;
  final showLoading = false.obs;
  final episodesLoading = false.obs;
  final showFailure = Rxn<Failure>();
  final episodesFailure = Rxn<Failure>();
  final isSaved = false.obs;
  final saving = false.obs;
  final tab = 0.obs;

  late final int showId;
  StreamSubscription<bool>? _savedSub;
  Worker? _authWorker;

  @override
  void onInit() {
    super.onInit();
    final arg = Get.arguments;
    showId = arg is int ? arg : (arg is ShowModel ? arg.id : int.tryParse('$arg') ?? 0);
    _authWorker = ever(auth.user, (_) => _bindSaved());
    _bindSaved();
    load();
  }

  void _bindSaved() {
    _savedSub?.cancel();
    _savedSub = null;
    final uid = auth.uid;
    if (uid == null || showId == 0) {
      isSaved.value = false;
      return;
    }
    _savedSub = watchRepo.watchSaved(uid, showId.toString()).listen(
      (v) => isSaved.value = v,
      onError: (_) => isSaved.value = false,
    );
  }

  String get synopsis => HtmlSanitizer.plain(show.value?.summaryHtml);

  Future<void> load() async {
    if (showId == 0) {
      showFailure.value = const NotFoundFailure();
      return;
    }
    showLoading.value = true;
    showFailure.value = null;
    try {
      show.value = await repo.detail(showId);
    } on RequestCancelled {
      return;
    } on Failure catch (f) {
      showFailure.value = f;
    } finally {
      showLoading.value = false;
    }
    if (show.value != null && showFailure.value == null) {
      await loadEpisodes();
    }
  }

  Future<void> loadEpisodes() async {
    episodesLoading.value = true;
    episodesFailure.value = null;
    try {
      episodes.assignAll(await repo.episodes(showId));
    } on RequestCancelled {
      return;
    } on Failure catch (f) {
      episodesFailure.value = f;
    } finally {
      episodesLoading.value = false;
    }
  }

  /// Guard aksi. Setelah login TIDAK otomatis menyimpan; user menekan tombol lagi.
  Future<void> save() async {
    final s = show.value;
    if (s == null || saving.value) return;
    if (!auth.requireAuth(SaveIntent(s.id))) return;
    if (isSaved.value) {
      Get.snackbar('Sudah tersimpan', 'Serial ini sudah ada di watchlist.',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    saving.value = true;
    try {
      await watchRepo.add(auth.uid!, WatchlistItem.fromShow(s));
      Get.snackbar('Tersimpan', '${s.name} masuk ke watchlist.',
          snackPosition: SnackPosition.BOTTOM);
    } on Failure catch (f) {
      Get.snackbar('Gagal menyimpan', f.message, snackPosition: SnackPosition.BOTTOM);
    } finally {
      saving.value = false;
    }
  }

  @override
  void onClose() {
    _savedSub?.cancel();
    _authWorker?.dispose();
    super.onClose();
  }
}
