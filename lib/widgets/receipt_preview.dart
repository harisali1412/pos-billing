import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../utils/receipt_generator.dart';

class ReceiptPreviewDialog extends StatelessWidget {
  final Map<Product, int> cart;
  final double subtotal;
  final double tax;
  final double total;
  final String orderNumber;
  final DateTime orderDate;

  const ReceiptPreviewDialog({
    super.key,
    required this.cart,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.orderNumber,
    required this.orderDate,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(20),
        // Use intrinsic height constrained to screen
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.receipt_long,
              size: 48,
              color: Color(0xFF2E7D32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Receipt Preview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            // Scrollable items area (flexible, not Expanded inside min-size Column)
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Order #: $orderNumber',
                            style: const TextStyle(fontSize: 13)),
                        Text(_formatDate(orderDate),
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('Time: ${_formatTime(orderDate)}',
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 12),
                    const Divider(),
                    // Column headers
                    Row(
                      children: const [
                        Expanded(
                            flex: 3,
                            child: Text('Item',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12))),
                        Expanded(
                            flex: 1,
                            child: Text('Qty',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12))),
                        Expanded(
                            flex: 2,
                            child: Text('Total',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12))),
                      ],
                    ),
                    const Divider(height: 8),
                    // Items
                    ...cart.entries.map((entry) {
                      final product = entry.key;
                      final quantity = entry.value;
                      final itemTotal = product.price * quantity;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(product.name,
                                  style: const TextStyle(fontSize: 13)),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text('x$quantity',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 13)),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Rs ${itemTotal.toStringAsFixed(2)}',
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const Divider(),
                    const SizedBox(height: 8),
                    _summaryRow('Subtotal',
                        'Rs ${subtotal.toStringAsFixed(2)}'),
                    const SizedBox(height: 4),
                    _summaryRow(
                        'Tax (5%)', 'Rs ${tax.toStringAsFixed(2)}'),
                    const SizedBox(height: 8),
                    _summaryRow(
                      'TOTAL',
                      'Rs ${total.toStringAsFixed(2)}',
                      bold: true,
                      valueColor: const Color(0xFF2E7D32),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Get.back();
                      await ReceiptGenerator.generateAndPrintReceipt(
                        cart: cart,
                        subtotal: subtotal,
                        tax: tax,
                        total: total,
                        orderNumber: orderNumber,
                        orderDate: orderDate,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Generate Receipt'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool bold = false, Color? valueColor}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: bold ? 15 : 13,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value,
            style: style.copyWith(
                color: valueColor ?? Colors.black)),
      ],
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/'
      '${date.year}';

  String _formatTime(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';
}