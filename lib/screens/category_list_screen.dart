import 'package:flutter/material.dart';
import 'category_screen.dart';

class CategoryListScreen extends StatelessWidget {
  const CategoryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 🎨 قائمة التصنيفات المحدثة لتطابق البيانات القادمة من الـ API الذكي
    final List<Map<String, String>> categories = [
      {
        "title": "MEN'S CLOTHING",
        "image": "images/men.jpg", // تظل تقرأ من مجلد الـ assets الخاص بكِ
      },
      {
        "title": "WOMEN'S CLOTHING",
        "image": "images/women.jpg",
      },
      {
        "title": "JEWELRY",
        "image": "images/girls.jpg",
      },
      {
        "title": "ELECTRONICS",
        "image": "images/kids.jpg",
      },
    ];

    return Scaffold(
      backgroundColor: const Color(
          0xFF0F172A), // تم توحيد الخلفية الفخمة المتناسقة مع كامل التطبيق
      appBar: AppBar(
        title: const Text(
          "CATEGORIES",
          style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: GridView.builder(
          itemCount: categories.length,
          // 🛠 تظبيط عناصر الشبكة: عنصرين في كل صف
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            childAspectRatio: 1, // مربعات متساوية تماماً لمنع الـ Overflow
          ),
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoryScreen(
                      categoryName: categories[index]['title']!,
                    ),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  image: DecorationImage(
                    image: AssetImage(categories[index]['image']!),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.black
                          .withOpacity(0.4), // تغميق الخلفية لإبراز النص الأبيض
                      BlendMode.darken,
                    ),
                  ),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      categories[index]['title']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        shadows: [
                          Shadow(
                              color: Colors.black,
                              blurRadius: 10,
                              offset: Offset(2, 2))
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
