import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../home/home_view.dart';
import '../watchlist/watchlist_view.dart';
import 'shell_controller.dart';

class ShellView extends GetView<ShellController> {
  const ShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          body: IndexedStack(
            index: controller.currentIndex.value,
            children: const [HomeView(), WatchlistView()],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.backgroundElevated,
              border: Border(top: BorderSide(color: AppColors.borderSubtle)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 64,
                child: Row(children: [
                  _item(0, Icons.home_outlined, 'Home'),
                  _item(1, Icons.bookmark_border, 'Watchlist'),
                ]),
              ),
            ),
          ),
        ));
  }

  Widget _item(int index, IconData icon, String label) {
    final active = controller.currentIndex.value == index;
    final color = active ? AppColors.hotPink : AppColors.textMuted;
    return Expanded(
      child: InkWell(
        onTap: () => controller.requestTab(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 11,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
