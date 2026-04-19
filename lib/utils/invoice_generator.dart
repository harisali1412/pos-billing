import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/product.dart';

class InvoiceGenerator {
  static Future<void> generateInvoice({
    required Map<Product, int> cart,
    required double subtotal,
    required double tax,
    required double total,
    required String invoiceNumber,
    required DateTime invoiceDate,
    required String customerName,
    required String customerPhone,
    required String paymentMethod,
  }) async {
    // Debug: Print cart data
    print('========== INVOICE GENERATOR ==========');
    print('Cart length: ${cart.length}');
    print('Cart entries:');
    for (var entry in cart.entries) {
      print(
        '  - ${entry.key.name}: Qty ${entry.value}, Price ${entry.key.price}',
      );
    }
    print('Subtotal: $subtotal');
    print('Tax: $tax');
    print('Total: $total');

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(30),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                _buildCompanyHeader(),
                pw.SizedBox(height: 30),

                // Invoice Title
                _buildInvoiceTitle(invoiceNumber, invoiceDate),
                pw.SizedBox(height: 20),

                // Customer Details
                _buildCustomerDetails(customerName, customerPhone),
                pw.SizedBox(height: 20),

                // Items Table
                _buildItemsTable(cart),
                pw.SizedBox(height: 20),

                // Totals
                _buildTotals(subtotal, tax, total),
                pw.SizedBox(height: 20),

                // Payment Details
                _buildPaymentDetails(paymentMethod, total),
                pw.SizedBox(height: 20),

                // Thank You Note
                _buildThankYouNote(),
              ],
            ),
          );
        },
      ),
    );

    await _showInvoiceOptions(pdf, invoiceNumber);
  }

  static pw.Widget _buildCompanyHeader() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'COMPANY NAME',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue,
              ),
            ),
            pw.SizedBox(height: 5),
            pw.Text(
              '123 Business Street, City, State 12345',
              style: pw.TextStyle(fontSize: 10),
            ),
            pw.Text(
              'Phone: +92 XXX XXXXXXX | Email: info@company.com',
              style: pw.TextStyle(fontSize: 10),
            ),
            pw.Text(
              'GST No: 1234567890 | PAN No: ABCDE1234F',
              style: pw.TextStyle(fontSize: 10),
            ),
          ],
        ),
        pw.Container(
          width: 80,
          height: 80,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey),
            borderRadius: pw.BorderRadius.circular(5),
          ),
          child: pw.Center(
            child: pw.Text(
              'LOGO',
              style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildInvoiceTitle(String invoiceNumber, DateTime date) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 10),
      child: pw.Column(
        children: [
          pw.Text(
            'TAX INVOICE',
            style: pw.TextStyle(
              fontSize: 28,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Invoice #: $invoiceNumber',
            style: pw.TextStyle(fontSize: 14),
          ),
          pw.Text(
            'Date: ${_formatDate(date)}',
            style: pw.TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildCustomerDetails(String name, String phone) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Customer Details:',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
          ),
          pw.SizedBox(height: 5),
          pw.Text('Name: $name', style: pw.TextStyle(fontSize: 11)),
          pw.Text(
            'Phone: ${phone.isEmpty ? 'N/A' : phone}',
            style: pw.TextStyle(fontSize: 11),
          ),
          pw.Text(
            'Email: customer@email.com',
            style: pw.TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildItemsTable(Map<Product, int> cart) {
    // Convert cart to list for easier handling
    final cartItems = cart.entries.toList();

    print('Building items table with ${cartItems.length} items');

    if (cartItems.isEmpty) {
      return pw.Container(
        padding: const pw.EdgeInsets.all(20),
        child: pw.Text(
          'No items in cart',
          style: pw.TextStyle(fontSize: 12, fontStyle: pw.FontStyle.italic),
        ),
      );
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Table Header
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          decoration: pw.BoxDecoration(
            color: PdfColors.blue,
            borderRadius: pw.BorderRadius.only(
              topLeft: pw.Radius.circular(5),
              topRight: pw.Radius.circular(5),
            ),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                flex: 1,
                child: pw.Text(
                  '#',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Expanded(
                flex: 4,
                child: pw.Text(
                  'Description',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.Expanded(
                flex: 1,
                child: pw.Text(
                  'Qty',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Text(
                  'Price (Rs)',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  textAlign: pw.TextAlign.right,
                ),
              ),
              pw.Expanded(
                flex: 2,
                child: pw.Text(
                  'Total (Rs)',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          ),
        ),

        // Table Rows
        ...List.generate(cartItems.length, (index) {
          final entry = cartItems[index];
          final product = entry.key;
          final quantity = entry.value;
          final itemTotal = product.price * quantity;

          print(
            'Row ${index + 1}: ${product.name}, Qty: $quantity, Total: $itemTotal',
          );

          return pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border(
                left: pw.BorderSide(color: PdfColors.grey),
                right: pw.BorderSide(color: PdfColors.grey),
                bottom: pw.BorderSide(color: PdfColors.grey),
              ),
            ),
            child: pw.Row(
              children: [
                pw.Expanded(flex: 1, child: pw.Text('${index + 1}')),
                pw.Expanded(flex: 4, child: pw.Text(product.name)),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text(
                    quantity.toString(),
                    textAlign: pw.TextAlign.center,
                  ),
                ),
                pw.Expanded(
                  flex: 2,
                  child: pw.Text(
                    product.price.toStringAsFixed(2),
                    textAlign: pw.TextAlign.right,
                  ),
                ),
                pw.Expanded(
                  flex: 2,
                  child: pw.Text(
                    itemTotal.toStringAsFixed(2),
                    textAlign: pw.TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  static pw.Widget _buildTotals(double subtotal, double tax, double total) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Container(
                width: 150,
                child: pw.Text('Subtotal:', textAlign: pw.TextAlign.right),
              ),
              pw.Container(
                width: 100,
                child: pw.Text(
                  'Rs ${subtotal.toStringAsFixed(2)}',
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Container(
                width: 150,
                child: pw.Text('CGST (2.5%):', textAlign: pw.TextAlign.right),
              ),
              pw.Container(
                width: 100,
                child: pw.Text(
                  'Rs ${(subtotal * 0.025).toStringAsFixed(2)}',
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          ),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Container(
                width: 150,
                child: pw.Text('SGST (2.5%):', textAlign: pw.TextAlign.right),
              ),
              pw.Container(
                width: 100,
                child: pw.Text(
                  'Rs ${(subtotal * 0.025).toStringAsFixed(2)}',
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 5),
          pw.Divider(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Container(
                width: 150,
                child: pw.Text(
                  'TOTAL:',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 14,
                  ),
                  textAlign: pw.TextAlign.right,
                ),
              ),
              pw.Container(
                width: 100,
                child: pw.Text(
                  'Rs ${total.toStringAsFixed(2)}',
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    fontSize: 14,
                  ),
                  textAlign: pw.TextAlign.right,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPaymentDetails(String paymentMethod, double amount) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            'Payment Information',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Payment Method: $paymentMethod'),
              pw.Text('Amount Paid: Rs ${amount.toStringAsFixed(2)}'),
              pw.Text('Payment Status: Paid'),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildThankYouNote() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      child: pw.Column(
        children: [
          pw.Divider(),
          pw.SizedBox(height: 10),
          pw.Text(
            'Thank you for your business!',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            'This is a computer generated invoice and does not require physical signature.',
            style: pw.TextStyle(fontSize: 9, fontStyle: pw.FontStyle.italic),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            'For any queries, please contact us at support@company.com',
            style: pw.TextStyle(fontSize: 9),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }

  static Future<void> _showInvoiceOptions(
    pw.Document pdf,
    String invoiceNumber,
  ) async {
    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt, size: 48, color: Color(0xFF2E7D32)),
              const SizedBox(height: 16),
              const Text(
                'Invoice Generated Successfully!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              Text(
                'Invoice #: $invoiceNumber',
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () async {
                  Get.back();
                  await _printViaSystem(pdf, invoiceNumber);
                },
                icon: const Icon(Icons.print),
                label: const Text('Print Invoice'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () async {
                  Get.back();
                  final dir = await getTemporaryDirectory();
                  final path = '${dir.path}/Invoice_$invoiceNumber.pdf';
                  await File(path).writeAsBytes(await pdf.save());
                  await Share.shareXFiles([
                    XFile(path),
                  ], text: 'Please find attached invoice #$invoiceNumber');
                },
                icon: const Icon(Icons.share),
                label: const Text('Share Invoice'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2E7D32),
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _printViaSystem(
    pw.Document pdf,
    String invoiceNumber,
  ) async {
    try {
      // This opens the system print dialog
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'invoice_$invoiceNumber.pdf',
      );
      Get.snackbar(
        'Success',
        'Print job sent to printer',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.shade100,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to print: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
      );
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
