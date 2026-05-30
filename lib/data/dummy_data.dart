import '../models/product.dart';

// 🧺 هذه البيانات تظل كمخزون احتياطي أو أولي، والاعتماد الأساسي أصبح على جلب الـ API
final List<Product> dummyProducts = [
  Product(
    id: 'p1',
    name: 'Dior Sauvage',
    description:
        'A powerful and fresh fragrance, blending bergamot and Sichuan pepper.',
    price: 120.0,
    image:
        'https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL150_.jpg', // روابط تجريبية متوافقة مع الـ Network
    category: 'MEN',
  ),
  Product(
    id: 'p2',
    name: 'Chanel No.5',
    description:
        'A classic and luxurious feminine fragrance, a symbol of timeless beauty.',
    price: 150.0,
    image: 'https://fakestoreapi.com/img/71pWzhdJNwL._AC_UL640_QL65_ML3_.jpg',
    category: 'WOMEN',
  ),
];
