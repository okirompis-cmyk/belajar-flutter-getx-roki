import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

const _soundChannel = MethodChannel('rochis/notification_sound');

Future<void> playNotificationSound() async {
  if (kIsWeb) return;
  try {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        await _soundChannel.invokeMethod<void>('play');
      case TargetPlatform.iOS:
        await SystemSound.play(SystemSoundType.click);
      default:
        await SystemSound.play(SystemSoundType.alert);
    }
  } catch (error) {
    debugPrint('Suara notifikasi tidak tersedia: $error');
  }
}

void notifyInApp(
  String title,
  String message, {
  bool withSound = true,
  SnackPosition? snackPosition,
  Duration duration = const Duration(seconds: 3),
}) {
  Get.snackbar(
    title,
    message,
    snackPosition: snackPosition,
    duration: duration,
    snackbarStatus: withSound
        ? (status) {
            if (status == SnackbarStatus.OPENING) {
              unawaited(playNotificationSound());
            }
          }
        : null,
  );
}

void notifyWithSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), onVisible: playNotificationSound),
  );
}

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    const apple = DarwinInitializationSettings(
      requestBadgePermission: false,
      requestSoundPermission: true,
      defaultPresentSound: true,
    );
    const initialization = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: apple,
      macOS: apple,
    );
    await _plugin.initialize(settings: initialization);
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _initialized = true;
  }

  Future<void> show(int id, String title, String body) async {
    try {
      if (!kIsWeb && await _systemNotificationsAvailable()) {
        const apple = DarwinNotificationDetails(presentSound: true);
        await _plugin.show(
          id: id,
          title: title,
          body: body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'kasir_warung',
              'Kasir ROCHIS',
              importance: Importance.high,
              priority: Priority.high,
              playSound: true,
            ),
            iOS: apple,
            macOS: apple,
          ),
        );
        return;
      }
    } catch (error) {
      debugPrint('Notifikasi sistem tidak tersedia: $error');
    }
    await playNotificationSound();
  }

  Future<bool> _systemNotificationsAvailable() async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        await init();
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await android?.areNotificationsEnabled() ?? false;
      case TargetPlatform.iOS:
        await init();
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return (await ios?.checkPermissions())?.isEnabled ?? false;
      case TargetPlatform.macOS:
        await init();
        final macOS = _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >();
        return (await macOS?.checkPermissions())?.isEnabled ?? false;
      default:
        return false;
    }
  }
}
