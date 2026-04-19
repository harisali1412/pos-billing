import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class InvoiceQR extends StatelessWidget {
  final String data;

  const InvoiceQR({required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Invoice QR")),

      body: Center(
        child: QrImageView(
          data: data,
          size: 200,
        ),
      ),
    );
  }
}