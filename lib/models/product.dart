class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String category;

  bool isFavorite;
  int quantity;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
    this.isFavorite = false,
    this.quantity = 0,
  });

  // 1. تحويل الـ JSON القادم من Firebase إلى كائن Product
  // التعديل هنا: الـ id سيتم تمريره بشكل منفصل لأن Firebase يعيد الـ id كمفتاح (Key) للماب
  factory Product.fromJson(Map<String, dynamic> json, String prodId) {
    return Product(
      id: prodId,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      image: json['image'] ?? '',
      category: (json['category'] ?? '').toString().toUpperCase(),
      isFavorite: json['isFavorite'] ?? false,
      quantity: json['quantity'] ?? 0,
    );
  }

  // 2. تحويل الكائن إلى Map لغرض رفعه إلى Firebase أو حفظه في الكاش
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'image': image,
      'category': category,
      'isFavorite': isFavorite,
      'quantity': quantity,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? image,
    String? category,
    bool? isFavorite,
    int? quantity,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      image: image ?? this.image,
      category: category ?? this.category,
      isFavorite: isFavorite ?? this.isFavorite,
      quantity: quantity ?? this.quantity,
    );
  }
}
