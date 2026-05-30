import 'package:flutter/material.dart';
import '../models/user.dart'; // تأكدي من وجود مودل User في مشروعكِ

class UserProvider with ChangeNotifier {
  User? _user;

  // 📌 Getter للحصول على بيانات المستخدم الحالي
  User? get user => _user;

  // 📌 فحص هل المستخدم مسجل دخول أم لا
  bool get isLoggedIn => _user != null;

  // 🔐 تسجيل دخول (وهمي للتجربة والتعلم)
  void login(String name, String email) {
    _user = User(
      id: DateTime.now().toString(),
      name: name,
      email: email,
    );
    notifyListeners(); // تحديث كافة الواجهات التي تستمع للمستخدم
  }

  // 🚪 تسجيل خروج وتصفير البيانات
  void logout() {
    _user = null;
    notifyListeners();
  }
}
