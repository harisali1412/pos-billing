import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pos_controller.dart';
import '../../widgets/cart_bottom_sheet.dart';
import 'desktop_sidebar.dart';
import 'desktop_main_content.dart';

class DesktopPosView extends StatelessWidget {
  final PosController controller;

  const DesktopPosView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DesktopSidebar(controller: controller),
            DesktopMainContent(controller: controller),
          ],
        ),
        // Cart Bottom Sheet Modal
        Obx(() => controller.isCartSheetOpen.value
            ? GestureDetector(
                onTap: controller.closeCartSheet,
                child: Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: 600,
                        height: 700,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: CartBottomSheet(
                          controller: controller,
                          scrollController: null,
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink()),
      ],
    );
  }
}