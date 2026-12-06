import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../core/constants/api_constants.dart';
import '../../core/errors/failures.dart';
import '../../data/models/show_model.dart';
import '../../data/repositories/show_repository.dart';
import '../../data/services/auth_service.dart';

class HomeController extends GetxController {
  final repo = Get.find<ShowRepository>();
  final auth = Get.find<AuthService>();

  final searchC = TextEditingController();
  final scrollC = ScrollController();
  final query = ''.obs;
  final genre = 'Semua'.obs;

  final catalogLoading = false.obs;
  final searchLoading = false.obs;
  final catalogFailure = Rxn<Failure>();
  final searchFailure = Rxn<Failure>();

  final catalog = <ShowModel>[].obs;
  final results = <ShowModel>[].obs;

  CancelToken? _token;
  int _seq = 0;

  bool get isSearching => query.value.trim().isNotEmpty;
  bool get busy => isSearching ? searchLoading.value : catalogLoading.value;
  Failure? get failure => isSearching ? searchFailure.value : catalogFailure.value;

  @override
  void onInit() {
    super.onInit();
    debounce<String>(query, (q) => _runSearch(q.trim()), time: ApiConstants.debounce);
    loadCatalog();
  }

  /// Dipanggil setiap keystroke: invalidasi request lama SEBELUM debounce berjalan.
  void onQueryChanged(String v) {
    _seq++;
    _token?.cancel('query changed');
    _token = null;
    query.value = v;
    if (v.trim().isEmpty) {
      searchLoading.value = false;
      searchFailure.value = null;
      results.clear();
    } else {
      searchLoading.value = true;
      searchFailure.value = null;
    }
  }

  List<ShowModel> get active {
    final source = isSearching ? results : catalog;
    if (genre.value == 'Semua') return source;
    return source.where((s) => s.genres.contains(genre.value)).toList();
  }

  List<String> get genres {
    final set = <String>{};
    for (final s in catalog) {
      set.addAll(s.genres);
    }
    final list = set.toList()..sort();
    return ['Semua', ...list];
  }

  ShowModel? get featured {
    for (final s in catalog) {
      if (s.imageOriginal != null && s.rating != null) return s;
    }
    return catalog.isEmpty ? null : catalog.first;
  }

  List<ShowModel> get topRated {
    final list = catalog.where((s) => s.rating != null).toList()
      ..sort((a, b) => b.rating!.compareTo(a.rating!));
    return list.take(10).toList();
  }

  Future<void> loadCatalog() async {
    catalogLoading.value = true;
    catalogFailure.value = null;
    try {
      catalog.assignAll(await repo.catalog());
    } on RequestCancelled {
      return;
    } on Failure catch (f) {
      catalogFailure.value = f;
    } finally {
      catalogLoading.value = false;
    }
  }

  Future<void> _runSearch(String text) async {
    if (text.isEmpty) return;
    final seq = _seq;
    final token = CancelToken();
    _token = token;
    searchLoading.value = true;
    searchFailure.value = null;
    try {
      final data = await repo.search(text, token: token);
      if (seq != _seq || token.isCancelled) return;
      results.assignAll(data);
    } on RequestCancelled {
      return;
    } on Failure catch (f) {
      if (seq != _seq || token.isCancelled) return;
      results.clear();
      searchFailure.value = f;
    } finally {
      if (seq == _seq && !token.isCancelled) searchLoading.value = false;
    }
  }

  void clearFilters() {
    searchC.clear();
    onQueryChanged('');
    genre.value = 'Semua';
  }

  void retry() {
    if (isSearching) {
      _seq++;
      _token?.cancel('retry');
      _token = null;
      _runSearch(query.value.trim());
    } else {
      loadCatalog();
    }
  }

  @override
  void onClose() {
    _token?.cancel('controller closed');
    searchC.dispose();
    scrollC.dispose();
    super.onClose();
  }
}
