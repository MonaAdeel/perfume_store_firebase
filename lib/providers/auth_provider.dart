import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  String? _token;
  String? _userId;
  DateTime? _expiryDate;

  bool get isAuth {
    return token != null;
  }

  String? get token {
    if (_expiryDate != null &&
        _expiryDate!.isAfter(DateTime.now()) &&
        _token != null) {
      return _token;
    }
    return null;
  }

  String? get userId {
    return _userId;
  }

  // 🔐 تم تحديث هذا السطر بمفتاح الـ API الحقيقي والصحيح 100% لمشروع العطور الخاص بكِ 🎉
  final String _apiKey = "AIzaSyBaGew45r_ItHpfuk6l_USBPdlT7L_TzNs";

  // 📝 1. دالة إنشاء حساب جديد (Sign Up)
  Future<void> signUp(String email, String password) async {
    final url = Uri.parse(
        'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$_apiKey');
    try {
      final response = await http.post(
        url,
        body: json.encode({
          'email': email.trim(), // لمنع الفراغات الزائدة أثناء الكتابة
          'password': password,
          'returnSecureToken': true,
        }),
      );

      // رادارات الطباعة للتأكد من نجاح العملية في الـ Terminal
      print("🔍 [Firebase SignUp Response Status]: ${response.statusCode}");
      print("📝 [Firebase SignUp Response Body]: ${response.body}");

      final responseData = json.decode(response.body);
      if (responseData['error'] != null) {
        throw Exception(responseData['error']['message']);
      }

      _token = responseData['idToken'];
      _userId = responseData['localId'];
      _expiryDate = DateTime.now()
          .add(Duration(seconds: int.parse(responseData['expiresIn'])));

      // حفظ الجلسة محلياً على الجهاز للتذكر التلقائي
      final prefs = await SharedPreferences.getInstance();
      final userData = json.encode({
        'token': _token,
        'userId': _userId,
        'expiryDate': _expiryDate!.toIso8601String(),
      });
      prefs.setString('userData', userData);

      notifyListeners();
    } catch (error) {
      print("🚨 [Firebase SignUp Catch Error]: $error");
      rethrow;
    }
  }

  // 🔑 2. دالة تسجيل الدخول (Sign In)
  Future<void> login(String email, String password) async {
    final url = Uri.parse(
        'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$_apiKey');
    try {
      final response = await http.post(
        url,
        body: json.encode({
          'email': email.trim(),
          'password': password,
          'returnSecureToken': true,
        }),
      );

      print("🔍 [Firebase Login Response Status]: ${response.statusCode}");
      print("📝 [Firebase Login Response Body]: ${response.body}");

      final responseData = json.decode(response.body);
      if (responseData['error'] != null) {
        throw Exception(responseData['error']['message']);
      }

      _token = responseData['idToken'];
      _userId = responseData['localId'];
      _expiryDate = DateTime.now()
          .add(Duration(seconds: int.parse(responseData['expiresIn'])));

      final prefs = await SharedPreferences.getInstance();
      final userData = json.encode({
        'token': _token,
        'userId': _userId,
        'expiryDate': _expiryDate!.toIso8601String(),
      });
      prefs.setString('userData', userData);

      notifyListeners();
    } catch (error) {
      print("🚨 [Firebase Login Catch Error]: $error");
      rethrow;
    }
  }

  // 🔄 3. دالة قراءة الجلسة المحفوظة تلقائياً عند فتح التطبيق مرة أخرى
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('userData')) {
      return false;
    }
    final extractedUserData =
        json.decode(prefs.getString('userData')!) as Map<String, dynamic>;
    final expiryDate = DateTime.parse(extractedUserData['expiryDate']!);

    if (expiryDate.isBefore(DateTime.now())) {
      return false;
    }
    _token = extractedUserData['token'];
    _userId = extractedUserData['userId'];
    _expiryDate = expiryDate;
    notifyListeners();
    return true;
  }

  // 🚪 4. دالة تسجيل الخروج من الجلسة (Sign Out)
  Future<void> logout() async {
    _token = null;
    _userId = null;
    _expiryDate = null;

    final prefs = await SharedPreferences.getInstance();
    prefs.remove('userData');

    notifyListeners();
  }
}
