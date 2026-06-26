import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:farma_home/providers/auth_provider.dart';
import 'package:farma_home/screens/auth/register_screen.dart';

void main() {
  Widget buildRegisterScreen({AuthProvider? auth}) {
    return ChangeNotifierProvider<AuthProvider>(
      create: (_) => auth ?? AuthProvider(),
      child: const MaterialApp(
        home: RegisterScreen(),
      ),
    );
  }

  group('RegisterScreen', () {
    testWidgets('shows all form fields', (tester) async {
      await tester.pumpWidget(buildRegisterScreen());

      expect(find.text('Registro'), findsOneWidget);
      expect(find.text('Nombre'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Contrasena (min. 6 caracteres)'), findsOneWidget);
      expect(find.text('Confirmar contrasena'), findsOneWidget);
      expect(find.text('Crear cuenta'), findsOneWidget);
    });

    testWidgets('shows validation errors on empty submit', (tester) async {
      await tester.pumpWidget(buildRegisterScreen());

      await tester.tap(find.text('Crear cuenta'));
      await tester.pumpAndSettle();

      expect(find.text('Nombre es obligatorio'), findsOneWidget);
      expect(find.text('Introduce tu email'), findsOneWidget);
      expect(find.text('Introduce una contrasena'), findsOneWidget);
    });

    testWidgets('shows email validation error', (tester) async {
      await tester.pumpWidget(buildRegisterScreen());

      await tester.enterText(find.byType(TextFormField).at(1), 'bademail');
      await tester.tap(find.text('Crear cuenta'));
      await tester.pumpAndSettle();

      expect(find.text('Email no valido'), findsOneWidget);
    });

    testWidgets('shows password too short error', (tester) async {
      await tester.pumpWidget(buildRegisterScreen());

      await tester.enterText(find.byType(TextFormField).at(2), '123');
      await tester.tap(find.text('Crear cuenta'));
      await tester.pumpAndSettle();

      expect(find.text('Minimo 6 caracteres'), findsOneWidget);
    });

    testWidgets('shows password mismatch error', (tester) async {
      await tester.pumpWidget(buildRegisterScreen());

      await tester.enterText(find.byType(TextFormField).at(2), '123456');
      await tester.enterText(find.byType(TextFormField).at(3), '654321');
      await tester.tap(find.text('Crear cuenta'));
      await tester.pumpAndSettle();

      expect(find.text('Las contrasenas no coinciden'), findsOneWidget);
    });

    testWidgets('password visibility toggle works', (tester) async {
      await tester.pumpWidget(buildRegisterScreen());

      final obscureIcons = find.byIcon(Icons.visibility_off);
      expect(obscureIcons, findsOneWidget);

      await tester.tap(obscureIcons);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });
  });
}
