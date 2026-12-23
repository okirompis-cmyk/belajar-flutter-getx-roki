import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';

import '../../data/models/models.dart';
import '../utils/formatters.dart';

class ReceiptGeneratorService {
  const ReceiptGeneratorService({
    this.storeName = 'Kasir ROCHIS',
    this.address = const String.fromEnvironment('RECEIPT_ADDRESS'),
    this.contact = const String.fromEnvironment('RECEIPT_CONTACT'),
    this.qrisPayload = const String.fromEnvironment('RECEIPT_QRIS'),
    this.autoCut = const bool.fromEnvironment(
      'RECEIPT_AUTO_CUT',
      defaultValue: true,
    ),
  });

  final String storeName;
  final String address;
  final String contact;
  final String qrisPayload;
  final bool autoCut;
  static const _width = 32;
  static const _center = PosStyles(align: PosAlign.center);
  static const _heading = PosStyles(
    align: PosAlign.center,
    bold: true,
    height: PosTextSize.size2,
    width: PosTextSize.size2,
  );
  static const _bold = PosStyles(bold: true);

  Future<List<int>> receipt(TransactionModel sale, {String? buyerName}) async {
    final printer = await _generator();
    final bytes = _header(printer);
    bytes.addAll(_text(printer, 'No. Order: ${sale.invoice}'));
    bytes.addAll(
      _text(
        printer,
        DateFormat('dd-MM-yyyy HH:mm').format(sale.createdAt.toLocal()),
      ),
    );
    bytes.addAll(_text(printer, 'Kasir: ${sale.cashierName}'));
    if (buyerName != null && buyerName.trim().isNotEmpty) {
      bytes.addAll(_text(printer, 'Pembeli: $buyerName'));
    }
    bytes.addAll(printer.hr(len: _width));
    for (final item in sale.items) {
      bytes.addAll(_text(printer, item.productName));
      bytes.addAll(
        _pair(
          printer,
          '${item.quantity} x ${formatCurrency(item.price)}',
          formatCurrency(item.subtotal),
        ),
      );
    }
    bytes.addAll(printer.hr(len: _width));
    if (sale.discount > 0) {
      bytes.addAll(_pair(printer, 'Subtotal', formatCurrency(sale.subtotal)));
      bytes.addAll(_pair(printer, 'Diskon', formatCurrency(sale.discount)));
    }
    bytes.addAll(
      _pair(printer, 'TOTAL', formatCurrency(sale.total), styles: _bold),
    );
    bytes.addAll(_pair(printer, 'Pembayaran', sale.paymentMethod));
    bytes.addAll(_pair(printer, 'Bayar', formatCurrency(sale.paid)));
    bytes.addAll(
      _pair(printer, 'Kembalian', formatCurrency(sale.change), styles: _bold),
    );
    final qris = qrisPayload.trim();
    if (sale.paymentMethod == 'QRIS' && qris.isNotEmpty) {
      if (!RegExp(r'^[ -~]{1,512}$').hasMatch(qris)) {
        throw const FormatException(
          'Payload QRIS harus berupa teks ASCII (maks. 512 karakter).',
        );
      }
      bytes.addAll(printer.hr(len: _width));
      bytes.addAll(_text(printer, 'QRIS Toko - Referensi', styles: _center));
      bytes.addAll(printer.qrcode(qris, size: QRSize.size3));
    }
    bytes.addAll(_footer(printer));
    return bytes;
  }

  Future<List<int>> testReceipt() async {
    final printer = await _generator();
    return [
      ..._header(printer),
      ..._text(printer, 'TEST PRINT ESC/POS', styles: _center),
      ..._text(printer, 'Thermal 58mm / 32 karakter', styles: _center),
      ..._footer(printer),
    ];
  }

  Future<Generator> _generator() async =>
      Generator(PaperSize.mm58, await CapabilityProfile.load());

  List<int> _header(Generator printer) => [
    ...printer.reset(),
    ...printer.setGlobalFont(PosFontType.fontA),
    ..._text(printer, storeName, styles: _heading, width: _width ~/ 2),
    ..._text(printer, 'PT Rochis Kuliner Indonesia', styles: _center),
    ..._text(printer, address, styles: _center),
    ..._text(printer, contact, styles: _center),
    ...printer.hr(len: _width),
  ];

  List<int> _footer(Generator printer) => [
    ...printer.hr(len: _width),
    ..._text(printer, 'Terima kasih!', styles: _center),
    ...printer.feed(2),
    if (autoCut) ...printer.cut(),
  ];

  // Restrict receipt fields to portable single-byte text, not ESC/POS commands.
  static String _ascii(String text) => String.fromCharCodes(
    text.runes.map((c) {
      if (c == 0x2022) return 0x2E;
      if (c <= 0x20 || c == 0xA0 || c == 0x202F) return 0x20;
      return c <= 0x7E ? c : 0x3F;
    }),
  ).trim();

  static Iterable<String> _wrap(String text, int width) sync* {
    var rest = text;
    while (rest.length > width) {
      final space = rest.lastIndexOf(' ', width);
      final end = space > 0 ? space : width;
      yield rest.substring(0, end).trimRight();
      rest = rest.substring(end).trimLeft();
    }
    if (rest.isNotEmpty) yield rest;
  }

  List<int> _text(
    Generator printer,
    String text, {
    PosStyles styles = const PosStyles(),
    int width = _width,
  }) => [
    for (final line in _wrap(_ascii(text), width))
      ...printer.text(line, styles: styles),
  ];

  List<int> _pair(
    Generator printer,
    String left,
    String right, {
    PosStyles styles = const PosStyles(),
  }) {
    final label = _ascii(left);
    final amount = _ascii(right);
    if (label.length + amount.length < _width) {
      return printer.text(
        label.padRight(_width - amount.length) + amount,
        styles: styles,
      );
    }
    return [
      ..._text(printer, label, styles: styles),
      ..._text(
        printer,
        amount,
        styles: PosStyles(align: PosAlign.right, bold: styles.bold),
      ),
    ];
  }
}
