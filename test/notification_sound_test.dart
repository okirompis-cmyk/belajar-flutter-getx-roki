import 'package:belajar_flutter_get/core/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const local = MethodChannel('dexterous.com/flutter/local_notifications');
  const sound = MethodChannel('rochis/notification_sound');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<MethodCall> notifications;
  late int sounds;
  late bool allowed;

  setUpAll(AndroidFlutterLocalNotificationsPlugin.registerWith);

  setUp(() {
    notifications = [];
    sounds = 0;
    allowed = true;
    messenger.setMockMethodCallHandler(local, (call) async {
      notifications.add(call);
      return switch (call.method) {
        'initialize' || 'requestNotificationsPermission' => true,
        'areNotificationsEnabled' => allowed,
        _ => null,
      };
    });
    messenger.setMockMethodCallHandler(sound, (call) async {
      expect(call.method, 'play');
      sounds++;
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(local, null);
    messenger.setMockMethodCallHandler(sound, null);
    Get.reset();
  });

  test(
    'notifikasi transaksi berbunyi sekali, dengan cadangan jika izin ditolak',
    () async {
      final service = NotificationService();
      await service.show(1, 'Berhasil', 'Transaksi tersimpan');
      final details = notifications.last.arguments['platformSpecifics'] as Map;
      expect(notifications.last.method, 'show');
      expect(details['playSound'], isTrue);
      expect(sounds, 0);

      allowed = false;
      await service.show(2, 'Berhasil', 'Transaksi tersimpan');
      expect(
        notifications.where((call) => call.method == 'show'),
        hasLength(1),
      );
      expect(sounds, 1);
    },
  );

  testWidgets('pesan dalam aplikasi berbunyi ketika muncul', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () =>
                      notifyInApp('Gagal', 'Stok tidak dapat disimpan'),
                  child: const Text('Stok'),
                ),
                TextButton(
                  onPressed: () => notifyWithSnackBar(context, 'CSV tersimpan'),
                  child: const Text('CSV'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Stok'));
    await tester.pumpAndSettle();
    expect(sounds, 1);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CSV'));
    await tester.pumpAndSettle();
    expect(sounds, 2);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
