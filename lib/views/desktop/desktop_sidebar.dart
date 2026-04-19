import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/pos_controller.dart';
import '../../widgets/category_tile.dart';

class DesktopSidebar extends StatelessWidget {
  final PosController controller;

  const DesktopSidebar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Container(
      width: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Text(
              "Categories",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                CategoryTile(
                  title: "All Products",
                  icon: Icons.grid_view_rounded,
                  isSelected: controller.selectedCategory.value == "All",
                  onTap: () => controller.updateCategory("All"),
                ),
                CategoryTile(
                  title: "Burgers",
                  icon: Icons.lunch_dining_rounded,
                  isSelected: controller.selectedCategory.value == "Burgers",
                  onTap: () => controller.updateCategory("Burgers"),
                ),
                CategoryTile(
                  title: "Pizza",
                  icon: Icons.local_pizza_rounded,
                  isSelected: controller.selectedCategory.value == "Pizza",
                  onTap: () => controller.updateCategory("Pizza"),
                ),
                CategoryTile(
                  title: "Beverages",
                  icon: Icons.local_cafe_rounded,
                  isSelected: controller.selectedCategory.value == "Drinks",
                  onTap: () => controller.updateCategory("Drinks"),
                ),
                CategoryTile(
                  title: "Desserts",
                  icon: Icons.icecream_rounded,
                  isSelected: controller.selectedCategory.value == "Desserts",
                  onTap: () => controller.updateCategory("Desserts"),
                ),
                CategoryTile(
                  title: "Combo Deals",
                  icon: Icons.local_offer_rounded,
                  isSelected: false,
                  onTap: () {},
                ),
                const Divider(),
                CategoryTile(
                  title: "Orders",
                  icon: Icons.receipt_long_rounded,
                  isSelected: false,
                  onTap: () {},
                ),
                CategoryTile(
                  title: "Reports",
                  icon: Icons.bar_chart_rounded,
                  isSelected: false,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    ));
  }
}