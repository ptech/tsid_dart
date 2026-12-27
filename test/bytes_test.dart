import 'package:test/test.dart';
import 'package:tsid_dart/tsid_dart.dart';

void main() {
  test('toBytes gives the eight bytes, highest first, and fromBytes reads them',
      () {
    final tsid = Tsid(BigInt.parse('0123456789ABCDEF', radix: 16));

    final bytes = tsid.toBytes();

    expect(bytes, [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF]);
    expect(Tsid.fromBytes(bytes), tsid);
  });
}
