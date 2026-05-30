import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// استيراد الـ Providers
import 'providers/product_provider.dart';
import 'providers/user_provider.dart';
import 'providers/auth_provider.dart'; // تم إضافة استيراد الـ AuthProvider الجديد هنا

// استيراد الشاشات
import 'screens/home_screen.dart';
import 'screens/auth_screen.dart'; // تم إضافة استيراد شاشة تسجيل الدخول الجديدة هنا

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // إعداد الـ MultiProvider لدعم نظام المنتجات، المستخدم، ونظام التحقق معاً
    return MultiProvider(
      providers: [
        // المزود المسؤول عن الجلسات وتسجيل الدخول/الخروج عبر الفايربيس
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // المزود الرئيسي المحدث لإدارة الكاش، الـ API، وحالة الإنترنت
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        // مزود المستخدم لإدارة الحساب الشخصي
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: Consumer<AuthProvider>(
        // استخدام Consumer لمراقبة حالة تسجيل الدخول تلقائياً
        builder: (ctx, auth, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          title: "Perfume Store",

          theme: ThemeData(
            useMaterial3: true,
            // الخلفية العامة للتطبيق (أسود مزرق فخم متناسق مع كل الواجهات)
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            primaryColor: const Color(
                0xFFD4AF37), // اللون الذهبي الملكي الموحد للرموز والأزرار

            // تنسيق الهيدر العلوي (AppBar) لكامل التطبيق
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0F172A),
              elevation: 0,
              centerTitle: true,
              titleTextStyle: TextStyle(
                  color: Color(0xFFD4AF37), // نصوص ذهبية ملكية
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5),
              iconTheme: IconThemeData(color: Color(0xFFD4AF37)),
            ),

            // تنسيق الأزرار الثابت الافتراضي
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37), // أزرار ذهبية متناسقة
                foregroundColor:
                    const Color(0xFF0F172A), // نصوص سوداء مزرقة لتباين ممتاز
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            // تنسيق النصوص الافتراضي في الثيم لتناسب الخلفية الداكنة
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.white), // نصوص بيضاء واضحة
            ),
          ),

          // الفحص الذكي والآمن للجلسة (ميزة الدكتور):
          // إذا كان المستخدم مسجلاً دخوله تفتح له الشاشة الرئيسية فوراً،
          // وإذا سجل خروجاً أو انتهت جلسته تعيده تلقائياً لشاشة تسجيل الدخول
          home: auth.isAuth
              ? const HomeScreen()
              : FutureBuilder(
                  future: auth.tryAutoLogin(),
                  builder: (ctx, authResultSnapshot) =>
                      authResultSnapshot.connectionState ==
                              ConnectionState.waiting
                          ? const Scaffold(
                              body: Center(
                                child: CircularProgressIndicator(
                                    color: Color(0xFFD4AF37)),
                              ),
                            )
                          : const AuthScreen(),
                ),
        ),
      ),
    );
  }
}
