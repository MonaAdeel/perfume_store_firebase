import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  bool _isLoading = false;
  bool _isOnline = true;
  final Connectivity _connectivity = Connectivity();

  List<Product> get products => [..._products];
  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline;

  // 🛒 قائمة السلة: تعيد فقط المنتجات التي كميتها أكبر من 0
  List<Product> get cart => _products.where((p) => p.quantity > 0).toList();

  // ❤️ قائمة المفضلة
  List<Product> get favorites => _products.where((p) => p.isFavorite).toList();

  // 🔍 تصفية المنتجات حسب التصنيف
  List<Product> getByCategory(String category) {
    if (category == "الكل") return products;
    return _products.where((p) => p.category == category).toList();
  }

  ProductProvider() {
    _checkInitialConnectivity();

    // 🛠️ الاستماع لتغيرات الشبكة كقائمة List<ConnectivityResult> لتوافق الإصدارات الجديدة
    _connectivity.onConnectivityChanged
        .listen((List<ConnectivityResult> results) {
      _isOnline = !results.contains(ConnectivityResult.none);
      print("🌐 [Network Change] Is Device Online?: $_isOnline");
      notifyListeners();
    });
  }

  Future<void> _checkInitialConnectivity() async {
    var results = await _connectivity.checkConnectivity();
    _isOnline = !results.contains(ConnectivityResult.none);
    print("🌐 [Initial Network Check] Is Device Online?: $_isOnline");
    notifyListeners();
  }

  // 🔄 دالة جلب البيانات من الـ Firebase مع دعم الـ Offline Cache
  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    // رابط قاعدة البيانات الحية الخاصة بكِ
    final url = Uri.parse(
        'https://perfumestore-7dc7f-default-rtdb.firebaseio.com/products.json');

    if (_isOnline) {
      print("🚀 [Firebase Fetch] Attempting to fetch online products...");
      try {
        final response = await http.get(url);

        print("🔍 [Firebase Fetch] Status Code: ${response.statusCode}");

        if (response.statusCode == 200) {
          if (response.body == 'null') {
            print("⚠️ [Firebase Fetch] Database is completely empty ('null').");
            _products = [];
            _isLoading = false;
            notifyListeners();
            return;
          }

          print("📝 [Firebase Fetch] Data received successfully!");
          final Map<String, dynamic> extractedData = json.decode(response.body);
          final List<Product> loadedProducts = [];

          extractedData.forEach((prodId, prodData) {
            loadedProducts.add(Product.fromJson(prodData, prodId));
          });

          _products = loadedProducts;
          print(
              "📦 [Firebase Fetch] Total products loaded into memory: ${_products.length}");

          // حفظ البيانات في الكاش المحلي للأوفلاين
          await prefs.setString('cached_products', response.body);
          print("💾 [Cache] Products cached locally for offline mode.");
        } else {
          print(
              "🚨 [Firebase Fetch Failed] Server responded with error status: ${response.statusCode}");
        }
      } catch (e) {
        print("🚨 [Firebase Fetch Catch Error]: $e");
      }
    } else {
      print(
          "📴 [Offline Mode] Device is offline. Loading products from local cache...");
      String? cachedData = prefs.getString('cached_products');
      if (cachedData != null && cachedData != 'null') {
        final Map<String, dynamic> extractedData = json.decode(cachedData);
        final List<Product> loadedProducts = [];

        extractedData.forEach((prodId, prodData) {
          loadedProducts.add(Product.fromJson(prodData, prodId));
        });

        _products = loadedProducts;
        print(
            "📦 [Offline Cache Load] Total products loaded from cache: ${_products.length}");
      } else {
        print(
            "⚠️ [Offline Cache Load] No cached products found on device storage.");
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // ❤️ إضافة أو إزالة من المفضلة (مجمّدة في الأوفلاين)
  void toggleFavorite(String productId, BuildContext context) {
    if (!_isOnline) {
      _showOfflineSnackbar(context);
      return;
    }

    final index = _products.indexWhere((p) => p.id == productId);
    if (index >= 0) {
      _products[index].isFavorite = !_products[index].isFavorite;
      print(
          "❤️ [Product Favorite] Toggled for product ID: $productId. New Status: ${_products[index].isFavorite}");
      notifyListeners();
    }
  }

  // 🛒 إضافة منتج إلى السلة (مجمّدة في الأوفلاين)
  void addToCart(Product product, BuildContext context) {
    if (!_isOnline) {
      _showOfflineSnackbar(context);
      return;
    }

    final index = _products.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      _products[index].quantity++;
      print(
          "🛒 [Cart Add] Product: ${product.name}, New Quantity: ${_products[index].quantity}");
      notifyListeners();
    }
  }

  // ❌ حذف منتج تماماً من السلة (مجمّدة في الأوفلاين)
  void removeFromCart(String productId, BuildContext context) {
    if (!_isOnline) {
      _showOfflineSnackbar(context);
      return;
    }

    final index = _products.indexWhere((p) => p.id == productId);
    if (index >= 0) {
      _products[index].quantity = 0;
      print(
          "❌ [Cart Remove] Product ID: $productId removed completely from cart.");
      notifyListeners();
    }
  }

  // ➕ زيادة كمية منتج داخل السلة (مجمّدة في الأوفلاين)
  void increaseQuantity(String productId, BuildContext context) {
    if (!_isOnline) {
      _showOfflineSnackbar(context);
      return;
    }

    final index = _products.indexWhere((p) => p.id == productId);
    if (index >= 0) {
      _products[index].quantity++;
      print(
          "➕ [Cart Increase] Product ID: $productId, New Quantity: ${_products[index].quantity}");
      notifyListeners();
    }
  }

  // ➖ تقليل كمية منتج داخل السلة (مجمّدة في الأوفلاين)
  void decreaseQuantity(String productId, BuildContext context) {
    if (!_isOnline) {
      _showOfflineSnackbar(context);
      return;
    }

    final index = _products.indexWhere((p) => p.id == productId);
    if (index >= 0 && _products[index].quantity > 1) {
      _products[index].quantity--;
      print(
          "➖ [Cart Decrease] Product ID: $productId, New Quantity: ${_products[index].quantity}");
      notifyListeners();
    } else if (index >= 0 && _products[index].quantity == 1) {
      removeFromCart(productId, context);
    }
  }

  // 💰 حساب إجمالي سعر السلة
  double get totalPrice {
    double total = 0.0;
    for (var item in cart) {
      total += item.price * item.quantity;
    }
    return total;
  }

  // 🧹 تفريغ السلة بالكامل عند تأكيد الشراء (مجمّدة في الأوفلاين)
  void clearCart(BuildContext context) {
    if (!_isOnline) {
      _showOfflineSnackbar(context);
      return;
    }

    for (var item in _products) {
      item.quantity = 0;
    }
    print("🧹 [Cart Clear] Cart has been entirely emptied.");
    notifyListeners();
  }

  // 🔢 عدد المنتجات الكلي في السلة
  int get cartCount {
    int count = 0;
    for (var item in cart) {
      count += item.quantity;
    }
    return count;
  }

  // رسالة تحذيرية تمنع العمليات عند انقطاع الإنترنت
  void _showOfflineSnackbar(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'أنت في وضع الأوفلاين! لا يمكنك إجراء تعديلات أو عمليات شراء حالياً ⚠️'),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  // ➕ دالة إضافة منتج جديد ورفعه إلى Firebase باستخدام POST
  Future<void> addProduct(Product product) async {
    print("🚀 [Firebase AddProduct] Initiating POST request...");
    final url = Uri.parse(
        'https://perfumestore-7dc7f-default-rtdb.firebaseio.com/products.json');

    try {
      final response = await http.post(
        url,
        body: json.encode(product.toJson()),
      );

      print(
          "🔍 [Firebase AddProduct] Response Status Code: ${response.statusCode}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        final String newId = responseData['name'];
        print(
            "✅ [Firebase AddProduct] Product successfully created with ID: $newId");

        final newProduct = product.copyWith(id: newId);
        _products.add(newProduct);
        notifyListeners();
      } else {
        print(
            "🚨 [Firebase AddProduct Failed] Response Body: ${response.body}");
        throw Exception("Failed to add product");
      }
    } catch (e) {
      print("🚨 [Firebase AddProduct Catch Error]: $e");
      rethrow;
    }
  }
}
