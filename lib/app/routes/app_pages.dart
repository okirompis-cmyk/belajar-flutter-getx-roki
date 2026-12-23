import 'package:get/get.dart';

import '../../modules/entry_pages.dart';
import '../../modules/finance_page.dart';
import '../../modules/inventory_page.dart';
import '../../modules/kasir_pages.dart';
import '../../modules/reports_page.dart';
import '../bindings/initial_binding.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = Routes.splash;
  static final routes = <GetPage>[
    GetPage(
      name: Routes.splash,
      page: () => const SplashPage(),
      binding: InitialBinding(),
    ),
    GetPage(name: Routes.login, page: () => const LoginPage()),
    GetPage(
      name: Routes.forgotPassword,
      page: () => const ForgotPasswordPage(),
    ),
    GetPage(name: Routes.register, page: () => const RegisterPage()),
    GetPage(name: Routes.shell, page: () => const ShellPage()),
    GetPage(name: Routes.categories, page: () => const CategoriesPage()),
    GetPage(name: Routes.inventory, page: () => const InventoryPage()),
    GetPage(name: Routes.finance, page: () => const FinancePage()),
    GetPage(name: Routes.reports, page: () => const ReportsPage()),
  ];
}
