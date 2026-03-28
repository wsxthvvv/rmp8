import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prakt8_shop/models/cart_item.dart';
import 'package:prakt8_shop/models/product.dart';

class ShopRepository {
  ShopRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const int kDemoCatalogVersion = 3;

  static const Set<String> _legacyTechProductNames = {
    'Ноутбук',
    'Мышь беспроводная',
    'Клавиатура механическая',
    'Монитор 27"',
  };

  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection('products');

  CollectionReference<Map<String, dynamic>> _cart(String uid) =>
      _db.collection('users').doc(uid).collection('cart');

  DocumentReference<Map<String, dynamic>> get _catalogMeta =>
      _db.collection('_meta').doc('catalog');

  static List<Map<String, dynamic>> _patisserieDemoRows() => [
        {
          'name': 'Торт «Наполеон»',
          'price': 1890,
          'description': 'Слоёное тесто, заварной крем, на заказ 1 кг',
        },
        {
          'name': 'Эклеры (набор 6 шт.)',
          'price': 720,
          'description': 'Заварное тесто, крем патисьер, шоколадная глазурь',
        },
        {
          'name': 'Макаруны (набор 8 шт.)',
          'price': 890,
          'description': 'Миндаль, ганаш малина / фисташка / ваниль',
        },
        {
          'name': 'Чизкейк Нью-Йорк',
          'price': 1650,
          'description': 'Сливочный сыр, песочная основа, ягодный соус',
        },
        {
          'name': 'Круассаны (3 шт.)',
          'price': 390,
          'description': 'Слоёное масло, выпечка на завтрак',
        },
        {
          'name': 'Прага',
          'price': 780,
          'description': 'Бисквит, сгущёнка, какао, порция ~200 г',
        },
      ];

  Stream<List<Product>> watchProducts() {
    return _products.snapshots().map((snap) {
      final list = snap.docs.map(Product.fromDoc).toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  Stream<List<CartItem>> watchCart(String uid) {
    return _cart(uid).snapshots().map(
          (snap) => snap.docs.map(CartItem.fromDoc).toList(),
        );
  }

  Future<void> addToCart(String uid, Product product) async {
    final ref = _cart(uid).doc(product.id);
    final snap = await ref.get();
    if (snap.exists) {
      await ref.update({'quantity': FieldValue.increment(1)});
    } else {
      await ref.set({
        'productId': product.id,
        'name': product.name,
        'price': product.price,
        'quantity': 1,
      });
    }
  }

  Future<void> setQuantity(String uid, String productId, int quantity) async {
    final ref = _cart(uid).doc(productId);
    if (quantity <= 0) {
      await ref.delete();
    } else {
      await ref.update({'quantity': quantity});
    }
  }

  Future<void> removeFromCart(String uid, String productId) {
    return _cart(uid).doc(productId).delete();
  }

  Future<bool> _needsCatalogRefresh() async {
    final snap = await _products.get();
    if (snap.docs.isEmpty) return true;
    for (final d in snap.docs) {
      final name = d.data()['name'] as String? ?? '';
      if (_legacyTechProductNames.contains(name)) return true;
    }
    return false;
  }

  Future<void> ensureDemoCatalogUpToDate() async {
    final meta = await _catalogMeta.get();
    final v = (meta.data()?['version'] as num?)?.toInt() ?? 0;
    final needsRefresh = await _needsCatalogRefresh();
    if (!needsRefresh && v >= kDemoCatalogVersion) return;

    final snapshot = await _products.get();
    final batch = _db.batch();
    for (final d in snapshot.docs) {
      batch.delete(d.reference);
    }
    for (final data in _patisserieDemoRows()) {
      batch.set(_products.doc(), data);
    }
    batch.set(_catalogMeta, {'version': kDemoCatalogVersion});
    await batch.commit();
  }

  Future<void> seedDemoProducts() async {
    final snap = await _products.limit(1).get();
    if (snap.docs.isNotEmpty) return;

    final batch = _db.batch();
    for (final data in _patisserieDemoRows()) {
      batch.set(_products.doc(), data);
    }
    batch.set(_catalogMeta, {'version': kDemoCatalogVersion});
    await batch.commit();
  }
}
