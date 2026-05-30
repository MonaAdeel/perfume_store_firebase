import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
// استخدام الاسم المستعار "custom" لتمييز كرت المنتج الخاص بكِ ومنع التعارض
import '../widgets/product_card.dart' as custom;

class CategoryScreen extends StatelessWidget {
  final String categoryName;

  const CategoryScreen({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);

    // جلب المنتجات المفلترة بحسب التصنيف المختار ديناميكياً من الـ API
    final products = provider.getByCategory(categoryName);

    return Scaffold(
      backgroundColor:
          const Color(0xFF0F172A), // الخلفية الفخمة الموحدة للتطبيق
      appBar: AppBar(
        title: Text("$categoryName COLLECTION"), // عنوان التصنيف بالكامل
        centerTitle: true,
        // عرض شريط التنبيه الفرعي للأوفلاين داخل هذه الشاشة أيضاً لضمان حظر التعديل
        bottom: !provider.isOnline
            ? PreferredSize(
                preferredSize: const Size.fromHeight(24),
                child: Container(
                  color: Colors.redAccent,
                  width: double.infinity,
                  alignment: Alignment.center,
                  child: const Text(
                    'وضع الأوفلاين - التعديل والمفضلة معطلة حالياً ⚠️',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              )
            : null,
      ),
      body: products.isEmpty
          ? const Center(
              child: Text(
                "No products found in this category yet.",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(15),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio:
                    0.7, // تم ضبط النسبة لتتناسب مع أبعاد الكروت الجديدة ومنع الـ Overflow
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                // استدعاء الكارد وتمريره بشكل صحيح
                return custom.ProductCard(product: products[index]);
              },
            ),
    );
  }
}
