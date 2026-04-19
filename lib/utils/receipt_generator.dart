import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import '../models/product.dart';

class ReceiptGenerator {
  static Future<void> generateAndPrintReceipt({
    required Map<Product, int> cart,
    required double subtotal,
    required double tax,
    required double total,
    required String orderNumber,
    required DateTime orderDate,
  }) async {
    // Debug print to verify cart data
    print('========== RECEIPT GENERATION START ==========');
    print('Cart length: ${cart.length}');
    
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Company Header
              _buildHeader(),
              pw.SizedBox(height: 20),
              
              // Invoice Title
              _buildInvoiceTitle(orderNumber, orderDate),
              pw.SizedBox(height: 20),
              
              // Customer & Order Info
              _buildOrderInfo(orderNumber, orderDate),
              pw.SizedBox(height: 20),
              
              // Items Table
              _buildItemsTable(cart),
              pw.SizedBox(height: 20),
              
              // Totals Section
              _buildTotalsSection(subtotal, tax, total),
              pw.SizedBox(height: 20),
              
              // Payment Info
              _buildPaymentInfo(),
              pw.SizedBox(height: 20),
              
              // Footer
              _buildFooter(),
            ],
          );
        },
      ),
    );

    await _showReceiptOptions(pdf, orderNumber);
  }

  static pw.Widget _buildHeader() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'YOUR COMPANY NAME',
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue,
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Text('123 Business Street, City, State 12345',
                  style: pw.TextStyle(fontSize: 10)),
              pw.Text('Phone: +92 XXX XXXXXXX | Email: info@company.com',
                  style: pw.TextStyle(fontSize: 10)),
              pw.Text('GST No: 1234567890 | PAN No: ABCDE1234F',
                  style: pw.TextStyle(fontSize: 10)),
            ],
          ),
          pw.Container(
            width: 100,
            height: 100,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Center(
              child: pw.Text(
                'LOGO',
                style: pw.TextStyle(fontSize: 12, fontStyle: pw.FontStyle.italic),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildInvoiceTitle(String orderNumber, DateTime orderDate) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue.shade(0.05),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            'TAX INVOICE',
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 5),
          pw.Text('Invoice #: $orderNumber',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
          pw.Text('Date: ${_formatDate(orderDate)}',
              style: pw.TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  static pw.Widget _buildOrderInfo(String orderNumber, DateTime orderDate) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Bill To:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 5),
                pw.Text('Customer Name: Walk-in Customer'),
                pw.Text('Address: Customer Address'),
                pw.Text('Phone: Customer Phone'),
                pw.Text('Email: customer@email.com'),
              ],
            ),
          ),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey),
              borderRadius: pw.BorderRadius.circular(5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Invoice Details:',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 5),
                pw.Text('Invoice #: $orderNumber'),
                pw.Text('Invoice Date: ${_formatDate(orderDate)}'),
                pw.Text('Order Type: Retail'),
                pw.Text('Payment Terms: Cash/Card'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildItemsTable(Map<Product, int> cart) {
    return pw.Container(
      child: pw.Column(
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
                  child: pw.Text('SL No.',
                      style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
                ),
                pw.Expanded(
                  flex: 4,
                  child: pw.Text('Description',
                      style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text('Quantity',
                      style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.center),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text('Price (Rs)',
                      style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.right),
                ),
                pw.Expanded(
                  flex: 1,
                  child: pw.Text('Total (Rs)',
                      style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.right),
                ),
              ],
            ),
          ),
          
          // Table Rows
          ...cart.entries.toList().asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final product = item.key;
            final quantity = item.value;
            final itemTotal = product.price * quantity;
            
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
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text('${index + 1}'),
                  ),
                  pw.Expanded(
                    flex: 4,
                    child: pw.Text(product.name),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(quantity.toString(), textAlign: pw.TextAlign.center),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(product.price.toStringAsFixed(2), textAlign: pw.TextAlign.right),
                  ),
                  pw.Expanded(
                    flex: 1,
                    child: pw.Text(itemTotal.toStringAsFixed(2), textAlign: pw.TextAlign.right),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  static pw.Widget _buildTotalsSection(double subtotal, double tax, double total) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                children: [
                  pw.Container(width: 200, child: pw.Text('Subtotal:', textAlign: pw.TextAlign.right)),
                  pw.Container(width: 100, child: pw.Text('Rs ${subtotal.toStringAsFixed(2)}', textAlign: pw.TextAlign.right)),
                ],
              ),
              pw.SizedBox(height: 5),
              pw.Row(
                children: [
                  pw.Container(width: 200, child: pw.Text('CGST (2.5%):', textAlign: pw.TextAlign.right)),
                  pw.Container(width: 100, child: pw.Text('Rs ${(subtotal * 0.025).toStringAsFixed(2)}', textAlign: pw.TextAlign.right)),
                ],
              ),
              pw.Row(
                children: [
                  pw.Container(width: 200, child: pw.Text('SGST (2.5%):', textAlign: pw.TextAlign.right)),
                  pw.Container(width: 100, child: pw.Text('Rs ${(subtotal * 0.025).toStringAsFixed(2)}', textAlign: pw.TextAlign.right)),
                ],
              ),
              pw.SizedBox(height: 5),
              pw.Divider(),
              pw.Row(
                children: [
                  pw.Container(
                    width: 200,
                    child: pw.Text('TOTAL:', 
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
                        textAlign: pw.TextAlign.right),
                  ),
                  pw.Container(
                    width: 100,
                    child: pw.Text('Rs ${total.toStringAsFixed(2)}', 
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
                        textAlign: pw.TextAlign.right),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildPaymentInfo() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        children: [
          pw.Text('Payment Information', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 5),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('Payment Method: Cash / Card'),
              pw.Text('Payment Status: Paid'),
              pw.Text('Transaction ID: ${DateTime.now().millisecondsSinceEpoch}'),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      child: pw.Column(
        children: [
          pw.Divider(),
          pw.SizedBox(height: 10),
          pw.Text(
            'Thank you for your business!',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            'This is a computer generated invoice and does not require physical signature.',
            style: pw.TextStyle(fontSize: 8, fontStyle: pw.FontStyle.italic),
            textAlign: pw.TextAlign.center,
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            'For any queries, please contact us at support@company.com',
            style: pw.TextStyle(fontSize: 8),
            textAlign: pw.TextAlign.center,
          ),
        ],
      ),
    );
  }

  static Future<void> _showReceiptOptions(pw.Document pdf, String orderNumber) async {
    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.receipt_long, size: 48, color: Color(0xFF2E7D32)),
              const SizedBox(height: 16),
              const Text('Invoice Generated Successfully!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Invoice #: $orderNumber',
                  style: const TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 20),
              
              // Print Invoice
              ElevatedButton.icon(
                onPressed: () async {
                  Get.back();
                  await _printInvoice(pdf);
                },
                icon: const Icon(Icons.print),
                label: const Text('Print Invoice'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              
              // Save as PDF
              OutlinedButton.icon(
                onPressed: () async {
                  Get.back();
                  await _saveInvoice(pdf, orderNumber);
                },
                icon: const Icon(Icons.save),
                label: const Text('Save as PDF'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2E7D32),
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              
              // Share Invoice
              OutlinedButton.icon(
                onPressed: () async {
                  Get.back();
                  await _shareInvoice(pdf, orderNumber);
                },
                icon: const Icon(Icons.share),
                label: const Text('Share Invoice'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2E7D32),
                  minimumSize: const Size(double.infinity, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  static Future<void> _printInvoice(pw.Document pdf) async {
    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'invoice.pdf',
      );
      Get.snackbar('Success', 'Invoice sent to printer',
          snackPosition: SnackPosition.TOP, backgroundColor: Colors.green.shade100);
    } catch (e) {
      Get.snackbar('Error', 'Failed to print: $e',
          snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade100);
    }
  }

  static Future<void> _saveInvoice(pw.Document pdf, String orderNumber) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final path = '${dir.path}/Invoice_$orderNumber.pdf';
      await File(path).writeAsBytes(await pdf.save());

      Get.snackbar('Success', 'Invoice saved successfully!',
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.green.shade100,
          mainButton: TextButton(
            onPressed: () => OpenFile.open(path),
            child: const Text('OPEN'),
          ));
    } catch (e) {
      Get.snackbar('Error', 'Failed to save: $e',
          snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade100);
    }
  }

  static Future<void> _shareInvoice(pw.Document pdf, String orderNumber) async {
    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/Invoice_$orderNumber.pdf';
      await File(path).writeAsBytes(await pdf.save());
      await Share.shareXFiles([XFile(path)], 
          text: 'Please find attached invoice #$orderNumber');

      Get.snackbar('Success', 'Invoice shared successfully',
          snackPosition: SnackPosition.TOP, backgroundColor: Colors.green.shade100);
    } catch (e) {
      Get.snackbar('Error', 'Failed to share: $e',
          snackPosition: SnackPosition.TOP, backgroundColor: Colors.red.shade100);
    }
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}