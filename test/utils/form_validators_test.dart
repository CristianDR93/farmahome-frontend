import 'package:flutter_test/flutter_test.dart';
import 'package:farma_home/utils/form_validators.dart';

void main() {
  group('FormValidators.email', () {
    test('returns error when null', () {
      expect(FormValidators.email(null), 'Introduce tu email');
    });

    test('returns error when empty', () {
      expect(FormValidators.email(''), 'Introduce tu email');
    });

    test('returns error when no @', () {
      expect(FormValidators.email('userexample.com'), 'Email no valido');
    });

    test('returns error when no dot', () {
      expect(FormValidators.email('user@com'), 'Email no valido');
    });

    test('returns null for valid email', () {
      expect(FormValidators.email('user@example.com'), isNull);
    });
  });

  group('FormValidators.password', () {
    test('returns error when null', () {
      expect(FormValidators.password(null), 'Introduce una contrasena');
    });

    test('returns error when empty', () {
      expect(FormValidators.password(''), 'Introduce una contrasena');
    });

    test('returns error when less than 6 chars', () {
      expect(FormValidators.password('abc'), 'Minimo 6 caracteres');
    });

    test('returns null for 6 chars', () {
      expect(FormValidators.password('123456'), isNull);
    });

    test('returns null for longer password', () {
      expect(FormValidators.password('myLongPass'), isNull);
    });
  });

  group('FormValidators.confirmPassword', () {
    test('returns error when mismatch', () {
      expect(FormValidators.confirmPassword('abc', 'xyz'), 'Las contrasenas no coinciden');
    });

    test('returns null when match', () {
      expect(FormValidators.confirmPassword('same', 'same'), isNull);
    });
  });

  group('FormValidators.required', () {
    test('returns error when null', () {
      expect(FormValidators.required(null), 'Este campo es obligatorio');
    });

    test('returns error when empty', () {
      expect(FormValidators.required(''), 'Este campo es obligatorio');
    });

    test('returns custom field name', () {
      expect(FormValidators.required(null, 'Nombre'), 'Nombre es obligatorio');
    });

    test('returns null for valid value', () {
      expect(FormValidators.required('hello'), isNull);
    });
  });

  group('FormValidators.number', () {
    test('returns error when null', () {
      expect(FormValidators.number(null), 'Este campo es obligatorio');
    });

    test('returns error when not a number', () {
      expect(FormValidators.number('abc'), 'Este campo debe ser un numero');
    });

    test('returns error for decimal', () {
      expect(FormValidators.number('3.14'), 'Este campo debe ser un numero');
    });

    test('returns null for valid int', () {
      expect(FormValidators.number('42'), isNull);
    });

    test('returns null for zero', () {
      expect(FormValidators.number('0'), isNull);
    });
  });

  group('FormValidators.positiveInt', () {
    test('returns error when null', () {
      expect(FormValidators.positiveInt(null), 'Este campo es obligatorio');
    });

    test('returns error for zero', () {
      expect(FormValidators.positiveInt('0'), 'Este campo debe ser un numero positivo');
    });

    test('returns error for negative', () {
      expect(FormValidators.positiveInt('-5'), 'Este campo debe ser un numero positivo');
    });

    test('returns error for non-number', () {
      expect(FormValidators.positiveInt('abc'), 'Este campo debe ser un numero positivo');
    });

    test('returns null for 1', () {
      expect(FormValidators.positiveInt('1'), isNull);
    });

    test('returns null for large number', () {
      expect(FormValidators.positiveInt('999'), isNull);
    });

    test('uses custom field name', () {
      expect(FormValidators.positiveInt('0', 'Cantidad'), 'Cantidad debe ser un numero positivo');
    });
  });
}
