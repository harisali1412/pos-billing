import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_billings/views/qr_scanner_screen.dart';
import '../controllers/pos_controller.dart';
import 'mobile/mobile_pos_view.dart';
import 'desktop/desktop_pos_view.dart';

class PosScreen extends StatelessWidget {
  final controller = Get.put(PosController());

  PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          "POS Billing System",
          style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: -0.5),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey.shade800,
        actions: [
          // Cart icon with badge
          Obx(
            () => Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_bag_outlined),
                  onPressed: () => controller.openCartSheet(),
                ),
                if (controller.getCartItemCount() > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E7D32),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '${controller.getCartItemCount()}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.person_outline), onPressed: () {}),
          const SizedBox(width: 8),
        ],
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 700) {
            return MobilePosView(controller: controller);
          } else {
            return DesktopPosView(controller: controller);
          }
        },
      ),

      floatingActionButton: Container(
        margin: const EdgeInsets.only(bottom: 80),
        child: IconButton(
          icon: const Icon(Icons.qr_code_scanner),
          onPressed: () => Get.to(() => QrScannerScreen()),
        ),
      ),
    );
  }
}
