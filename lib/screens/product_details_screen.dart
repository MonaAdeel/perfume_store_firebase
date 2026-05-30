import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // نستخدم Consumer هنا لكي تتحدث حالة أيقونة المفضلة فوراً عند الضغط عليها من داخل هذه الشاشة
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor:
              const Color(0xFF0F172A), // الخلفية الفخمة الموحدة للتطبيق
          appBar: AppBar(
            title: Text(product.name,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            centerTitle: true,
            backgroundColor: const Color(0xFF0F172A),
            elevation: 0,
            actions: [
              // ❤️ زر المفضلة العلوي (مجمّد وتلقائي الحماية عند وضع الأوفلاين)
              IconButton(
                icon: Icon(
                  product.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: product.isFavorite ? Colors.red : Colors.grey,
                ),
                onPressed: () {
                  provider.toggleFavorite(product.id, context);
                },
              )
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🖼️ الجزء العلوي: عرض صورة المنتج القادمة ديناميكياً من رابط الـ API
              Container(
                height: 300,
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(30)),
                ),
                child: Center(
                  child: Image.network(
                    product.image,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image,
                          color: Colors.grey, size: 50),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              // 📝 الجزء الأوسط: تفاصيل البيانات (الاسم، السعر، الوصف)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // اسم المنتج
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // تصنيف المنتج
                    Text(
                      product.category,
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 13,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // السعر باللون الذهبي الملكي الموحد للتطبيق
                    Text(
                      "\$${product.price.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Color(0xFFD4AF37),
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // وصف المنتج
                    Text(
                      product.description,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // 🛒 الجزء السفلي: زر الإضافة للسلة السريع (محمي ومجمّد تلقائياً في وضع الأوفلاين)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(
                          0xFFD4AF37), // لون الأزرار الذهبي الموحد في الـ main
                      foregroundColor: const Color(
                          0xFF0F172A), // النص بالأسود المزرق الفخم ليعطي تباين أنيق
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      provider.addToCart(product, context);
                      // إذا كان التطبيق متصلاً بالإنترنت تظهر رسالة نجاح الإضافة مباشرة
                      if (provider.isOnline) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                "تمت إضافة ${product.name} إلى السلة بنجاح! ✨"),
                            backgroundColor: const Color(0xFF0F172A),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      // children: [
                      //   Icon(Icons.add_shopping_cart,
                      //       fontWeight: FontWeight.bold),
                      //   SizedBox(width: 8),
                      //   Text(
                      //     "Add to Cart",
                      //     style: TextStyle(
                      //         fontSize: 18, fontWeight: FontWeight.bold),
                      //   ),
                      // ],
                      children: [
                        // تم حذف الـ fontWeight من هنا لأنها لا تدعم الأيقونات
                        Icon(
                          Icons.add_shopping_cart,
                          size: 22, // أضفت لك حجم مناسب ليتناسق مع حجم النص 18
                        ),
                        SizedBox(width: 8),
                        Text(
                          "Add to Cart",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight
                                .bold, // النص هنا سيبقى عريضاً وجميلاً
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
