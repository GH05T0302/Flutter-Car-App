import 'dart:convert';
import 'package:http/http.dart' as http;

/// Car makes, models and VIN decoding from NHTSA vPIC (free, no key).
/// Its data is US-market: some names differ elsewhere (a Honda Jazz is "Fit"),
/// so every field still accepts free text.
class Vpic {
  static const _base = 'https://vpic.nhtsa.dot.gov/api/vehicles';
  // Cars, SUVs/MPVs and pickups; leaves out motorbikes, buses and trailers.
  static const _types = ['car', 'multipurpose passenger vehicle (mpv)', 'truck'];

  static List<String>? _makes;
  static final _models = <String, List<String>>{};

  static Future<List<dynamic>> _get(String path) async {
    final res = await http
        .get(Uri.parse('$_base/$path?format=json'))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) throw Exception('vPIC ${res.statusCode}');
    return (jsonDecode(res.body)['Results'] as List?) ?? const [];
  }

  static Future<List<String>> makes() async {
    if (_makes != null) return _makes!;
    final lists = await Future.wait(
        [for (final t in _types.take(2)) _get('GetMakesForVehicleType/${Uri.encodeComponent(t)}')]);
    return _makes = _sorted(lists.expand((l) => l).map((r) => tidyMake('${r['MakeName']}')));
  }

  static Future<List<String>> models(String make, int? year) async {
    final key = '${make.toLowerCase()}|$year';
    if (_models[key] != null) return _models[key]!;
    final m = Uri.encodeComponent(make);
    final paths = year == null
        ? ['GetModelsForMake/$m'] // no type filter exists for this one
        : [
            for (final t in _types)
              'GetModelsForMakeYear/make/$m/modelyear/$year/vehicletype/${Uri.encodeComponent(t)}'
          ];
    final lists = await Future.wait(paths.map(_get));
    return _models[key] = _sorted(lists.expand((l) => l).map((r) => '${r['Model_Name']}'.trim()));
  }

  /// Decodes a 17-character VIN; null when it isn't one vPIC knows.
  static Future<VinInfo?> decodeVin(String vin) async {
    final rows = await _get('DecodeVinValues/${Uri.encodeComponent(vin.trim())}');
    if (rows.isEmpty) return null;
    final r = rows.first as Map<String, dynamic>;
    String? v(String k) {
      final s = '${r[k] ?? ''}'.trim();
      return s.isEmpty || s == 'Not Applicable' ? null : s;
    }

    if (v('Make') == null) return null;
    final litres = double.tryParse(v('DisplacementL') ?? '');
    final cyl = v('EngineCylinders');
    return VinInfo(
      make: tidyMake(v('Make')!),
      model: v('Model'),
      year: int.tryParse(v('ModelYear') ?? ''),
      trim: v('Trim'),
      engine: [
        if (litres != null) '${litres.toStringAsFixed(1)}L',
        if (cyl != null) '$cyl-cyl',
      ].join(' ').ifEmptyNull,
      fuel: fuelFrom(v('FuelTypePrimary'), v('ElectrificationLevel')),
      gearbox: gearboxFrom(v('TransmissionStyle')),
    );
  }

  static List<String> _sorted(Iterable<String> names) =>
      (names.where((n) => n.isNotEmpty).toSet().toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase())));
}

class VinInfo {
  final String make;
  final String? model, trim, engine, fuel, gearbox;
  final int? year;
  const VinInfo({required this.make, this.model, this.year, this.trim, this.engine, this.fuel, this.gearbox});
}

const fuels = ['Petrol', 'Diesel', 'Hybrid', 'Plug-in hybrid', 'Electric', 'LPG'];
const gearboxes = ['Manual', 'Automatic', 'CVT', 'Dual-clutch'];

/// "MERCEDES-BENZ" -> "Mercedes-Benz", keeping short initialisms like BMW and GMC.
String tidyMake(String raw) {
  const words = {'KIA': 'Kia', 'RAM': 'Ram', 'FIAT': 'Fiat', 'MINI': 'Mini'};
  return raw.trim().split(' ').map((w) {
    if (words.containsKey(w)) return words[w]!;
    if (w.length <= 3) return w;
    return w.split('-').map((p) => p.isEmpty ? p : p[0] + p.substring(1).toLowerCase()).join('-');
  }).join(' ');
}

String? fuelFrom(String? primary, String? electrification) {
  final e = (electrification ?? '').toUpperCase();
  if (e.contains('PHEV')) return 'Plug-in hybrid';
  if (e.contains('HEV')) return 'Hybrid';
  if (e.contains('BEV')) return 'Electric';
  final p = (primary ?? '').toLowerCase();
  if (p.contains('electric')) return 'Electric';
  if (p.contains('diesel')) return 'Diesel';
  if (p.contains('gasoline') || p.contains('petrol')) return 'Petrol';
  if (p.contains('lpg') || p.contains('propane')) return 'LPG';
  return null;
}

String? gearboxFrom(String? style) {
  final s = (style ?? '').toLowerCase();
  if (s.contains('cvt') || s.contains('continuously')) return 'CVT';
  if (s.contains('dual') || s.contains('dct')) return 'Dual-clutch';
  if (s.contains('manual') || s.contains('standard')) return 'Manual';
  if (s.contains('auto')) return 'Automatic';
  return null;
}

extension on String {
  String? get ifEmptyNull => isEmpty ? null : this;
}
