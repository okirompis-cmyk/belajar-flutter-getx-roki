import 'package:get/get.dart';

import '../../core/services/notification_service.dart';
import '../../data/models/models.dart';
import '../../data/repositories/repositories.dart';

class AppController extends GetxController {
  AppController(
    this.auth,
    this.products,
    this.categories,
    this.transactions,
    this.notifications,
  );
  final AuthRepository auth;
  final ProductRepository products;
  final CategoryRepository categories;
  final TransactionRepository transactions;
  final NotificationService notifications;

  final Rxn<UserModel> currentUser = Rxn<UserModel>();
  final RxList<ProductModel> productList = <ProductModel>[].obs;
  final RxList<CategoryModel> categoryList = <CategoryModel>[].obs;
  final RxList<TransactionModel> transactionList = <TransactionModel>[].obs;
  final _cart = <String, int>{}.obs;
  final _checkingOut = false.obs;
  Future<void> _pendingWrite = Future<void>.value();

  int quantity(String productId) => _cart[productId] ?? 0;
  int get cartItemCount =>
      _cart.values.fold(0, (sum, quantity) => sum + quantity);
  bool get checkingOut => _checkingOut.value;

  bool addToCart(String id) {
    final product = productList.firstWhereOrNull((p) => p.id == id);
    final current = quantity(id);
    if (checkingOut || product == null || current >= product.stock) {
      return false;
    }
    _cart[id] = current + 1;
    return true;
  }

  void removeFromCart(String id, {bool all = false}) {
    if (checkingOut) return;
    final current = quantity(id);
    if (all || current <= 1) {
      _cart.remove(id);
    } else {
      _cart[id] = current - 1;
    }
  }

  Future<T> _write<T>(Future<T> Function() action) {
    final result = _pendingWrite.then((_) => action());
    _pendingWrite = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return result;
  }

  Future<void> saveProduct(ProductModel product) => _write(() async {
    await products.save(product);
    _reloadProducts();
  });

  Future<void> deleteProduct(String id) => _write(() async {
    await products.delete(id);
    _reloadProducts();
  });

  Future<void> adjustStock(String id, int delta) => _write(() async {
    final p = productList.firstWhereOrNull((p) => p.id == id);
    if (p == null || p.stock + delta < 0) return;
    await products.save(
      p.copyWith(stock: p.stock + delta, updatedAt: DateTime.now()),
    );
    _reloadProducts();
  });

  Future<TransactionModel> checkout({
    required double discount,
    required double paid,
    required String method,
    String? saleType,
  }) async {
    if (checkingOut) throw StateError('Pembayaran sedang diproses.');
    final quantities = Map<String, int>.fromEntries(_cart.entries);
    if (quantities.isEmpty) throw StateError('Keranjang masih kosong.');
    _checkingOut.value = true;
    try {
      return await _write(() async {
        final ordered = productList
            .where((p) => quantities.containsKey(p.id))
            .toList();
        if (ordered.length != quantities.length ||
            ordered.any((p) => quantities[p.id]! > p.stock)) {
          throw StateError('Stok berubah. Periksa kembali pesanan.');
        }
        final now = DateTime.now();
        final id = '${now.microsecondsSinceEpoch}';
        final date =
            '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
        final items = [
          for (final p in ordered)
            TransactionItemModel(
              productId: p.id,
              productName: p.name,
              quantity: quantities[p.id]!,
              price: p.salePrice,
              unitCost: p.costPrice,
              category: p.category,
            ),
        ];
        final subtotal = items.fold<double>(
          0,
          (sum, item) => sum + item.subtotal,
        );
        if (!discount.isFinite || discount < 0 || discount > subtotal) {
          throw StateError('Diskon harus antara Rp0 dan subtotal.');
        }
        final total = subtotal - discount;
        if (method == 'Tunai' && (!paid.isFinite || paid < total)) {
          throw StateError('Uang pembayaran kurang atau tidak valid.');
        }
        final sale = TransactionModel(
          id: id,
          invoice: 'INV-$date-${id.substring(8)}',
          createdAt: now,
          cashierName: 'ROKI',
          items: items,
          discount: discount,
          paid: method == 'Tunai' ? paid : total,
          paymentMethod: method,
          saleType: saleType,
        );
        await Future.wait([
          products.saveAll([
            for (final p in productList)
              if (quantities.containsKey(p.id))
                p.copyWith(stock: p.stock - quantities[p.id]!, updatedAt: now)
              else
                p,
          ]),
          transactions.add(sale),
        ]);
        _cart.clear();
        _reloadProducts();
        transactionList.assignAll(transactions.all());
        return sale;
      });
    } finally {
      _checkingOut.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    currentUser.value = auth.currentUser();
    if (categories.all().isEmpty) {
      for (final name in [
        'Makanan',
        'Minuman',
        'Sembako',
        'Perlengkapan rumah',
        'Lainnya',
      ]) {
        categories.save(
          CategoryModel(
            id: '${name.hashCode}${DateTime.now().microsecondsSinceEpoch}',
            name: name,
          ),
        );
      }
    }
    reload();
  }

  void _reloadProducts() {
    final catalog = products.all();
    final stockById = {for (final p in catalog) p.id: p.stock};
    for (final id in _cart.keys.toList()) {
      final stock = stockById[id] ?? 0;
      if (stock == 0) {
        _cart.remove(id);
      } else if (quantity(id) > stock) {
        _cart[id] = stock;
      }
    }
    productList.assignAll(catalog);
  }

  void reloadCategories() => categoryList.assignAll(categories.all());

  void reload() {
    _reloadProducts();
    reloadCategories();
    transactionList.assignAll(transactions.all());
  }

  Future<void> logout() async {
    await _pendingWrite;
    await auth.setCurrentUser(null);
    _cart.clear();
    currentUser.value = null;
  }
}
