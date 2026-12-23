import 'package:intl/intl.dart';

String formatCurrency(num value) => NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp',
  decimalDigits: 0,
).format(value);

String formatDate(DateTime value) =>
    DateFormat('dd-MM-yyyy • HH:mm').format(value.toLocal());
