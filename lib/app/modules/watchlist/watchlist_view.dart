import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/poster_image.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/watchlist_item.dart';
import '../../routes/app_routes.dart';
import '../shell/shell_controller.dart';
import 'watchlist_controller.dart';

class WatchlistView extends GetView<WatchlistController> {
  const WatchlistView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Obx(() {
        if (!controller.auth.isLoggedIn) {
          return EmptyStateView(
            icon: Icons.lock_outline,
            title: 'Watchlist butuh akun',
            subtitle: 'Masuk untuk menyimpan serial dan catatan pribadimu.',
            actionLabel: 'Masuk',
            onAction: () => Get.toNamed(Routes.login),
          );
        }
        final items = controller.filtered;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Watchlist', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            _accountHeader(),
            const SizedBox(height: 16),
            _filters(),
            const SizedBox(height: 16),
            if (controller.isLoading.value)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator(color: AppColors.hotPink)),
              )
            else if (controller.failure.value != null)
              ErrorStateView(message: controller.failure.value!.message, onRetry: controller.retry)
            else if (items.isEmpty)
              EmptyStateView(
                icon: Icons.bookmark_border,
                title: 'Watchlist masih kosong',
                subtitle: 'Simpan serial dari Home untuk mulai melacak.',
                actionLabel: 'Jelajahi serial',
                onAction: () => Get.find<ShellController>().requestTab(0),
              )
            else
              ...items.map(_card),
            const SizedBox(height: 16),
            _attribution(),
          ],
        );
      }),
    );
  }

  Widget _accountHeader() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.account_circle, color: AppColors.textSecondary, size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(controller.auth.email ?? '-',
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                    const Text('NontonYuk Member',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                  ],
                ),
              ),
              TextButton(
                onPressed: controller.logout,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Keluar', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.borderSubtle),
          const SizedBox(height: 10),
          Row(
            children: [
              _stat('Total', controller.total),
              _stat('Sedang ditonton', controller.watching),
              _stat('Selesai', controller.completed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, int value) => Expanded(
        child: Column(
          children: [
            Text('$value',
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 10)),
          ],
        ),
      );

  Widget _filters() {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: WatchlistController.filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final f = WatchlistController.filters[i];
          final selected = controller.statusFilter.value == f;
          return GestureDetector(
            onTap: () => controller.statusFilter.value = f,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: selected ? AppColors.neonLime : AppColors.borderSubtle),
              ),
              child: Text(f,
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

  Widget _card(WatchlistItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 56, child: PosterImage(url: item.imageUrl, radius: 8)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 2),
                Text('${item.genreLabel} - ${item.year}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                const SizedBox(height: 8),
                PopupMenuButton<String>(
                  initialValue: item.status,
                  color: AppColors.surfaceRaised,
                  onSelected: (v) => controller.updateStatus(item, v),
                  itemBuilder: (_) => WatchStatus.values
                      .map((v) => PopupMenuItem(
                            value: v,
                            child: Text(WatchStatus.label(v),
                                style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                          ))
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: AppColors.electricPurple),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(WatchStatus.label(item.status),
                            style: const TextStyle(color: AppColors.textPrimary, fontSize: 11)),
                        const SizedBox(width: 4),
                        const Icon(Icons.expand_more, size: 14, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(item.note.isEmpty ? '[Tulis catatan pribadi]' : 'Catatan: ${item.note}',
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                tooltip: 'Edit catatan',
                iconSize: 18,
                icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary),
                onPressed: () => controller.editNote(item),
              ),
              IconButton(
                tooltip: 'Hapus',
                iconSize: 18,
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                onPressed: () => controller.confirmDelete(item),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _attribution() => GestureDetector(
        onTap: () => launchUrl(Uri.parse('https://www.tvmaze.com/'),
            mode: LaunchMode.externalApplication),
        child: const Text('Data serial oleh TVmaze (CC BY-SA)',
            style: TextStyle(
                color: AppColors.electricPurple, fontSize: 11, decoration: TextDecoration.underline)),
      );
}
