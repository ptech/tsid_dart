## 0.0.4

- Resolved Error in case of web.
  - Problem was about range of number
  - Resolved by replacing int to BigInt for web [lib/src/tsid_web.dart](tsid_web.dart)
  - Some types are mismatched in tsid_default.dart and tsid_web.dart
    - Probably 'BigInt' will be used instead of 'int' for public methods

## 0.0.5
- Added == Operator for the Tsid Comparison Test
  - [PR#2](https://github.com/goeo1066/tsid_dart/pull/2)

## 0.1.1
- Hash codes of TSIDs created close together are now spread. They crowded a few places of a set or map, which made large ones slow.
- Web: `hashCode` is no longer 0 for every TSID, and `toBytes()` no longer throws.
