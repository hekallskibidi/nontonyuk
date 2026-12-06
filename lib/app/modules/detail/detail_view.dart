import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/poster_image.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/state_views.dart';
import 'detail_controller.dart';

class DetailView extends GetView<DetailController> {
  const DetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_ios_new, size: 18, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (controller.showLoading.value) {
            return const Padding(padding: EdgeInsets.all(20), child: PosterSkeleton());
          }
          final f = controller.showFailure.value;
          if (f != null) {
            return ErrorStateView(message: f.message, onRetry: controller.load);
          }
          final s = controller.show.value;
          if (s == null) {
            return const EmptyStateView(
                icon: Icons.movie_outlined, title: 'Data tidak tersedia', subtitle: 'Coba buka ulang.');
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 140, child: PosterImage(url: s.imageOriginal ?? s.imageUrl)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.name, style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 8),
                        Text('${s.year} - ${s.genreLabel}',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 8),
                        if (s.status != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceRaised,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderSubtle),
                            ),
                            child: Text(s.status!,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                          ),
                        const SizedBox(height: 10),
                        Text(s.ratingLabel,
                            style: const TextStyle(
                                color: AppColors.neonLime, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Text(s.network == null ? 'Jaringan tidak tersedia' : 'Jaringan: ${s.network}',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        if (s.runtime != null)
                          Text('${s.runtime} menit / episode',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text('Sinopsis', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(controller.synopsis,
                  style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: 20),
              Obx(() => PrimaryButton(
                    label: controller.isSaved.value ? 'Tersimpan' : '+ Tambahkan ke Watchlist',
                    loading: controller.saving.value,
                    onPressed: controller.isSaved.value
                        ? () => Get.snackbar('Sudah tersimpan',
                            'Ubah status dan catatan di tab Watchlist.',
                            snackPosition: SnackPosition.BOTTOM)
                        : controller.save,
                  )),
              const SizedBox(height: 20),
              _tabs(),
              const SizedBox(height: 12),
              _tabBody(),
            ],
          );
        }),
      ),
    );
  }

  Widget _tabs() {
    const labels = ['Overview', 'Episodes', 'Info'];
    return Obx(() => Row(
          children: List.generate(labels.length, (i) {
            final active = controller.tab.value == i;
            return Padding(
              padding: const EdgeInsets.only(right: 18),
              child: GestureDetector(
                onTap: () => controller.tab.value = i,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(labels[i],
                        style: TextStyle(
                            color: active ? AppColors.textPrimary : AppColors.textMuted,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
                    const SizedBox(height: 4),
                    Container(height: 2, width: 48,
                        color: active ? AppColors.hotPink : Colors.transparent),
                  ],
                ),
              ),
            );
          }),
        ));
  }

  Widget _tabBody() {
    return Obx(() {
      if (controller.tab.value == 0) {
        return const Text('Gunakan tab Episodes untuk melihat daftar episode dari TVmaze.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12));
      }
      if (controller.tab.value == 2) {
        final s = controller.show.value!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _info('ID TVmaze', '${s.id}'),
            _info('Status', s.status ?? 'Tidak tersedia'),
            _info('Premiered', s.premiered ?? 'Tidak tersedia'),
            _info('Genre', s.genres.isEmpty ? 'Tidak tersedia' : s.genres.join(', ')),
            _info('Rating', s.ratingLabel),
          ],
        );
      }
      if (controller.episodesLoading.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator(color: AppColors.hotPink)),
        );
      }
      final f = controller.episodesFailure.value;
      if (f != null) {
        return ErrorStateView(message: f.message, onRetry: controller.loadEpisodes);
      }
      if (controller.episodes.isEmpty) {
        return const EmptyStateView(
            icon: Icons.list_alt, title: 'Belum ada episode', subtitle: 'TVmaze belum memiliki data episode.');
      }
      return Column(
        children: controller.episodes
            .map((e) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${e.code} - ${e.name}',
                          style: const TextStyle(
                              color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(e.meta.isEmpty ? 'Tanggal tidak tersedia' : e.meta,
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                    ],
                  ),
                ))
            .toList(),
      );
    });
  }

  Widget _info(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(k, style: const TextStyle(color: AppColors.textMuted, fontSize: 12))),
            Expanded(child: Text(v, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
          ],
        ),
      );
}
