import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';
import 'package:ggt_assignment/features/vehicles/vpic.dart';

void main() {
  tearDown(() {
    Fmt.units = Units.km;
    Fmt.reminders = true;
    Fmt.leadDays = 7;
  });

  test('reminder wording follows the settings', () {
    expect(reminderNote(), "I'll remind you a week before it's due.");
    Fmt.leadDays = 1;
    expect(reminderNote(), "I'll remind you a day before it's due.");
    Fmt.reminders = false;
    expect(reminderNote(), 'Reminders are off in Settings.');
  });

  test('distance shows stored km in the chosen unit and converts input back', () {
    expect(distance(85000), '85,000 km');
    Fmt.units = Units.miles;
    expect(distance(85000), '52,817 mi');
    expect(fromDisplay(52817), closeTo(85000, 1)); // why the forms only convert edited values
  });

  test('tidyMake title-cases names but keeps initialisms', () {
    expect(tidyMake('MERCEDES-BENZ'), 'Mercedes-Benz');
    expect(tidyMake('ALFA ROMEO'), 'Alfa Romeo');
    expect(tidyMake('BMW'), 'BMW');
    expect(tidyMake('KIA'), 'Kia');
  });

  test('vPIC fuel and gearbox map to the app choices', () {
    expect(fuelFrom('Gasoline', 'HEV (Hybrid Electric Vehicle)'), 'Hybrid');
    expect(fuelFrom('Gasoline', 'PHEV (Plug-in Hybrid Electric Vehicle)'), 'Plug-in hybrid');
    expect(fuelFrom('Diesel', null), 'Diesel');
    expect(gearboxFrom('Continuously Variable Transmission (CVT)'), 'CVT');
    expect(gearboxFrom('Manual/Standard'), 'Manual');
    for (final f in [fuelFrom('Electric', null), gearboxFrom('Automatic')]) {
      expect([...fuels, ...gearboxes], contains(f));
    }
  });

  test('blank car details are sent as null so clearing a field clears it', () {
    final m = const Vehicle(make: 'Honda', model: 'Jazz', year: 2015, mileage: 1, plate: '  ').toMap();
    expect(m['plate'], isNull);
    expect(m.containsKey('vin'), isTrue);
  });
}
