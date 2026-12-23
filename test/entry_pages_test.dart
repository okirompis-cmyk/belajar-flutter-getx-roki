import 'package:belajar_flutter_get/app/controllers/app_controller.dart';
import 'package:belajar_flutter_get/app/routes/app_pages.dart';
import 'package:belajar_flutter_get/app/routes/app_routes.dart';
import 'package:belajar_flutter_get/core/constants/storage_keys.dart';
import 'package:belajar_flutter_get/core/services/biometric_service.dart';
import 'package:belajar_flutter_get/core/services/notification_service.dart';
import 'package:belajar_flutter_get/core/services/storage_service.dart';
import 'package:belajar_flutter_get/data/models/models.dart';
import 'package:belajar_flutter_get/data/repositories/repositories.dart';
import 'package:belajar_flutter_get/modules/entry_pages.dart';
import 'package:belajar_flutter_get/modules/kasir_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('splash, login, biometrik, dan pemulihan akun lokal', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(Get.reset);
    final storage = _MemoryStorage();
    final auth = AuthRepository(storage);
    await auth.register(
      name: 'ROKI',
      email: 'roki@example.com',
      password: 'contoh123',
    );
    Get.put(
      AppController(
        auth,
        ProductRepository(storage),
        CategoryRepository(storage),
        TransactionRepository(storage),
        NotificationService(),
      ),
      permanent: true,
    );
    final biometric =
        Get.put<BiometricService>(_TestBiometricService(), permanent: true)
            as _TestBiometricService;
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: Routes.splash,
        getPages: [
          GetPage(name: Routes.splash, page: () => const SplashPage()),
          GetPage(name: Routes.login, page: () => const LoginPage()),
          AppPages.routes.singleWhere(
            (page) => page.name == Routes.forgotPassword,
          ),
          GetPage(name: Routes.shell, page: () => const SettingsPage()),
        ],
      ),
    );
    expect(find.textContaining('0% •'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1050));
    expect(find.text('50% • Memuat data kasir…'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Selamat Datang Kembali!'), findsOneWidget);

    final submit = find.text('MASUK SEKARANG');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Masukkan email yang valid'), findsOneWidget);
    expect(find.text('Masukkan kata sandi'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.first, 'roki@example.com');
    await tester.enterText(fields.last, 'contoh123');
    final show = find.byTooltip('Tampilkan kata sandi');
    await tester.ensureVisible(show);
    await tester.tap(show);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(fields.last).obscureText, isFalse);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsOneWidget);
    final app = Get.find<AppController>();
    expect(app.auth.currentUser()?.name, 'ROKI');

    Future<void> tapText(String text) async {
      await tester.pumpAndSettle();
      final target = find.text(text);
      if (text == 'Keluar') await tester.scrollUntilVisible(target, 150);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tapText('Masuk dengan biometrik');
    await tester.enterText(find.byType(TextField), 'salah');
    await tapText('Konfirmasi');
    expect(find.text('Kata sandi salah.'), findsOneWidget);
    expect(biometric.attempts, 0);
    await tester.enterText(find.byType(TextField), 'contoh123');
    await tapText('Konfirmasi');
    expect(app.auth.biometricUser()?.name, 'ROKI');

    await tapText('Buat kode pemulihan');
    await tester.enterText(find.byType(TextField), 'contoh123');
    await tapText('Konfirmasi');
    final code = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .data!;
    expect(code, matches(r'^[0-9A-F]{8}(-[0-9A-F]{8}){3}$'));
    await tapText('Tutup');
    await tapText('Keluar');

    biometric.accept = false;
    await tapText('Masuk dengan Sidik Jari');
    expect(app.auth.currentUser(), isNull);
    biometric.accept = true;
    await tapText('Masuk dengan Sidik Jari');
    expect(app.auth.currentUser()?.name, 'ROKI');
    await tapText('Keluar');

    await tapText('Lupa Kata Sandi?');
    final recoveryFields = find.byType(TextField);
    await tester.enterText(recoveryFields.at(0), 'roki@example.com');
    await tester.enterText(recoveryFields.at(1), 'salah');
    await tester.enterText(recoveryFields.at(2), 'sandi-baru123');
    await tester.enterText(recoveryFields.at(3), 'sandi-baru123');
    await tapText('Setel ulang kata sandi');
    expect(find.text('Email atau kode pemulihan tidak valid.'), findsOneWidget);
    await tester.enterText(recoveryFields.at(1), code.toLowerCase());
    await tapText('Setel ulang kata sandi');
    expect(find.byType(LoginPage), findsOneWidget);
    expect(app.auth.login('roki@example.com', 'contoh123'), isNull);
    expect(app.auth.login('roki@example.com', 'sandi-baru123')?.name, 'ROKI');
    expect(app.auth.biometricUser(), isNull);
    expect(
      await app.auth.resetPassword('roki@example.com', code, 'sandi-lain123'),
      isFalse,
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}

class _MemoryStorage implements StorageService {
  final _values = <String, dynamic>{
    StorageKeys.categories: [
      const CategoryModel(id: 'm', name: 'Makanan').toJson(),
    ],
  };

  @override
  T? read<T>(String key) => _values[key] as T?;

  @override
  List<Map<String, dynamic>> readList(String key) =>
      List.of(read<List<Map<String, dynamic>>>(key) ?? []);

  @override
  Future<void> write(String key, dynamic value) async {
    _values[key] = value;
  }

  @override
  Future<void> writeList(String key, List<Map<String, dynamic>> value) =>
      write(key, value);

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }
}

class _TestBiometricService extends BiometricService {
  bool accept = true;
  int attempts = 0;

  @override
  Future<bool> verify(String reason) async {
    attempts++;
    return accept;
  }
}
