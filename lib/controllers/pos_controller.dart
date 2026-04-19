import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos_billings/utils/invoice_generator.dart';
import 'package:pos_billings/utils/thermal_printer_service.dart';
import 'package:pos_billings/views/qr_invoice.dart';
import '../models/product.dart';

class PosController extends GetxController {
  // Sample products
  final products = <Product>[
    Product(name: "Classic Burger", price: 350, category: "Burgers"),
    Product(name: "Cheese Burger", price: 420, category: "Burgers"),
    Product(name: "Chicken Burger", price: 380, category: "Burgers"),
    Product(name: "Double Cheese Burger", price: 520, category: "Burgers"),
    Product(name: "Margherita Pizza", price: 650, category: "Pizza"),
    Product(name: "Pepperoni Pizza", price: 750, category: "Pizza"),
    Product(name: "BBQ Chicken Pizza", price: 850, category: "Pizza"),
    Product(name: "Coke", price: 120, category: "Drinks"),
    Product(name: "Sprite", price: 120, category: "Drinks"),
    Product(name: "Fanta", price: 120, category: "Drinks"),
    Product(name: "Ice Cream", price: 180, category: "Desserts"),
    Product(name: "Brownie", price: 250, category: "Desserts"),
    Product(name: "Cheesecake", price: 300, category: "Desserts"),
  ].obs;

  // Cart is a map of product -> quantity
  final cart = <Product, int>{}.obs;

  // Search query
  final searchQuery = ''.obs;

  // Selected category
  final selectedCategory = 'All'.obs;

  // Bottom sheet state
  final isCartSheetOpen = false.obs;

  // Computed filtered products
  List<Product> get filteredProducts {
    var filtered = products.where((product) {
      if (selectedCategory.value != 'All' &&
          product.category != selectedCategory.value) {
        return false;
      }
      if (searchQuery.value.isNotEmpty) {
        return product.name.toLowerCase().contains(
          searchQuery.value.toLowerCase(),
        );
      }
      return true;
    }).toList();
    return filtered;
  }

  // Computed subtotal (before tax)
  double get subtotal {
    double sum = 0;
    for (var entry in cart.entries) {
      sum += entry.key.price * entry.value;
    }
    return sum;
  }

  // Computed total (kept for backwards compatibility)
  double get total => subtotal;

  void debugCart() {
    print('========== CART DEBUG ==========');
    print('Cart size: ${cart.length}');
    for (var entry in cart.entries) {
      print(
        'Product: ${entry.key.name}, Qty: ${entry.value}, Price: ${entry.key.price}',
      );
    }
    print('Subtotal: $subtotal');
    print('================================');
  }

  // Add product to cart
  void addToCart(Product product) {
    if (cart.containsKey(product)) {
      cart[product] = cart[product]! + 1;
    } else {
      cart[product] = 1;
    }

    debugCart();

    Get.snackbar(
      "Added to Cart",
      "${product.name} added • Cart: ${getCartItemCount()} items",
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 1),
      backgroundColor: Colors.green.shade100,
      mainButton: TextButton(
        onPressed: () => openCartSheet(),
        child: const Text(
          "VIEW",
          style: TextStyle(
            color: Color(0xFF2E7D32),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void addProductByQr(String code) {
    final product = products.firstWhereOrNull(
      (p) => p.name == code);

    if (product != null) {
      addToCart(product);
      Get.snackbar(
        "Added",
        "${product.name} added to cart",
        backgroundColor: Colors.green.shade100,
      );
    } else {
      Get.snackbar(
        "Not Found",
        "No product found for: $code",
        backgroundColor: Colors.orange.shade100,
      );
    }
  }

  // Update quantity of a product in cart
  void updateQuantity(Product product, int newQuantity) {
    if (newQuantity <= 0) {
      cart.remove(product);
    } else {
      cart[product] = newQuantity;
    }
  }

  // Clear entire cart
  void clearCart() {
    cart.clear();
    Get.snackbar(
      "Cart Cleared",
      "All items removed from cart",
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 1),
      backgroundColor: Colors.orange.shade100,
    );
  }

  // Update search query
  void updateSearch(String query) {
    searchQuery.value = query;
  }

  // Update category
  void updateCategory(String category) {
    selectedCategory.value = category;
  }

  // Open cart bottom sheet
  void openCartSheet() {
    isCartSheetOpen.value = true;
  }

  // Close cart bottom sheet
  void closeCartSheet() {
    isCartSheetOpen.value = false;
  }

  // Get cart item count
  int getCartItemCount() {
    return cart.values.fold(0, (sum, qty) => sum + qty);
  }

  // Checkout — shows customer info dialog, then generates invoice + prints
  void checkout() async {
    if (cart.isEmpty) {
      Get.snackbar(
        "Cart Empty",
        "Please add items to cart before checkout",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
      );
      return;
    }

    closeCartSheet();

    print('========== CHECKOUT ==========');
    print('Cart items count: ${cart.length}');
    for (var entry in cart.entries) {
      print(
        'Product: ${entry.key.name}, Quantity: ${entry.value}, Price: ${entry.key.price}',
      );
    }

    await _showCustomerInfoDialog();
  }

  // Customer Information Dialog
  Future<void> _showCustomerInfoDialog() async {
    final nameController = TextEditingController(text: 'Walk-in Customer');
    final phoneController = TextEditingController(text: '');
    String paymentMethod = 'Cash';
    String? selectedPaymentMethod = 'Cash';

    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width:
              MediaQuery.of(Get.context!).size.width * 0.9, // Responsive width
          constraints: BoxConstraints(
            maxHeight:
                MediaQuery.of(Get.context!).size.height *
                0.8, // Max height 80% of screen
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header - Fixed at top
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(
                      Icons.person,
                      size: 48,
                      color: Color(0xFF2E7D32),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Customer Information',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Please enter customer details',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // Customer Name Field
                      TextField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Customer Name *',
                          hintText: 'Enter customer name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Phone Number Field
                      TextField(
                        controller: phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          hintText: 'Enter phone number',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone_outlined),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),

                      // Payment Method Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedPaymentMethod,
                        decoration: const InputDecoration(
                          labelText: 'Payment Method *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.payment),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        items:
                            ['Cash', 'Card', 'Mobile Payment', 'Bank Transfer']
                                .map(
                                  (method) => DropdownMenuItem(
                                    value: method,
                                    child: Row(
                                      children: [
                                        Icon(_getPaymentIcon(method), size: 20),
                                        const SizedBox(width: 8),
                                        Text(method),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            selectedPaymentMethod = value;
                            paymentMethod = value;
                          }
                        },
                      ),

                      const SizedBox(height: 20),

                      // Order Summary - More compact
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Order Summary',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Items:',
                                  style: TextStyle(fontSize: 13),
                                ),
                                Text(
                                  '${getCartItemCount()} items',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Subtotal:',
                                  style: TextStyle(fontSize: 13),
                                ),
                                Text(
                                  'Rs ${total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Tax (5%):',
                                  style: TextStyle(fontSize: 13),
                                ),
                                Text(
                                  'Rs ${(total * 0.05).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16, thickness: 1),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Grand Total:',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  'Rs ${(total * 1.05).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),

              // Buttons - Fixed at bottom
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (nameController.text.trim().isEmpty) {
                            Get.snackbar(
                              'Error',
                              'Please enter customer name',
                              backgroundColor: Colors.red.shade100,
                              snackPosition: SnackPosition.TOP,
                            );
                            return;
                          }
                          Get.back();
                          await _generateInvoice(
                            customerName: nameController.text.trim(),
                            customerPhone: phoneController.text.trim(),
                            paymentMethod: paymentMethod,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Generate Invoice'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Generate Invoice + Thermal Print
  Future<void> _generateInvoice({
    required String customerName,
    required String customerPhone,
    required String paymentMethod,
  }) async {
    final invoiceSubtotal = subtotal;
    final invoiceTax = subtotal * 0.05;
    final grandTotal = subtotal * 1.05;
    final invoiceNumber = _generateInvoiceNumber();
    final invoiceDate = DateTime.now();

    // Snapshot the cart before clearing it
    final cartSnapshot = Map<Product, int>.from(cart);

    print('========== GENERATING INVOICE ==========');
    for (var entry in cartSnapshot.entries) {
      print(
        '  ${entry.key.name}: ${entry.value} x ${entry.key.price} = ${entry.key.price * entry.value}',
      );
    }
    print('Subtotal: $invoiceSubtotal | Tax: $invoiceTax | Total: $grandTotal');
    print(
      'Invoice: $invoiceNumber | Customer: $customerName | Payment: $paymentMethod',
    );

    // Show loading
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      // 1️⃣ Generate PDF invoice
      await InvoiceGenerator.generateInvoice(
        cart: cartSnapshot,
        subtotal: invoiceSubtotal,
        tax: invoiceTax,
        total: grandTotal,
        invoiceNumber: invoiceNumber,
        invoiceDate: invoiceDate,
        customerName: customerName,
        customerPhone: customerPhone.isEmpty ? 'N/A' : customerPhone,
        paymentMethod: paymentMethod,
      );

      // 2️⃣ Print to thermal printer
      await ThermalPrinterService.printReceipt(
        cart: cartSnapshot,
        subtotal: invoiceSubtotal,
        tax: invoiceTax,
        total: grandTotal,
        orderNumber: invoiceNumber,
        orderDate: invoiceDate,
        printerIp: '192.168.0.136', // ← Change to your printer's IP
      );

      // 3️⃣ Clear cart after everything succeeds
      cart.clear();

      Get.back(); // Close loading dialog

      Get.snackbar(
        "Success",
        "Invoice generated & receipt printed!",
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.green.shade100,
      );
      Get.to(() => InvoiceQR(data: invoiceNumber));
    } catch (e) {
      Get.back(); // Close loading dialog
      print('Error: $e');


      // If thermal print fails, still show success for the PDF invoice
      // but warn about the printer
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused') ||
          e.toString().contains('timed out')) {
        Get.snackbar(
          "Printer Offline",
          "Invoice saved but could not reach printer. Check IP/connection.",
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 5),
          backgroundColor: Colors.orange.shade100,
        );
      } else {
        Get.snackbar(
          "Error",
          "Failed to generate invoice: $e",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade100,
        );
      }
    }
  }

  // Generate Invoice Number
  String _generateInvoiceNumber() {
    final now = DateTime.now();
    final random = (now.microsecond % 1000).toString().padLeft(3, '0');
    return 'INV-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$random';
  }

  // Helper method to get payment icon
  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'Cash':
        return Icons.money;
      case 'Card':
        return Icons.credit_card;
      case 'Mobile Payment':
        return Icons.phone_android;
      case 'Bank Transfer':
        return Icons.account_balance;
      default:
        return Icons.payment;
    }
  }

}
