import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
// استخدام الاسم المستعار "custom" للإشارة بوضوح لملف الكارد الخاص بكِ ومنع تداخل الكلاسات
import '../widgets/product_card.dart' as custom;

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);

    return Scaffold(
      backgroundColor:
          const Color(0xFF0F172A), // خلفية سوداء فخمة موحدة متناسقة مع الهوم
      appBar: AppBar(
        title: const Text("Favorites"),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        // شريط حالة الإنترنت الفرعي لمنع التعديل عند انقطاع الشبكة
        bottom: !provider.isOnline
            ? PreferredSize(
                preferredSize: const Size.fromHeight(24),
                child: Container(
                  color: Colors.redAccent,
                  width: double.infinity,
                  alignment: Alignment.center,
                  child: const Text(
                    'وضع الأوفلاين - لا يمكنك حذف أو تعديل المفضلة حالياً ⚠️',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              )
            : null,
      ),
      body: Consumer<ProductProvider>(
        builder: (context, provider, child) {
          final favorites = provider.favorites;

          // 1. حالة قائمة المفضلة فارغة
          if (favorites.isEmpty) {
            return const Center(
              child: Text(
                "No products in favorites yet ❤️",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            );
          }

          // 2. عرض المنتجات المفضلة في شبكة متناسقة (Grid)
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio:
                  0.7, // نسبة العرض إلى الارتفاع لمنع الـ Overflow وتناسق الكروت
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              // عند الضغط على القلب داخل هذا الكارد، يختفي المنتج فوراً من الشاشة بسبب الـ Consumer
              return custom.ProductCard(product: favorites[index]);
            },
          );
        },
      ),
    );
  }
}
