import 'package:flutter/material.dart' hide SearchBar;
import 'package:get/get.dart';
import '../../controllers/pos_controller.dart';
import '../../widgets/search_bar.dart';
import '../../widgets/category_chip.dart';

class MobileSearchSection extends StatelessWidget {
  final PosController controller;

  const MobileSearchSection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Column(
        children: [
          SearchBar(controller: controller),
          const SizedBox(height: 12),
          Obx(() => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                CategoryChip(
                  label: "All",
                  isSelected: controller.selectedCategory.value == "All",
                  onTap: () => controller.updateCategory("All"),
                ),
                CategoryChip(
                  label: "Burgers",
                  isSelected: controller.selectedCategory.value == "Burgers",
                  onTap: () => controller.updateCategory("Burgers"),
                ),
                CategoryChip(
                  label: "Pizza",
                  isSelected: controller.selectedCategory.value == "Pizza",
                  onTap: () => controller.updateCategory("Pizza"),
                ),
                CategoryChip(
                  label: "Drinks",
                  isSelected: controller.selectedCategory.value == "Drinks",
                  onTap: () => controller.updateCategory("Drinks"),
                ),
                CategoryChip(
                  label: "Desserts",
                  isSelected: controller.selectedCategory.value == "Desserts",
                  onTap: () => controller.updateCategory("Desserts"),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}