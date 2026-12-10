import 'package:flutter_test/flutter_test.dart';
import 'package:ggt_assignment/features/log/log_entry.dart';
import 'package:ggt_assignment/features/log/log_provider.dart';
import 'package:ggt_assignment/features/log/log_repository.dart';
import 'package:ggt_assignment/features/log/receipt_store.dart';

class _Repo extends LogRepository {
  final removed = <String>[];
  @override
  Stream<List<LogEntry>> watch() => Stream.value([
        LogEntry(id: 'e1', vehicleId: 'c1', kind: LogKind.fuel, date: DateTime(2026), amount: 50, receiptPath: 'u/e1.jpg'),
        LogEntry(id: 'e2', vehicleId: 'c1', kind: LogKind.fuel, date: DateTime(2026), amount: 50),
      ]);
  @override
  Future<void> remove(String id) async => removed.add(id);
}

class _Photos extends ReceiptStore {
  final deleted = <String>[];
  bool fail = false;
  @override
  Future<void> delete(String path) async {
    if (fail) throw Exception('offline');
    deleted.add(path);
  }
}

Future<(LogProvider, _Repo, _Photos)> _loaded() async {
  final repo = _Repo(), photos = _Photos();
  final p = LogProvider(repo, photos)..bind('u');
  await Future<void>.delayed(Duration.zero);
  return (p, repo, photos);
}

void main() {
  test('deleting an entry deletes its receipt photo', () async {
    final (p, repo, photos) = await _loaded();
    await p.remove('e1');
    expect(repo.removed, ['e1']);
    expect(photos.deleted, ['u/e1.jpg']);
  });

  test('an entry without a photo deletes nothing from storage', () async {
    final (p, _, photos) = await _loaded();
    await p.remove('e2');
    expect(photos.deleted, isEmpty);
  });

  test('a failed photo delete still deletes the entry', () async {
    final (p, repo, photos) = await _loaded();
    photos.fail = true;
    await p.remove('e1');
    expect(repo.removed, ['e1']);
  });

  test('a held entry is hidden until released', () async {
    final (p, _, _) = await _loaded();
    p.hold('e1', true);
    expect(p.entries.map((e) => e.id), ['e2']);
    p.hold('e1', false);
    expect(p.entries.length, 2);
  });
}
