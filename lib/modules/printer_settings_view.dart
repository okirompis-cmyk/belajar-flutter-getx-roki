import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app/controllers/printer_controller.dart';
import '../data/models/models.dart';

class PrinterSettingsView extends StatefulWidget {
  const PrinterSettingsView({super.key, this.chooseForReceipt = false});

  final bool chooseForReceipt;

  static Future<bool?> open(
    BuildContext context, {
    bool chooseForReceipt = false,
  }) => Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => PrinterSettingsView(chooseForReceipt: chooseForReceipt),
    ),
  );

  @override
  State<PrinterSettingsView> createState() => _PrinterSettingsViewState();
}

class _PrinterSettingsViewState extends State<PrinterSettingsView> {
  final _printer = Get.find<PrinterController>();
  bool _scanned = false;

  Future<void> _scan() async {
    final success = await _printer.scan();
    if (mounted) setState(() => _scanned = success);
  }

  void _notice(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pengaturan Printer')),
    body: SafeArea(
      child: Obx(() {
        final task = _printer.task.value;
        final selected = _printer.selected.value;
        final connected = _printer.connectedMac.value;
        final error = _printer.error.value;
        final devices = _printer.paired.toList();
        final supported = _printer.supported;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              supported
                  ? 'Pasangkan printer thermal 58 mm di pengaturan Bluetooth Android, lalu segarkan daftar di sini.'
                  : 'Cetak struk Bluetooth Classic tersedia di Android.',
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: Icon(
                connected == selected?.mac && connected != null
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth_disabled,
              ),
              title: Text(
                connected == selected?.mac && connected != null
                    ? 'Terhubung'
                    : 'Terputus',
              ),
              subtitle: Text(
                selected == null
                    ? 'Belum ada printer tersimpan'
                    : '${selected.name}\n${selected.mac}',
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: !supported || task != null ? null : _scan,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Segarkan perangkat'),
                ),
                FilledButton.icon(
                  onPressed: !supported || selected == null || task != null
                      ? null
                      : () async {
                          final sent = await _printer.testPrint();
                          if (mounted && sent)
                            _notice(
                              'Data uji terkirim. Periksa hasil pada printer.',
                            );
                        },
                  icon: const Icon(Icons.print_outlined),
                  label: const Text('Test Print'),
                ),
              ],
            ),
            if (task != null) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                semanticsLabel: switch (task) {
                  PrinterTask.scanning => 'Memuat perangkat Bluetooth',
                  PrinterTask.connecting => 'Menghubungkan printer',
                  PrinterTask.printing => 'Mengirim struk',
                },
              ),
            ],
            if (error != null && supported)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            if (devices.isEmpty && _scanned && task == null && error == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Belum ada perangkat Bluetooth yang dipasangkan.'),
              ),
            for (final device in devices)
              ListTile(
                leading: const Icon(Icons.bluetooth),
                title: Text(device.name),
                subtitle: Text(device.mac),
                trailing: device.mac == selected?.mac
                    ? const Icon(
                        Icons.check,
                        semanticLabel: 'Printer tersimpan',
                      )
                    : null,
                enabled: task == null,
                onTap: () async {
                  final saved = await _printer.select(device);
                  if (!mounted || !saved) return;
                  if (widget.chooseForReceipt) {
                    Navigator.of(context).pop(true);
                  } else {
                    _notice('Printer tersimpan.');
                  }
                },
              ),
          ],
        );
      }),
    ),
  );
}

class PrintReceiptButton extends StatelessWidget {
  const PrintReceiptButton({super.key, required this.sale});

  final TransactionModel sale;

  Future<void> _print(BuildContext context, PrinterController printer) async {
    var activeContext = context;
    if (printer.supported && printer.selected.value == null) {
      final choose = await showModalBottomSheet<bool>(
        context: context,
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Belum ada printer struk',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pilih printer Bluetooth yang sudah dipasangkan untuk mencetak struk ini.',
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                  child: const Text('Pilih Printer'),
                ),
              ],
            ),
          ),
        ),
      );
      if (!activeContext.mounted || choose != true) return;
      final chosen = await PrinterSettingsView.open(
        activeContext,
        chooseForReceipt: true,
      );
      if (!activeContext.mounted || chosen != true) return;
      activeContext = Navigator.of(activeContext).context;
    }
    final sent = await printer.printReceipt(sale);
    if (!context.mounted) return;
    final error = printer.error.value;
    if (!sent && error == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          sent ? 'Data struk terkirim. Periksa hasil pada printer.' : error!,
        ),
        action: !sent && printer.supported
            ? SnackBarAction(
                label: 'Pengaturan',
                onPressed: () {
                  if (context.mounted) PrinterSettingsView.open(context);
                },
              )
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final printer = Get.find<PrinterController>();
    return Obx(() {
      final task = printer.task.value;
      final printing = task == PrinterTask.printing;
      return OutlinedButton.icon(
        onPressed: task == null ? () => _print(context, printer) : null,
        icon: printing
            ? const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.print_outlined),
        label: Text(printing ? 'Mencetak…' : 'Cetak Struk'),
      );
    });
  }
}
