import 'package:flutter/material.dart';
import '../models/product.dart';
import '../controllers/pos_controller.dart';

class CompactCartItem extends StatelessWidget {
  final Product product;
  final int quantity;
  final PosController controller;

  const CompactCartItem({
    super.key,
    required this.product,
    required this.quantity,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getProductIcon(product.name),
              size: 20,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "Rs ${product.price}",
                  style: TextStyle(
                    fontSize: 10,
                    color: const Color(0xFF2E7D32),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_rounded, size: 14),
                  onPressed: () =>
                      controller.updateQuantity(product, quantity - 1),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                Container(
                  width: 24,
                  alignment: Alignment.center,
                  child: Text(
                    quantity.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_rounded, size: 14),
                  onPressed: () =>
                      controller.updateQuantity(product, quantity + 1),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getProductIcon(String productName) {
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