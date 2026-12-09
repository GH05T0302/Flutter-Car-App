class Vehicle {
  final String? id;
  final String make;
  final String model;
  final int year;
  final int mileage;

  const Vehicle({
    this.id,
    required this.make,
    required this.model,
    required this.year,
    required this.mileage,
  });

  String get displayName => '$make $model';

  Map<String, dynamic> toMap() =>
      {'make': make, 'model': model, 'year': year, 'mileage': mileage};

  factory Vehicle.fromMap(Map<String, dynamic> map, String id) => Vehicle(
        id: id,
        make: map['make'] ?? 'Unknown',
        model: map['model'] ?? 'Unknown',
        year: (map['year'] ?? 0) as int,
        mileage: (map['mileage'] ?? 0) as int,
      );

  Vehicle copyWith({String? id, String? make, String? model, int? year, int? mileage}) =>
      Vehicle(
        id: id ?? this.id,
        make: make ?? this.make,
        model: model ?? this.model,
        year: year ?? this.year,
        mileage: mileage ?? this.mileage,
      );
}
