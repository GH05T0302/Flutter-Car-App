import 'package:intl/intl.dart';

/// Dates as stored in the database: UTC ISO-8601 strings, read back as local time.
DateTime readDate(dynamic v) => DateTime.parse(v as String).toLocal();
String writeDate(DateTime d) => d.toUtc().toIso8601String();

enum DueState { overdue, soon, later }

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole days from today until [due] (negative when past).
int daysUntil(DateTime due, {DateTime? now}) =>
    _day(due).difference(_day(now ?? DateTime.now())).inDays;

DueState dueState(DateTime due, {DateTime? now}) {
  final d = daysUntil(due, now: now);
  if (d < 0) return DueState.overdue;
  if (d <= 7) return DueState.soon;
  return DueState.later;
}

String relativeDue(DateTime due, {DateTime? now}) {
  final d = daysUntil(due, now: now);
  if (d == 0) return 'Due today';
  if (d == 1) return 'Tomorrow';
  if (d == -1) return '1 day overdue';
  if (d < 0) return '${-d} days overdue';
  if (d < 60) return 'In $d days';
  final months = (d / 30).round();
  return 'In $months months';
}

enum Units { km, miles }

/// Display preferences, set by SettingsProvider. shortcut: process-wide statics
/// rather than threading context through every formatter; fine for one user per app.
class Fmt {
  static Units units = Units.km;
  static String datePattern = 'd MMM yyyy';
  static bool reminders = true;
  static int leadDays = 7;
  static String currency = '£';
  static Volume volume = Volume.litres;
}

enum Volume { litres, ukGallons, usGallons }

/// What the app promises about reminders, following the Settings.
String reminderNote() {
  if (!Fmt.reminders) return 'Reminders are off in Settings.';
  final lead = switch (Fmt.leadDays) { 1 => 'a day', 7 => 'a week', 14 => '2 weeks', final d => '$d days' };
  return "I'll remind you $lead before it's due.";
}

const _kmPerMile = 1.609344;

String get unitLabel => Fmt.units == Units.km ? 'km' : 'mi';

/// Stored km -> the number shown in the user's unit.
int toDisplay(int km) => Fmt.units == Units.km ? km : (km / _kmPerMile).round();

/// A number typed in the user's unit -> km for storage.
int fromDisplay(int value) => Fmt.units == Units.km ? value : (value * _kmPerMile).round();

String longDate(DateTime d) => DateFormat(Fmt.datePattern).format(d);
String dayNumber(DateTime d) => DateFormat('d').format(d);
String monthShort(DateTime d) => DateFormat('MMM').format(d);
/// A stored km value, formatted in the user's unit: "85,000 km" / "52,817 mi".
String distance(int km) => '${NumberFormat.decimalPattern().format(toDisplay(km))} $unitLabel';

/// An amount in the user's currency: "£1,234.50". One currency per user; never converted.
String money(num amount) =>
    '${Fmt.currency}${NumberFormat('#,##0.00').format(amount)}';

const _litresPer = {Volume.litres: 1.0, Volume.ukGallons: 4.54609, Volume.usGallons: 3.785411784};

String get volumeLabel => Fmt.volume == Volume.litres ? 'L' : 'gal';

/// Stored litres -> the user's volume unit, and back.
double volumeToDisplay(double litres) => litres / _litresPer[Fmt.volume]!;
double volumeFromDisplay(double v) => v * _litresPer[Fmt.volume]!;

/// "6.2 L/100 km" or "45.6 mpg" (mpg uses the chosen gallon). Null when there's no distance.
String? fuelEconomy(double litres, double km) {
  if (km <= 0 || litres <= 0) return null;
  if (Fmt.units == Units.km || Fmt.volume == Volume.litres) {
    return '${(litres / km * 100).toStringAsFixed(1)} L/100 km';
  }
  return '${((km / _kmPerMile) / volumeToDisplay(litres)).toStringAsFixed(1)} mpg';
}

/// "6.1 km/kWh" or "3.8 mi/kWh". Null without energy.
String? chargeEconomy(double kWh, double km) {
  if (kWh <= 0 || km <= 0) return null;
  final d = Fmt.units == Units.km ? km : km / _kmPerMile;
  return '${(d / kWh).toStringAsFixed(1)} $unitLabel/kWh';
}

const _euro = {'DE', 'FR', 'ES', 'IT', 'NL', 'IE', 'PT', 'BE', 'AT', 'FI', 'GR'};

/// First-launch defaults from the phone's country.
({String currency, Volume volume, Units units}) regionDefaults(String? countryCode) {
  final cc = countryCode?.toUpperCase();
  if (cc == 'GB') return (currency: '£', volume: Volume.ukGallons, units: Units.miles);
  if (cc == 'US') return (currency: r'$', volume: Volume.usGallons, units: Units.miles);
  if (_euro.contains(cc)) return (currency: '€', volume: Volume.litres, units: Units.km);
  String symbol;
  try {
    symbol = NumberFormat.simpleCurrency(locale: 'en_$cc').currencySymbol;
  } catch (_) {
    symbol = r'$'; // intl has no data for this country
  }
  return (currency: symbol, volume: Volume.litres, units: Units.km);
}

/// A typed amount: "12,5" is 12.5, but "1,250" and "1,250.50" use the comma for thousands.
/// Null when it isn't a number.
double? parseNumber(String s) {
  var t = s.trim();
  if (t.contains('.') || RegExp(r'^\d{1,3}(,\d{3})+$').hasMatch(t)) {
    t = t.replaceAll(',', '');
  } else {
    t = t.replaceAll(',', '.');
  }
  return double.tryParse(t);
}
