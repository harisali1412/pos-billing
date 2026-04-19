import 'package:flutter/material.dart';
import '../../controllers/pos_controller.dart';
import 'desktop_search_header.dart';
import 'desktop_product_grid.dart';

class DesktopMainContent extends StatelessWidget {
  final PosController controller;

  const DesktopMainContent({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 3,
      child: Column(
        children: [
          DesktopSearchHeader(controller: controller),
          DesktopProductGrid(controller: controller),
        ],
      ),
    );
  }
}