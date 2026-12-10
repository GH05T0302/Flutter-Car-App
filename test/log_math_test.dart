import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_math.dart';
import 'package:ggt_assignment/features/service_history/service_log.dart';

LogEntry _bill(DateTime start, Repeat? every, {DateTime? until, double amount = 41.4, String car = 'c1'}) =>
    LogEntry(vehicleId: car, kind: LogKind.bill, date: start, amount: amount, repeatEvery: every, repeatUntil: until);

LogEntry _fuel(double litres, int? km, {bool full = true, double amount = 50, String car = 'c1', DateTime? on}) =>
    LogEntry(
        vehicleId: car, kind: LogKind.fuel, date: on ?? DateTime(2026, 12, 1), amount: amount,
        quantity: litres, odometer: km, fullTank: full);

LogEntry _charge(double kWh, int km) =>
    LogEntry(vehicleId: 'c1', kind: LogKind.charge, date: DateTime(2026, 12, 1), amount: 10, quantity: kWh, odometer: km);

ServiceLog _service(DateTime done, double? cost, {String car = 'c1'}) => ServiceLog(
    task: 'Oil change', vehicleId: car, vehicleName: 'X', mileage: 0, dueDate: done, completedDate: done, cost: cost);

void main() {
  test('renewal price starts at the first payment on or after the old expiry', () {
    final bill = LogEntry(vehicleId: 'c1', kind: LogKind.bill, date: DateTime(2026, 1, 1), amount: 40,
        repeatEvery: Repeat.month);
    expect(renewalPriceStart(bill, DateTime(2026, 6, 10)), DateTime(2026, 7, 1));
    expect(renewalPriceStart(bill, DateTime(2026, 6, 1)), DateTime(2026, 6, 1));
    expect(renewalPriceStart(bill.copyWith(repeatUntil: DateTime(2026, 5, 31)), DateTime(2026, 6, 1)), isNull);
  });

  group('occurrences', () {
    test('monthly from the 31st lands on the last day of shorter months', () {
      expect(occurrences(_bill(DateTime(2026, 1, 31), Repeat.month), DateTime(2026, 1, 1), DateTime(2026, 5, 1)),
          [DateTime(2026, 1, 31), DateTime(2026, 2, 28), DateTime(2026, 3, 31), DateTime(2026, 4, 30)]);
    });

    test('monthly stops at its end date', () {
      final e = _bill(DateTime(2026, 1, 10), Repeat.month, until: DateTime(2026, 3, 15));
      expect(occurrences(e, DateTime(2026, 1, 1), DateTime(2027, 1, 1)).length, 3);
    });

    test('yearly from 29 February falls on 28 February in a normal year', () {
      expect(occurrences(_bill(DateTime(2024, 2, 29), Repeat.year), DateTime(2025, 1, 1), DateTime(2026, 1, 1)),
          [DateTime(2025, 2, 28)]);
    });

    test('a one-off entry occurs once, only inside the range', () {
      final e = _bill(DateTime(2026, 12, 8), null);
      expect(occurrences(e, DateTime(2026, 12, 1), DateTime(2027, 1, 1)), [DateTime(2026, 12, 8)]);
      expect(occurrences(e, DateTime(2026, 11, 1), DateTime(2026, 12, 1)), isEmpty);
    });
  });

  group('fuel economy', () {
    test('full to full, counting the partial fill in between', () {
      expect(fuelEconomyKm([_fuel(40, 1000), _fuel(20, 1300, full: false), _fuel(30, 1500)]), closeTo(0.1, 1e-9));
    });

    test('a single full fill gives no economy', () {
      expect(fuelEconomyKm([_fuel(40, 1000), _fuel(20, 1300, full: false)]), isNull);
    });

    test('fills without an odometer reading are ignored', () {
      expect(fuelEconomyKm([_fuel(40, 1000), _fuel(25, null), _fuel(30, 1500)]), closeTo(0.06, 1e-9));
    });
  });

  test('charge economy uses the energy after the first reading', () {
    expect(chargeKwhPerKm([_charge(41, 1000), _charge(30, 1200)]), closeTo(0.15, 1e-9));
    expect(chargeKwhPerKm([_charge(41, 1000)]), isNull);
  });

  test('a month total adds fill-ups, repeating bills and service costs for one car', () {
    final entries = [
      _fuel(38, 99410, amount: 54.10, on: DateTime(2026, 12, 8)),
      _bill(DateTime(2026, 6, 1), Repeat.month),
      _fuel(30, 5000, amount: 99, car: 'c2', on: DateTime(2026, 12, 9)),
    ];
    final services = [_service(DateTime(2026, 12, 5), 69), _service(DateTime(2026, 12, 6), null)];
    expect(
        totalFor(entries: entries, services: services, vehicleId: 'c1', from: DateTime(2026, 12, 1), to: DateTime(2027, 1, 1)),
        closeTo(164.50, 1e-9));
    expect(totalFor(entries: entries, services: services, from: DateTime(2026, 12, 1), to: DateTime(2027, 1, 1)),
        closeTo(263.50, 1e-9));
  });

  test('cost per km needs readings at least 100 km apart', () {
    final now = DateTime(2026, 12, 10);
    expect(costPerKm([_fuel(10, 1000, amount: 250), _fuel(10, 1050, amount: 250)], [], 'c1', now), isNull);
    expect(costPerKm([_fuel(10, 1000, amount: 250), _fuel(10, 2000, amount: 250)], [], 'c1', now), closeTo(0.5, 1e-9));
  });

  test('monthly average divides the last 12 months by months the car has been in the app', () {
    final now = DateTime(2026, 12, 10);
    final entries = [_fuel(10, 1000, amount: 300)];
    expect(monthlyAverage(entries, [], 'c1', DateTime(2026, 11, 20), now), closeTo(150, 1e-9));
    expect(monthlyAverage(entries, [], 'c1', DateTime(2020, 1, 1), now), closeTo(25, 1e-9));
  });

  test('the next payment of a monthly bill from the 31st', () {
    expect(nextOccurrence(_bill(DateTime(2026, 1, 31), Repeat.month), DateTime(2026, 2, 10)), DateTime(2026, 2, 28));
    expect(nextOccurrence(_bill(DateTime(2026, 1, 31), Repeat.month), DateTime(2026, 1, 5)), DateTime(2026, 1, 31));
  });

  test('an ended bill has no next payment', () {
    final e = _bill(DateTime(2026, 1, 10), Repeat.month, until: DateTime(2026, 3, 15));
    expect(nextOccurrence(e, DateTime(2026, 12, 1)), isNull);
  });

  test('a new price on a bill from the 31st starts on a 31st, keeping its day', () {
    final e = _bill(DateTime(2026, 1, 31), Repeat.month);
    expect(priceChangeStart(e, DateTime(2026, 2, 10)), DateTime(2026, 3, 31));
    expect(priceChangeStart(_bill(DateTime(2026, 1, 1), Repeat.month), DateTime(2026, 2, 10)), DateTime(2026, 3, 1));
  });

  test('monthly average counts back to the first payment when it is older than the car', () {
    final now = DateTime(2026, 12, 10);
    final entries = [_bill(DateTime(2026, 6, 10), Repeat.month)]; // Jun..Dec: 7 payments
    expect(monthlyAverage(entries, [], 'c1', now, now), closeTo(41.4, 1e-9));
  });

  test('a mistyped low odometer is ignored for economy and cost per km', () {
    final fills = [
      _fuel(40, 83000, on: DateTime(2026, 11, 1), amount: 300),
      _fuel(40, 83500, on: DateTime(2026, 11, 20), amount: 300),
      _fuel(40, 8420, on: DateTime(2026, 12, 5), amount: 300), // meant 84,200
    ];
    expect(fuelEconomyKm(fills), closeTo(40 / 500, 1e-9));
    expect(costPerKm(fills, [], 'c1', DateTime(2026, 12, 10)), closeTo(900 / 500, 1e-9));
  });
}
