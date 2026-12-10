class Vehicle {
  final String? id;
  final String make;
  final String model;
  final int year;
  final int mileage; // always km; converted for display (see format.dart)
  final String? vin, trim, engine, fuel, gearbox, plate, colour, nickname;
  final DateTime? createdAt; // read only: the database sets it

  const Vehicle({
    this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.mileage,
    this.vin,
    this.trim,
    this.engine,
    this.fuel,
    this.gearbox,
    this.plate,
    this.colour,
    this.nickname,
    this.createdAt,
  });

  // Stays make + model: tasks keep a copy of this name, so it must not change
  // when a nickname is edited.
  String get displayName => '$make $model';

  Map<String, dynamic> toMap() => {
        'make': make,
        'model': model,
        'year': year,
        'mileage': mileage,
        // Blank details are sent as null so a cleared field is cleared in the database too.
        for (final e in details.entries) e.key: _blankToNull(e.value),
      };

  Map<String, String?> get details => {
        'vin': vin,
        'trim': trim,
        'engine': engine,
        'fuel': fuel,
        'gearbox': gearbox,
        'plate': plate,
        'colour': colour,
        'nickname': nickname,
      };

  factory Vehicle.fromMap(Map<String, dynamic> map, String id) => Vehicle(
        id: id,
        make: map['make'] ?? 'Unknown',
        model: map['model'] ?? 'Unknown',
        year: (map['year'] ?? 0) as int,
        mileage: (map['mileage'] ?? 0) as int,
        vin: map['vin'],
        trim: map['trim'],
        engine: map['engine'],
        fuel: map['fuel'],
        gearbox: map['gearbox'],
        plate: map['plate'],
        colour: map['colour'],
        nickname: map['nickname'],
        createdAt: map['created_at'] == null ? null : DateTime.parse(map['created_at']).toLocal(),
      );

  Vehicle copyWith({String? id, int? mileage}) => Vehicle(
        id: id ?? this.id,
        make: make,
        model: model,
        year: year,
        mileage: mileage ?? this.mileage,
        vin: vin,
        trim: trim,
        engine: engine,
        fuel: fuel,
        gearbox: gearbox,
        plate: plate,
        colour: colour,
        nickname: nickname,
        createdAt: createdAt,
      );
}

String? _blankToNull(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
