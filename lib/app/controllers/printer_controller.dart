import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/services/receipt_generator_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/models/models.dart';

typedef ReceiptPrinter = ({String name, String mac});

enum PrinterTask { scanning, connecting, printing }

class PrinterController extends GetxController {
  PrinterController(this._storage, this._generator);

  final StorageService _storage;
  final ReceiptGeneratorService _generator;
  final paired = <ReceiptPrinter>[].obs;
  final selected = Rxn<ReceiptPrinter>();
  final connectedMac = RxnString();
  final task = Rxn<PrinterTask>();
  final error = RxnString();

  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  void onInit() {
    super.onInit();
    final saved = _storage.read<Map>(StorageKeys.receiptPrinter);
    if (saved?['mac'] case final String mac when _validMac(mac)) {
      selected.value = (name: saved?['name'] as String? ?? 'Printer', mac: mac);
      if (supported) refreshConnectionStatus();
    }
  }

  Future<void> refreshConnectionStatus() async {
    if (!supported) return;
    try {
      connectedMac.value = await PrintBluetoothThermal.connectionStatus
          ? selected.value?.mac
          : null;
    } catch (_) {
      connectedMac.value = null;
    }
  }

  Future<bool> scan() => _run(PrinterTask.scanning, () async {
    paired.clear();
    await _requireBluetooth();
    final devices = await PrintBluetoothThermal.pairedBluetooths;
    paired.assignAll(
      {
        for (final device in devices)
          if (_validMac(device.macAdress))
            device.macAdress: (
              name: device.name.trim().isEmpty
                  ? 'Perangkat Bluetooth'
                  : device.name,
              mac: device.macAdress,
            ),
      }.values.toList()..sort((a, b) => a.name.compareTo(b.name)),
    );
    if (connectedMac.value != null &&
        !await PrintBluetoothThermal.connectionStatus) {
      connectedMac.value = null;
    }
  });

  Future<bool> select(ReceiptPrinter printer) =>
      _run(PrinterTask.connecting, () async {
        await _requireBluetooth();
        await _connect(printer);
        await _storage.write(StorageKeys.receiptPrinter, {
          'name': printer.name,
          'mac': printer.mac,
        });
        selected.value = printer;
      });

  Future<bool> printReceipt(TransactionModel sale) =>
      _print(() => _generator.receipt(sale));

  Future<bool> testPrint() => _print(_generator.testReceipt);

  Future<bool> _print(
    Future<List<int>> Function() generate,
  ) => _run(PrinterTask.printing, () async {
    final printer = selected.value;
    if (printer == null)
      throw StateError('Pilih printer struk terlebih dahulu.');
    await _requireBluetooth();
    final bytes = await generate();
    await _connect(printer);
    try {
      if (await PrintBluetoothThermal.writeBytes(bytes)) return;
    } catch (_) {
      // A partial write is possible. Do not auto-retry.
    }
    connectedMac.value = null;
    throw StateError(
      'Pengiriman struk gagal. Periksa printer dan hasil cetak sebelum mencoba lagi.',
    );
  });

  Future<void> _connect(ReceiptPrinter printer) async {
    if (connectedMac.value == printer.mac &&
        await PrintBluetoothThermal.connectionStatus)
      return;
    connectedMac.value = null;
    if (!await PrintBluetoothThermal.connect(macPrinterAddress: printer.mac)) {
      throw StateError(
        'Tidak dapat terhubung ke ${printer.name}. Pastikan printer menyala, dekat, dan sudah dipasangkan.',
      );
    }
    connectedMac.value = printer.mac;
  }

  Future<void> _requireBluetooth() async {
    if (!supported)
      throw StateError('Cetak Bluetooth Classic tersedia di Android.');
    // The plugin requests Nearby Devices permissions on Android 12+.
    if (!await PrintBluetoothThermal.isPermissionBluetoothGranted) {
      connectedMac.value = null;
      throw StateError(
        'Izinkan Perangkat sekitar untuk aplikasi ROCHIS di pengaturan Android.',
      );
    }
    if (!await PrintBluetoothThermal.bluetoothEnabled) {
      connectedMac.value = null;
      throw StateError(
        'Bluetooth mati atau tidak tersedia. Aktifkan Bluetooth lalu coba lagi.',
      );
    }
  }

  Future<bool> _run(PrinterTask next, Future<void> Function() action) async {
    if (task.value != null) return false;
    task.value = next;
    error.value = null;
    try {
      if (!supported)
        throw StateError('Cetak Bluetooth Classic tersedia di Android.');
      await action();
      return true;
    } on StateError catch (e) {
      error.value = e.message;
    } on FormatException catch (e) {
      error.value = e.message;
    } catch (_) {
      connectedMac.value = null;
      error.value =
          'Operasi printer gagal. Periksa pengaturan Bluetooth lalu coba lagi.';
    } finally {
      task.value = null;
    }
    return false;
  }

  static bool _validMac(String mac) =>
      RegExp(r'^(?:[0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$').hasMatch(mac);
}
