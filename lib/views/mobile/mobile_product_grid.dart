import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pos_controller.dart';
import '../../widgets/product_card.dart';

class MobileProductGrid extends StatelessWidget {
  final PosController controller;

  const MobileProductGrid({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Obx(
        () => GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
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