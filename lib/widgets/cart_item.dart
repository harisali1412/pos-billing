import 'package:flutter/material.dart';
import '../models/product.dart';
import '../controllers/pos_controller.dart';

class CartItem extends StatelessWidget {
  final Product product;
  final int quantity;
  final PosController controller;

  const CartItem({
    super.key,
    required this.product,
    required this.quantity,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getProductIcon(product.name),
              size: 28,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "Rs ${product.price}",
                  style: TextStyle(
                    fontSize: 13,
                    color: const Color(0xFF2E7D32),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_rounded, size: 18),
                  onPressed: () =>
                      controller.updateQuantity(product, quantity - 1),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                Container(
                  width: 32,
                  alignment: Alignment.center,
                  child: Text(
                    quantity.toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_rounded, size: 18),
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