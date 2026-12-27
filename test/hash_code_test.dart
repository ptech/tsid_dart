import 'dart:math';

import 'package:test/test.dart';
import 'package:tsid_dart/tsid_dart.dart';

const count = 50000;
const onWeb = bool.fromEnvironment('dart.library.js_interop');

/// Packs the numbers as the default factory does.
Tsid tsidOf(int time, {int node = 577, required int counter}) =>
    Tsid((BigInt.from(time) << 22) | BigInt.from((node << 12) | counter));

List<Tsid> created(Tsid Function(int i, int counter) create) {
  final random = Random(1);
  return [for (var i = 0; i < count; i++) create(i, random.nextInt(4096))];
}

void main() {
  const start = 220000000000;

  final cases = {
    '1 ms apart': created((i, counter) => tsidOf(start + i, counter: counter)),
    '5 ms apart':
        created((i, counter) => tsidOf(start + i * 5, counter: counter)),
    'made in one burst':
        created((i, _) => tsidOf(start + i ~/ 500, counter: i % 4096)),
    'made by 20 nodes at once': created((i, counter) =>
        tsidOf(start + i ~/ 20, node: i % 20 * 51, counter: counter)),
    'with small numbers': created((i, _) => Tsid(BigInt.from(i))),
  };

  cases.forEach((name, tsids) {
    test('hash codes of TSIDs $name are spread and differ', () {
      final hashes = [for (final tsid in tsids) tsid.hashCode];

      // The VM finds an entry of a map this large by the low 17 bits. Random
      // hash codes would use about 41,500 of these places.
      if (!onWeb) {
        expect({for (final hash in hashes) hash & 0x1ffff}.length,
            greaterThan(39000));
      }
      expect(hashes.toSet().length, onWeb ? greaterThan(count - 100) : count);
      expect(hashes.reduce(min), isNonNegative);
    });
  });

  test('the highest bit counts in the hash code', () {
    expect(Tsid(BigInt.one << 62).hashCode, isNot(Tsid(BigInt.zero).hashCode));
  });

  test('equal TSIDs have equal hash codes', () {
    for (final tsid in [
      Tsid(BigInt.zero),
      Tsid(BigInt.from(4096)),
      tsidOf(start, counter: 7),
      Tsid((BigInt.one << 63) - BigInt.one),
    ]) {
      for (final same in [
        Tsid.fromNumber(tsid.toLong()),
        Tsid.fromString(tsid.toString()),
        Tsid.fromBytes(tsid.toBytes()),
      ]) {
        expect(same, tsid);
        expect(same.hashCode, tsid.hashCode);
      }
    }
  });
}
