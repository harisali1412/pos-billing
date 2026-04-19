import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pos_controller.dart';
import '../../widgets/cart_bottom_sheet.dart';
import 'mobile_search_section.dart';
import 'mobile_product_grid.dart';

class MobilePosView extends StatelessWidget {
  final PosController controller;

  const MobilePosView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            MobileSearchSection(controller: controller),
            MobileProductGrid(controller: controller),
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
                      child: DraggableScrollableSheet(
                        initialChildSize: 0.9,
                        minChildSize: 0.5,
                        maxChildSize: 0.95,
                        builder: (context, scrollController) {
                          return Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                            ),
                            child: CartBottomSheet(
                              controller: controller,
                              scrollController: scrollController,
                            ),
                          );
                        },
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