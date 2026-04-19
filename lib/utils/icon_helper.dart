import 'package:flutter/material.dart';

class IconHelper {
  static IconData getProductIcon(String productName) {
    if (productName.toLowerCase().contains('burger')) {
      return Icons.lunch_dining_rounded;
    }
    if (productName.toLowerCase().contains('pizza')) {
      return Icons.local_pizza_rounded;
    }
    if (productName.toLowerCase().contains('drink') ||
        productName.toLowerCase().contains('coke') ||
        productName.toLowerCase().contains('sprite')) {
      return Icons.local_cafe_rounded;
    }
    if (productName.toLowerCase().contains('ice cream') ||
        productName.toLowerCase().contains('brownie')) {
      return Icons.icecream_rounded;
    }
    return Icons.fastfood_rounded;
  }
}