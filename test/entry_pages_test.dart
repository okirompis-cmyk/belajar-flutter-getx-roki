import 'dart:io';

import 'package:belajar_flutter_get/app/bindings/initial_binding.dart';
import 'package:belajar_flutter_get/app/controllers/app_controller.dart';
import 'package:belajar_flutter_get/app/routes/app_routes.dart';
import 'package:belajar_flutter_get/core/constants/storage_keys.dart';
import 'package:belajar_flutter_get/data/models/models.dart';
import 'package:belajar_flutter_get/modules/entry_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

void main() {
  testWidgets('splash beranimasi lalu login memvalidasi dan menyimpan sesi', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    addTearDown(Get.reset);
    await tester.runAsync(() async {
      final directory = await Directory.systemTemp.createTemp('rochis_entry_');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => directory.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await GetStorage('GetStorage', directory.path, {
        StorageKeys.categories: [
          const CategoryModel(id: 'm', name: 'Makanan').toJson(),
        ],
      }).initStorage;
      InitialBinding().dependencies();
      await Get.find<AppController>().auth.register(
        name: 'ROKI',
        email: 'roki@example.com',
        password: 'contoh123',
      );
    });
    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: Routes.splash,
        getPages: [
          GetPage(name: Routes.splash, page: () => const SplashPage()),
          GetPage(name: Routes.login, page: () => const LoginPage()),
          GetPage(
            name: Routes.shell,
            page: () => const Scaffold(body: Text('Dashboard kasir')),
          ),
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
    expect(find.text('Dashboard kasir'), findsOneWidget);
    expect(Get.find<AppController>().auth.currentUser()?.name, 'ROKI');
    await tester.runAsync(() => GetStorage().save());
  });
}
