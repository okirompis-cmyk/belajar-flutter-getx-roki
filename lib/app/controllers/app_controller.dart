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

  void reload() {
    productList.assignAll(products.all());
    categoryList.assignAll(categories.all());
    transactionList.assignAll(transactions.all());
  }

  Future<void> logout() async {
    await auth.setCurrentUser(null);
    currentUser.value = null;
  }
}
