import 'package:constituency_app/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.mobile', () {
    test('accepts a valid 10-digit number', () {
      expect(Validators.mobile('9876543210'), isNull);
    });

    test('rejects empty, short, long and non-digit values', () {
      expect(Validators.mobile(''), isNotNull);
      expect(Validators.mobile('98765'), isNotNull);
      expect(Validators.mobile('98765432101'), isNotNull);
      expect(Validators.mobile('98765abcde'), isNotNull);
    });
  });

  group('Validators.name', () {
    test('accepts a normal name', () {
      expect(Validators.name('Ramesh Patil'), isNull);
    });

    test('rejects empty, too short and numeric names', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('Ab'), isNotNull);
      expect(Validators.name('Ramesh123'), isNotNull);
    });
  });
}