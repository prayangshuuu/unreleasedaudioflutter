import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final _compactCurrency = NumberFormat.compactCurrency(symbol: r'$', decimalDigits: 1);
  static final _date = DateFormat('MMM d, yyyy');
  static final _dateTime = DateFormat('MMM d, yyyy · h:mm a');
  static final _number = NumberFormat.decimalPattern();

  static String currency(num? value, {String symbol = r'$'}) {
    if (value == null) return '${symbol}0.00';
    return NumberFormat.currency(symbol: symbol, decimalDigits: 2).format(value);
  }

  static String compactCurrency(num? value) => value == null ? r'$0' : _compactCurrency.format(value);

  static String number(num? value) => value == null ? '0' : _number.format(value);

  static String date(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    return _date.format(parsed.toLocal());
  }

  static String dateTime(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    return _dateTime.format(parsed.toLocal());
  }

  static String timeAgo(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    final diff = DateTime.now().difference(parsed.toLocal());

    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 30) return '${diff.inDays}d ago';
    return date(iso);
  }
}
