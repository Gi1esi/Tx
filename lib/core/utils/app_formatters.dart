import 'package:intl/intl.dart';

abstract class AppFormatters {
  AppFormatters._();

  // ── Currency ───────────────────────────────────────────────────────────────

  static final _mwk = NumberFormat('#,##0.00', 'en_MW');
  static final _mwkCompact = NumberFormat('#,##0', 'en_MW');

  /// Full MWK amount e.g. "MWK 1,009,812.01"
  static String currency(double amount) => 'MWK ${_mwk.format(amount)}';

  /// Compact MWK e.g. "MWK 1,009,812"
  static String currencyCompact(double amount) =>
      'MWK ${_mwkCompact.format(amount)}';

  /// Short form for large numbers e.g. "MWK 1.0M", "MWK 55K"
  static String currencyShort(double amount) {
    if (amount >= 1000000) {
      return 'MWK ${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return 'MWK ${(amount / 1000).toStringAsFixed(1)}K';
    }
    return currency(amount);
  }

  /// Amount with +/- sign and color hint (returns formatted string only)
  static String signedAmount(double amount, String type) {
    final prefix = type == 'credit' ? '+' : '-';
    return '$prefix${currency(amount)}';
  }

  // ── Dates ──────────────────────────────────────────────────────────────────

  static final _dateShort  = DateFormat('dd MMM');        // "25 Jan"
  static final _dateMedium = DateFormat('dd MMM yyyy');   // "25 Jan 2026"
  static final _dateTime   = DateFormat('dd MMM, HH:mm'); // "25 Jan, 08:43"
  static final _timeOnly   = DateFormat('HH:mm');         // "08:43"
  static final _monthYear  = DateFormat('MMMM yyyy');     // "January 2026"
  static final _dayName    = DateFormat('EEEE');          // "Saturday"

  static String dateShort(DateTime date)  => _dateShort.format(date);
  static String dateMedium(DateTime date) => _dateMedium.format(date);
  static String dateTime(DateTime date)   => _dateTime.format(date);
  static String timeOnly(DateTime date)   => _timeOnly.format(date);
  static String monthYear(DateTime date)  => _monthYear.format(date);
  static String dayName(DateTime date)    => _dayName.format(date);

  /// Smart relative date:
  /// Today     → "Today, 08:43"
  /// Yesterday → "Yesterday, 20:21"
  /// This week → "Monday, 08:43"
  /// Older     → "25 Jan 2026"
  static String smartDate(DateTime date, {bool includeTime = true}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(dateDay).inDays;
    final time = includeTime ? ', ${_timeOnly.format(date)}' : '';

    if (diff == 0) return 'Today$time';
    if (diff == 1) return 'Yesterday$time';
    if (diff < 7)  return '${_dayName.format(date)}$time';
    return _dateMedium.format(date);
  }
}