import 'dart:io';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import '../models/product.dart';

class ThermalPrinterService {
  static Future<void> printReceipt({
    required Map<Product, int> cart,
    required double subtotal,
    required double tax,
    required double total,
    required String orderNumber,
    required DateTime orderDate,
    String printerIp = '192.168.1.100',
    int printerPort = 9100,
  }) async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm80, profile);
    List<int> bytes = [];

    // Header
    bytes += generator.text('COMPANY NAME',
        styles: const PosStyles(align: PosAlign.center, bold: true,
            height: PosTextSize.size2, width: PosTextSize.size2));
    bytes += generator.text('123 Street, Lahore',
        styles: const PosStyles(align: PosAlign.center));
    bytes += generator.text('Ph: +92-XXX-XXXXXXX',
        styles: const PosStyles(align: PosAlign.center));
    bytes += generator.hr();

    // Invoice info
    bytes += generator.text('Invoice #: $orderNumber',
        styles: const PosStyles(bold: true));
    bytes += generator.text(
        'Date: ${orderDate.day}/${orderDate.month}/${orderDate.year}');
    bytes += generator.hr();

    // Column headers
    bytes += generator.row([
      PosColumn(text: 'Item', width: 6, styles: const PosStyles(bold: true)),
      PosColumn(text: 'Qty', width: 2,
          styles: const PosStyles(bold: true, align: PosAlign.center)),
      PosColumn(text: 'Total', width: 4,
          styles: const PosStyles(bold: true, align: PosAlign.right)),
    ]);
    bytes += generator.hr();

    // Items
    for (final entry in cart.entries) {
      final product = entry.key;
      final qty = entry.value;
      final itemTotal = product.price * qty;
      bytes += generator.row([
        PosColumn(text: product.name, width: 6),
        PosColumn(text: 'x$qty', width: 2,
            styles: const PosStyles(align: PosAlign.center)),
        PosColumn(
            text: 'Rs ${itemTotal.toStringAsFixed(0)}',
            width: 4,
            styles: const PosStyles(align: PosAlign.right)),
      ]);
    }

    bytes += generator.hr();

    // Totals
    bytes += generator.row([
      PosColumn(text: 'Subtotal', width: 8),
      PosColumn(text: 'Rs ${subtotal.toStringAsFixed(0)}', width: 4,
          styles: const PosStyles(align: PosAlign.right)),
    ]);
    bytes += generator.row([
      PosColumn(text: 'Tax', width: 8),
      PosColumn(text: 'Rs ${tax.toStringAsFixed(0)}', width: 4,
          styles: const PosStyles(align: PosAlign.right)),
    ]);
    bytes += generator.row([
      PosColumn(text: 'TOTAL', width: 8, styles: const PosStyles(bold: true)),
      PosColumn(text: 'Rs ${total.toStringAsFixed(0)}', width: 4,
          styles: const PosStyles(bold: true, align: PosAlign.right)),
    ]);

    bytes += generator.hr();
    bytes += generator.text('Thank you for your visit!',
        styles: const PosStyles(align: PosAlign.center, bold: true));
    bytes += generator.feed(3);
    bytes += generator.cut();

    // Send directly via TCP socket — no esc_pos_printer needed
    final socket = await Socket.connect(printerIp, printerPort,
        timeout: const Duration(seconds: 5));
    socket.add(bytes);
    await socket.flush();
    await socket.close();
  }
}