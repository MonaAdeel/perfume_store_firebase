import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/product_provider.dart';
import '../providers/auth_provider.dart'; // تم إضافة استيراد الـ AuthProvider هنا

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // جلب بيانات المستخدم من الـ UserProvider
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;

    // جلب البيانات الإحصائية للمنتجات ديناميكياً من الـ ProductProvider لملء الواجهة
    final productProvider = Provider.of<ProductProvider>(context);
    final totalFavorites = productProvider.favorites.length;
    final totalCartItems = productProvider.cart.length;

    return Scaffold(
      backgroundColor:
          const Color(0xFF0F172A), // الخلفية الفخمة الموحدة للتطبيق بالكامل
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 50),

              // 1. الصورة الشخصية (الأفتار) بإطار ذهبي ملكي
              const CircleAvatar(
                radius: 70,
                backgroundColor: Color(0xFFD4AF37), // ذهبي ملكي
                child: CircleAvatar(
                  radius: 66,
                  backgroundColor: Color(0xFF1E293B),
                  // عند توفر الصورة المحلية يمكنكِ تفعيل الـ AssetImage
                  // backgroundImage: AssetImage('assets/images/profile_avatar.jpg'),
                  child: Icon(Icons.person, size: 70, color: Color(0xFFD4AF37)),
                ),
              ),
              const SizedBox(height: 25),

              // 2. اسم المستخدم الديناميكي
              Text(
                user?.name ??
                    "Perfume Connoisseur", // اسم افتراضي فخم إذا لم يسجل دخول بعد
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),

              // 3. البريد الإلكتروني الافتراضي أو الديناميكي للمستخدم
              Text(
                user?.email ?? "info@perfumeadel.com",
                style: const TextStyle(
                  color: Color(0xFFD4AF37), // ذهبي ملكي متناسق مع الهوية
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 40),

              // 4. قائمة الخيارات الإحصائية المرتبطة بحالة التطبيق الفعلية لقراءة العدادات
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    // العداد الديناميكي للمنتجات المفضلة الحالية
                    _buildProfileItem(
                      icon: Icons.favorite_border,
                      title: "My Favorite Scents",
                      trailing: "$totalFavorites Scents",
                    ),
                    const Divider(color: Colors.grey, height: 1),

                    // العداد الديناميكي للعناصر الفريدة داخل حقيبة المشتريات
                    _buildProfileItem(
                      icon: Icons.shopping_bag_outlined,
                      title: "My Fragrance Bag",
                      trailing: "$totalCartItems Items",
                    ),
                    const Divider(color: Colors.grey, height: 1),

                    // نقاط تجريبية مخصصة لمتجر العطور
                    _buildProfileItem(
                      icon: Icons.monetization_on_outlined,
                      title: "Total Perfume Points",
                      trailing: "250 Points",
                    ),
                    const Divider(color: Colors.grey, height: 1),

                    // 🚪 زر تسجيل الخروج من الجلسة (اللمسة الذكية المضافة لطلب الدكتور)
                    ListTile(
                      leading: const Icon(Icons.exit_to_app,
                          color: Colors.redAccent, size: 26),
                      title: const Text(
                        "Sign Out of Session",
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios,
                          color: Colors.redAccent, size: 14),
                      onTap: () {
                        // استدعاء دالة تسجيل الخروج من الجلسة التي تمسح الكاش فقط
                        Provider.of<AuthProvider>(context, listen: false)
                            .logout();
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  // ودجت مساعد لبناء عناصر القائمة بشكل أنيق ومنظم
  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required String trailing,
  }) {
    return ListTile(
      leading:
          Icon(icon, color: const Color(0xFFD4AF37), size: 26), // أيقونة ذهبية
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            trailing,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
        ],
      ),
    );
  }
}
