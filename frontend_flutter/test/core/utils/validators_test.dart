import 'package:flutter_test/flutter_test.dart';
import 'package:oasis/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('returns error when value is empty', () {
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email(null), 'Email is required');
    });

    test('returns error when email is invalid', () {
      expect(Validators.email('oasis'), 'Enter a valid email');
      expect(Validators.email('oasis@'), 'Enter a valid email');
    });

    test('returns null for valid emails', () {
      expect(Validators.email('demo@oasis.app'), isNull);
      expect(Validators.email('user.name@oasis.co'), isNull);
    });
  });

  group('Validators.password', () {
    test('enforces minimum length', () {
      expect(
        Validators.password('short', minLength: 8),
        'Password must be at least 8 characters',
      );
    });

    test('accepts valid passwords', () {
      expect(Validators.password('superSecure123'), isNull);
    });
  });

  test('Validators.required uses field name when provided', () {
    expect(Validators.required('', fieldName: 'Email'), 'Email is required');
    expect(Validators.required('value', fieldName: 'Email'), isNull);
  });

  test('Validators.numeric validates number strings', () {
    expect(Validators.numeric('abc'), 'Must be a valid number');
    expect(Validators.numeric('12.5'), isNull);
  });

  test('Validators.minLength and maxLength work together', () {
    expect(Validators.minLength('abc', 5), 'Must be at least 5 characters');
    expect(Validators.maxLength('abcdef', 5), 'Must be at most 5 characters');
    expect(Validators.maxLength('abc', 5), isNull);
  });

  test('Validators.phone allows formatted numbers', () {
    expect(Validators.phone('+33123456789'), isNull);
    expect(Validators.phone('(33) 123'), 'Enter a valid phone number');
  });

  test('Validators.url validates http links', () {
    expect(Validators.url('https://oasis.app'), isNull);
    expect(Validators.url('ftp://oasis.app'), 'Enter a valid URL');
  });

  test('Validators.siret requires 14 digits', () {
    expect(Validators.siret('12345678901234'), isNull);
    expect(Validators.siret('1234'), 'SIRET must be 14 digits');
  });

  test('Validators.vatNumber validates EU format', () {
    expect(Validators.vatNumber('FR12345678901'), isNull);
    expect(Validators.vatNumber('FR'), 'Enter a valid VAT number');
  });
}
