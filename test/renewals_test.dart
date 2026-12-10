import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/features/log/receipt_store.dart';
import 'package:ggt_assignment/features/renewals/renewal.dart';
import 'package:ggt_assignment/features/renewals/renewal_provider.dart';
import 'package:ggt_assignment/features/renewals/renewal_repository.dart';

final _full = Renewal(
    id: 'r1', vehicleId: 'c1', title: 'MOT', dueDate: DateTime(2027, 1, 9), everyMonths: 12,
    documentPath: 'u/r1.jpg', billId: 'b1', note: 'Kwik Fit');

class _Repo extends RenewalRepository {
  final removed = <String>[];
  @override
  Stream<List<Renewal>> watch() => Stream.value([_full]);
  @override
  Future<void> remove(String id) async => removed.add(id);
}

class _Photos extends ReceiptStore {
  final deleted = <String>[];
  bool fail = false;
  _Photos() : super('documents');
  @override
  Future<void> delete(String path) async {
    if (fail) throw Exception('offline');
    deleted.add(path);
  }
}

void main() {
  test('round trip', () {
    final m = _full.toMap();
    expect(m['due_date'], '2027-01-09');
    expect(m.containsKey('id'), isFalse);
    final back = Renewal.fromMap({...m, 'id': 'r1'});
    expect([back.id, back.vehicleId, back.title, back.dueDate, back.everyMonths, back.documentPath, back.billId, back.note],
        ['r1', 'c1', 'MOT', DateTime(2027, 1, 9), 12, 'u/r1.jpg', 'b1', 'Kwik Fit']);
  });

  test('blank note saves as null', () {
    expect(Renewal(title: 'MOT', dueDate: DateTime(2027), note: '  ').toMap()['note'], isNull);
  });

  test('next due clamps to month end', () {
    expect(nextDue(DateTime(2027, 1, 31), 1), DateTime(2027, 2, 28));
    expect(nextDue(DateTime(2024, 2, 29), 12), DateTime(2025, 2, 28));
    expect(nextDue(DateTime(2026, 12, 10), 12), DateTime(2027, 12, 10));
    expect(nextDue(DateTime(2026, 1, 1), 120), DateTime(2036, 1, 1));
  });

  test('suggestions follow the region', () {
    final gb = renewalSuggestions('GB'), us = renewalSuggestions('US');
    final gbTitles = gb.map((s) => s.title).toList(), usTitles = us.map((s) => s.title).toList();
    expect(gbTitles, containsAll(['MOT', 'Road tax']));
    expect(usTitles, containsAll(['Inspection', 'Registration']));
    expect(usTitles, isNot(contains('MOT')));
    for (final s in gb) {
      expect(s.everyMonths, switch (s.title) { 'Warranty' => null, 'Driving licence' => 120, _ => 12 });
    }
  });

  Future<(RenewalProvider, _Repo, _Photos)> loaded() async {
    final repo = _Repo(), photos = _Photos();
    final p = RenewalProvider(repo, photos)..bind('u');
    await Future<void>.delayed(Duration.zero);
    return (p, repo, photos);
  }

  test('removing a renewal deletes its photo', () async {
    final (p, repo, photos) = await loaded();
    await p.remove('r1');
    expect(repo.removed, ['r1']);
    expect(photos.deleted, ['u/r1.jpg']);
  });

  test('a failed photo delete still removes the renewal', () async {
    final (p, repo, photos) = await loaded();
    photos.fail = true;
    await p.remove('r1');
    expect(repo.removed, ['r1']);
  });
}
