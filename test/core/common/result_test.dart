import 'package:flutter_test/flutter_test.dart';
import 'package:flytoall_mobile/core/common/result.dart';

void main() {
  group('Result Type Tests', () {
    test('Success should correctly report state and value', () {
      const result = Success<String, String>('data');
      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.dataOrNull, equals('data'));
      expect(result.errorOrNull, isNull);

      final value = result.fold(
        onSuccess: (data) => 'Success: $data',
        onFailure: (err) => 'Failure: $err',
      );
      expect(value, equals('Success: data'));
    });

    test('Failure should correctly report state and error', () {
      const result = Failure<String, String>('error_msg');
      expect(result.isSuccess, isFalse);
      expect(result.isFailure, isTrue);
      expect(result.dataOrNull, isNull);
      expect(result.errorOrNull, equals('error_msg'));

      final value = result.fold(
        onSuccess: (data) => 'Success: $data',
        onFailure: (err) => 'Failure: $err',
      );
      expect(value, equals('Failure: error_msg'));
    });
  });
}
