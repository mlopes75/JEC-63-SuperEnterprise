class Jec63SuperEnterprise {
  static const List<String> cleanAlphabet = [
    'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'J', 'K', 'L', 'M',
    'N', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'
  ];

  static const List<String> centuryCycle = [
    'Z', 'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'J', 'K', 'L', 'M', 'N', 'P'
  ];

  static const int signSafeMask = 0x7FFFFFFFFFFFFFFF;

  final int raw;
  final int headerBits;
  final String century;
  final int year;
  final int month;
  final int day;
  final int hourUtc;
  final int minute;
  final int second;
  final int microsecond;

  const Jec63SuperEnterprise._({
    required this.raw,
    required this.headerBits,
    required this.century,
    required this.year,
    required this.month,
    required this.day,
    required this.hourUtc,
    required this.minute,
    required this.second,
    required this.microsecond,
  });

  static int pack({
    int headerBits = 0,
    required String century,
    required int year,
    required int month,
    required int day,
    required int hourUtc,
    required int minute,
    required int second,
    int microsecond = 0,
  }) {
    if (headerBits < 0 || headerBits > 63) {
      throw RangeError.range(headerBits, 0, 63, 'headerBits');
    }
    if (year < 0 || year > 99) throw RangeError.range(year, 0, 99, 'year');
    if (month < 1 || month > 12) throw RangeError.range(month, 1, 12, 'month');
    if (day < 1 || day > 31) throw RangeError.range(day, 1, 31, 'day');
    if (hourUtc < 0 || hourUtc > 23) throw RangeError.range(hourUtc, 0, 23, 'hourUtc');
    if (minute < 0 || minute > 59) throw RangeError.range(minute, 0, 59, 'minute');
    if (second < 0 || second > 59) throw RangeError.range(second, 0, 59, 'second');
    if (microsecond < 0 || microsecond > 999999) throw RangeError.range(microsecond, 0, 999999, 'microsecond');

    final upperCentury = century.toUpperCase();
    final int centuryCode = upperCentury == 'Y' ? 15 : centuryCycle.indexOf(upperCentury);
    if (centuryCode == -1) throw ArgumentError.value(century, 'century');

    final packed = ((headerBits & 0x3F) << 57) |
        ((centuryCode & 0x0F) << 53) |
        ((year & 0x7F) << 46) |
        ((month & 0x0F) << 42) |
        ((day & 0x1F) << 37) |
        ((hourUtc & 0x1F) << 32) |
        ((minute & 0x3F) << 26) |
        ((second & 0x3F) << 20) |
        (microsecond & 0xFFFFF);

    return packed & signSafeMask;
  }

  factory Jec63SuperEnterprise.unpack(int packed) {
    if (packed < 0) throw ArgumentError('Bit 63 deve ser 0 (positivo).');
    final headerBits = (packed >> 57) & 0x3F;
    final centuryCode = (packed >> 53) & 0x0F;
    final year = (packed >> 46) & 0x7F;
    final month = (packed >> 42) & 0x0F;
    final day = (packed >> 37) & 0x1F;
    final hourUtc = (packed >> 32) & 0x1F;
    final minute = (packed >> 26) & 0x3F;
    final second = (packed >> 20) & 0x3F;
    final microsecond = packed & 0xFFFFF;
    final centuryChar = centuryCode == 15 ? 'Y' : centuryCycle[centuryCode];

    return Jec63SuperEnterprise._(
      raw: packed,
      headerBits: headerBits,
      century: centuryChar,
      year: year,
      month: month,
      day: day,
      hourUtc: hourUtc,
      minute: minute,
      second: second,
      microsecond: microsecond,
    );
  }

  DateTime toDateTimeUtc() {
    final baseYear = century == 'Y' ? 1900 : 2000 + (centuryCycle.indexOf(century) * 100);
    return DateTime.utc(baseYear + year, month, day, hourUtc, minute, second, microsecond ~/ 1000, microsecond % 1000);
  }

  String get stringUTC => _fmt(century, year, month, day, hourUtc, minute, second, microsecond);

  String stringLocal({int offsetHours = 0}) {
    final local = toDateTimeUtc().add(Duration(hours: offsetHours));
    final idx = (local.year - 2000) ~/ 100;
    final c = (local.year >= 1900 && local.year <= 1999) ? 'Y' : centuryCycle[idx];
    return _fmt(c, local.year % 100, local.month, local.day, local.hour, local.minute, local.second, (local.millisecond * 1000) + local.microsecond);
  }

  static String _fmt(String c, int y, int m, int d, int h, int min, int sec, int micro) {
    final yy = y.toString().padLeft(2, '0');
    final mm = cleanAlphabet[m - 1];
    final dd = d <= 24 ? cleanAlphabet[d - 1] : (d % 10).toString();
    final hh = h == 0 ? 'Z' : cleanAlphabet[h - 1];
    final mn = min.toString().padLeft(2, '0');
    final sc = sec.toString().padLeft(2, '0');
    final mc = micro.toString().padLeft(6, '0');
    return '$c$yy$mm$dd$hh$mn$sc.$mc';
  }
}


