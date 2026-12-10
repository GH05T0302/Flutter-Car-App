import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/core/format.dart';
import 'package:ggt_assignment/features/vehicles/vehicle.dart';
import 'package:ggt_assignment/features/vehicles/vpic.dart';

void main() {
  tearDown(() {
    Fmt.units = Units.km;
    Fmt.reminders = true;
    Fmt.leadDays = 7;
    Fmt.currency = '£';
    Fmt.volume = Volume.litres;
  });

  test('money shows the currency symbol with two decimals', () {
    expect(money(54.1), '£54.10');
    expect(money(1234.5), '£1,234.50');
  });

  test('volume converts UK gallons to litres', () {
    Fmt.volume = Volume.ukGallons;
    expect(volumeFromDisplay(1), closeTo(4.54609, 1e-6));
    expect(volumeToDisplay(4.54609), closeTo(1, 1e-6));
  });

  test('fuel economy follows distance and volume units', () {
    expect(fuelEconomy(31, 500), '6.2 L/100 km');
    Fmt.units = Units.miles;
    Fmt.volume = Volume.ukGallons;
    expect(fuelEconomy(31, 500), '45.6 mpg');
    Fmt.volume = Volume.usGallons;
    expect(fuelEconomy(31, 500), '37.9 mpg');
    expect(fuelEconomy(31, 0), isNull);
  });

  test('charge economy in km or miles per kWh', () {
    expect(chargeEconomy(41, 250), '6.1 km/kWh');
    Fmt.units = Units.miles;
    expect(chargeEconomy(41, 250), '3.8 mi/kWh');
    expect(chargeEconomy(0, 250), isNull);
  });

  test('regional defaults', () {
    final gb = regionDefaults('GB');
    expect((gb.currency, gb.volume, gb.units), ('£', Volume.ukGallons, Units.miles));
    final us = regionDefaults('US');
    expect((us.currency, us.volume, us.units), (r'$', Volume.usGallons, Units.miles));
    expect(regionDefaults('DE').currency, '€');
    expect(regionDefaults('DE').volume, Volume.litres);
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

  test('numbers typed with commas', () {
    expect(parseNumber('38.2'), 38.2);
    expect(parseNumber('12,5'), 12.5);
    expect(parseNumber('1,250'), 1250);
    expect(parseNumber('1,250.50'), 1250.5);
    expect(parseNumber(' 54.10 '), 54.1);
    expect(parseNumber('1.250.00'), isNull);
    expect(parseNumber('abc'), isNull);
  });
}
