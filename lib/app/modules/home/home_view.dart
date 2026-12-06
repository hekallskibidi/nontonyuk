import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/poster_image.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/show_model.dart';
import '../../routes/app_routes.dart';
import '../shell/shell_controller.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Obx(() {
        final items = controller.active;
        final failure = controller.failure;
        return ListView(
          controller: controller.scrollC,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _topBar(),
            const SizedBox(height: 12),
            Text('Temukan cerita\nberikutnya.', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 16),
            if (!controller.isSearching && !controller.catalogLoading.value && controller.featured != null)
              _featured(controller.featured!),
            if (!controller.isSearching && controller.featured != null) const SizedBox(height: 16),
            TextField(
              controller: controller.searchC,
              onChanged: controller.onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari judul serial...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textMuted, size: 20),
                suffixIcon: controller.isSearching
                    ? IconButton(
                        tooltip: 'Hapus filter',
                        icon: const Icon(Icons.close, size: 18, color: AppColors.textMuted),
                        onPressed: controller.clearFilters)
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            _genres(),
            const SizedBox(height: 16),
            if (controller.busy)
              _skeletonGrid()
            else if (failure != null)
              ErrorStateView(message: failure.message, onRetry: controller.retry)
            else if (items.isEmpty)
              EmptyStateView(
                icon: Icons.search_off,
                title: controller.isSearching
                    ? 'Tidak ada hasil untuk "${controller.query.value}"'
                    : 'Belum ada serial',
                subtitle: 'Coba kata kunci lain atau hapus filter.',
                actionLabel: 'Hapus filter',
                onAction: controller.clearFilters,
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(controller.isSearching ? 'Hasil pencarian' : 'Jelajahi serial',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text('${items.length} serial',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ],
              ),
              const SizedBox(height: 12),
              _grid(items),
              if (!controller.isSearching && controller.topRated.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Rating tertinggi', style: Theme.of(context).textTheme.titleMedium),
                const Text('dari katalog yang dimuat',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 160,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.topRated.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) =>
                        SizedBox(width: 104, child: _card(controller.topRated[i], showTitle: false)),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 24),
            Center(
              child: TextButton(
                onPressed: () => launchUrl(Uri.parse('https://www.tvmaze.com/'),
                    mode: LaunchMode.externalApplication),
                child: const Text('Data serial oleh TVmaze (CC BY-SA)',
                    style: TextStyle(color: AppColors.electricPurple, fontSize: 11)),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _topBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            children: [
              TextSpan(text: 'Nonton', style: TextStyle(color: AppColors.textPrimary)),
              TextSpan(text: 'Yuk', style: TextStyle(color: AppColors.electricPurple)),
            ],
          ),
        ),
        Obx(() => controller.auth.isLoggedIn
            ? IconButton(
                tooltip: 'Akun',
                onPressed: () => Get.find<ShellController>().requestTab(1),
                icon: const Icon(Icons.account_circle, color: AppColors.textSecondary))
            : TextButton(
                onPressed: () => Get.toNamed(Routes.login),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.surfaceRaised,
                  foregroundColor: AppColors.textPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.borderSubtle)),
                ),
                child: const Text('Masuk', style: TextStyle(fontSize: 12)))),
      ],
    );
  }

  Widget _featured(ShowModel s) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 96, child: PosterImage(url: s.imageUrl)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pilihan editor', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                const SizedBox(height: 4),
                Text(s.name,
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('${s.genreLabel} - ${s.year}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                const SizedBox(height: 4),
                Text(s.ratingLabel, style: const TextStyle(color: AppColors.neonLime, fontSize: 11)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36, width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.toNamed(Routes.detail, arguments: s.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.hotPink,
                      foregroundColor: AppColors.background,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Lihat Detail',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _genres() {
    final list = controller.genres;
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final g = list[i];
          final selected = controller.genre.value == g;
          return GestureDetector(
            onTap: () => controller.genre.value = g,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: selected ? AppColors.neonLime : AppColors.borderSubtle),
              ),
              child: Text(g,
                  style: TextStyle(
                      color: selected ? AppColors.neonLime : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
            ),
          );
        },
      ),
    );
  }

  Widget _grid(List<ShowModel> items) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 14, childAspectRatio: 0.52),
        itemBuilder: (_, i) => _card(items[i]),
      );

  Widget _card(ShowModel s, {bool showTitle = true}) {
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.detail, arguments: s.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PosterImage(url: s.imageUrl),
          if (showTitle) ...[
            const SizedBox(height: 6),
            Text(s.name,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
            Text(s.ratingLabel,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
          ],
        ],
      ),
    );
  }

  Widget _skeletonGrid() => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 14, childAspectRatio: 0.52),
        itemBuilder: (_, __) => const PosterSkeleton(),
      );
}
