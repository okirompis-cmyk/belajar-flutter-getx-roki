import 'package:get/get.dart';

import '../../core/services/notification_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/repositories.dart';
import '../controllers/app_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.put(StorageService(), permanent: true);
    Get.put(AuthRepository(storage), permanent: true);
    Get.put(ProductRepository(storage), permanent: true);
    Get.put(CategoryRepository(storage), permanent: true);
    Get.put(TransactionRepository(storage), permanent: true);
    Get.put(NotificationService(), permanent: true);
    Get.put(
      AppController(
        Get.find<AuthRepository>(),
        Get.find<ProductRepository>(),
        Get.find<CategoryRepository>(),
        Get.find<TransactionRepository>(),
        Get.find<NotificationService>(),
      ),
      permanent: true,
    );
  }
}
