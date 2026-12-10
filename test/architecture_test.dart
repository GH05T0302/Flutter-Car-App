import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// Layering rules from docs/ARCHITECTURE.md, checked on the source itself.
void main() {
  Iterable<File> dart(String dir) =>
      Directory(dir).listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  String imports(File f) => f.readAsLinesSync().where((l) => l.startsWith('import ')).join('\n');

  test('core never imports a feature or main.dart', () {
    final bad = dart('lib/core').where((f) => RegExp(r"ggt_assignment/(features/|main\.dart)").hasMatch(imports(f)));
    expect(bad.map((f) => f.path), isEmpty);
  });

  test('no feature imports main.dart', () {
    final bad = dart('lib/features').where((f) => imports(f).contains('ggt_assignment/main.dart'));
    expect(bad.map((f) => f.path), isEmpty);
  });

  test('screens and widgets reach Supabase only through repositories and auth', () {
    final allowed = RegExp(r'(_repository|_service|_provider|receipt_store)\.dart$');
    final bad = dart('lib/features').where((f) {
      final name = f.uri.pathSegments.last;
      return !allowed.hasMatch(name) && RegExp(r"core/supabase\.dart|package:supabase_flutter").hasMatch(imports(f));
    });
    expect(bad.map((f) => f.uri.pathSegments.last), isEmpty);
  });

  test('features depend on each other one way only', () {
    final edges = <String, Set<String>>{};
    for (final f in dart('lib/features')) {
      final from = f.uri.pathSegments[f.uri.pathSegments.indexOf('features') + 1];
      for (final m in RegExp(r'ggt_assignment/features/(\w+)/').allMatches(imports(f))) {
        if (m[1] != from) (edges[from] ??= {}).add(m[1]!);
      }
    }
    Set<String> reach(String a) {
      final seen = <String>{}, todo = [...?edges[a]];
      while (todo.isNotEmpty) {
        final n = todo.removeLast();
        if (seen.add(n)) todo.addAll(edges[n] ?? {});
      }
      return seen;
    }
    final cycles = [for (final a in edges.keys) if (reach(a).contains(a)) a]..sort();
    expect(cycles, isEmpty, reason: 'features on an import cycle');
  });
}
