import 'package:flutter_test/flutter_test.dart';
import 'package:letsplay/services/input_validation.dart';

void main() {
  group('Customer email validation', () {
    test('rejects empty and whitespace-only input', () {
      expect(InputValidation.emailError(''), isNotNull);
      expect(InputValidation.emailError('   '), isNotNull);
    });

    test('rejects malformed email addresses', () {
      for (final email in ['plain-address', 'a@', '@example.com', 'a b@x.com']) {
        expect(InputValidation.emailError(email), isNotNull, reason: email);
      }
    });

    test('accepts a well-formed email with surrounding whitespace', () {
      expect(InputValidation.emailError('  customer@example.com  '), isNull);
    });
  });

  group('Customer password presence validation', () {
    test('rejects empty and whitespace-only passwords', () {
      expect(InputValidation.passwordError(''), isNotNull);
      expect(InputValidation.passwordError('   '), isNotNull);
      expect(InputValidation.passwordError('12345'), isNotNull);
    });

    test('accepts non-empty password input', () {
      expect(InputValidation.passwordError('123456'), isNull);
    });

    test('password confirmation must be present and match', () {
      expect(InputValidation.confirmationError('123456', ''), isNotNull);
      expect(InputValidation.confirmationError('123456', '654321'), isNotNull);
      expect(InputValidation.confirmationError('123456', '123456'), isNull);
    });
  });
}
