import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';

class CartItem extends StatelessWidget {
  final Product product;

  // 🛠️ تأكيدي أن المٌشيّد يستقبل الـ product بشكل صحيح كمعامل مطلوب
  const CartItem({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // listen: false لأننا لا نريد إعادة بناء الكرت بالكامل هنا بل نكتفي باستدعاء الدوال فقط
    final provider = Provider.of<ProductProvider>(context, listen: false);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListTile(
          // 🖼️ عرض صورة المنتج من رابط الـ API بشكل صحيح
          leading: Image.network(
            product.image,
            width: 50,
            height: 50,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.broken_image,
              color: Colors.grey,
            ),
          ),
          title: Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            "السعر: \$${product.price} × ${product.quantity}",
            style: const TextStyle(color: Colors.grey),
          ),
          // ➕ ➖ أزرار التحكم بالكمية والحذف النهائي في الجهة اليمنى
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // زر إنقاص الكمية ➖
              IconButton(
                icon: const Icon(Icons.remove, color: Colors.orange),
                onPressed: () {
                  provider.decreaseQuantity(product.id, context);
                },
              ),
              // عرض كمية المنتج الحالية
              Text(
                "${product.quantity}",
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              // زر زيادة الكمية ➕
              IconButton(
                icon: const Icon(Icons.add, color: Colors.blue),
                onPressed: () {
                  provider.increaseQuantity(product.id, context);
                },
              ),
              // زر الحذف النهائي من السلة ❌
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  provider.removeFromCart(product.id, context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);
    final cartProducts = provider.cart;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text('Cart'),
        backgroundColor: const Color(0xFF0F172A),
      ),
      body: cartProducts.isEmpty
          ? const Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: cartProducts.length,
                    itemBuilder: (context, index) {
                      return CartItem(product: cartProducts[index]);
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    border: const Border(
                      top: BorderSide(color: Colors.grey, width: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                      Text(
                        '\$${provider.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
