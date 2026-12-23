import 'package:get/get.dart';

import '../../core/services/biometric_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/receipt_generator_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/repositories.dart';
import '../controllers/app_controller.dart';
import '../controllers/printer_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.put(StorageService(), permanent: true);
    Get.put(AuthRepository(storage), permanent: true);
    Get.put(ProductRepository(storage), permanent: true);
    Get.put(CategoryRepository(storage), permanent: true);
    Get.put(TransactionRepository(storage), permanent: true);
    Get.put(NotificationService(), permanent: true);
    Get.put(BiometricService(), permanent: true);
    Get.put(
      PrinterController(storage, const ReceiptGeneratorService()),
      permanent: true,
    );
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
