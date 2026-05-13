import 'package:flutter/material.dart';

import '../models/product.dart';

class CartItemTile extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const CartItemTile({
    super.key,
    required this.product,
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    final subtotal = product.price * quantity;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                product.image,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 72,
                    height: 72,
                    color: const Color(0xFFF4E6D3),
                    child: const Icon(Icons.coffee, color: Color(0xFF6D4C41)),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2F1B12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rp $subtotal',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4E342E),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CartActionButton(
                  icon: Icons.remove,
                  onTap: onDecrease,
                  color: const Color(0xFF6D4C41),
                ),
                Container(
                  width: 32,
                  alignment: Alignment.center,
                  child: Text(
                    '$quantity',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2F1B12),
                    ),
                  ),
                ),
                _CartActionButton(
                  icon: Icons.add,
                  onTap: onIncrease,
                  color: const Color(0xFF6D4C41),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CartActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  const _CartActionButton({
    required this.icon,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, color: color, size: 19),
        ),
      ),
    );
  }
}
