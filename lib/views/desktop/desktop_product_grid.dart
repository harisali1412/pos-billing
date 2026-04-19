import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pos_controller.dart';
import '../../widgets/product_card.dart';

class DesktopProductGrid extends StatelessWidget {
  final PosController controller;

  const DesktopProductGrid({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Obx(
        () => GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 0.75,
          ),
          itemCount: controller.filteredProducts.length,
          itemBuilder: (_, i) {
            final p = controller.filteredProducts[i];
            return ProductCard(product: p, controller: controller);
          },
        ),
      ),
    );
  }
}