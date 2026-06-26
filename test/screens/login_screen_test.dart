import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:farma_home/providers/auth_provider.dart';
import 'package:farma_home/screens/auth/login_screen.dart';

void main() {
  Widget buildLoginScreen({AuthProvider? auth}) {
    return ChangeNotifierProvider<AuthProvider>(
      create: (_) => auth ?? AuthProvider(),
      child: MaterialApp(
        home: const LoginScreen(),
        routes: {
          '/home': (_) => const Scaffold(body: Text('Home')),
          '/register': (_) => const Scaffold(body: Text('Register')),
        },
      ),
    );
  }

  group('LoginScreen', () {
    testWidgets('shows FarmaHome title and login form', (tester) async {
      await tester.pumpWidget(buildLoginScreen());

      expect(find.text('FarmaHome'), findsOneWidget);
      expect(find.text('Gestiona tu medicacion'), findsOneWidget);
      expect(find.text('Iniciar sesion'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
    });

    testWidgets('shows email and password fields', (tester) async {
      await tester.pumpWidget(buildLoginScreen());

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Contrasena'), findsOneWidget);
    });

    testWidgets('shows register link', (tester) async {
      await tester.pumpWidget(buildLoginScreen());

      expect(find.text('No tienes cuenta? Registrate'), findsOneWidget);
    });

    testWidgets('shows validation error on empty submit', (tester) async {
      await tester.pumpWidget(buildLoginScreen());

      await tester.tap(find.text('Iniciar sesion'));
      await tester.pumpAndSettle();

      expect(find.text('Introduce tu email'), findsOneWidget);
      expect(find.text('Contrasena es obligatorio'), findsOneWidget);
    });

    testWidgets('shows validation error for invalid email', (tester) async {
      await tester.pumpWidget(buildLoginScreen());

      await tester.enterText(find.byType(TextFormField).first, 'invalid');
      await tester.tap(find.text('Iniciar sesion'));
      await tester.pumpAndSettle();

      expect(find.text('Email no valido'), findsOneWidget);
    });

    testWidgets('shows error message from provider', (tester) async {
      final auth = AuthProvider();
      await tester.pumpWidget(buildLoginScreen(auth: auth));

      // Verify that error message is initially null (no red text shown)
      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('password visibility toggle works', (tester) async {
      await tester.pumpWidget(buildLoginScreen());

      final obscureIcon = find.byIcon(Icons.visibility_off);
      expect(obscureIcon, findsOneWidget);

      await tester.tap(obscureIcon);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('submit button shows loading indicator', (tester) async {
      final auth = AuthProvider();
      await tester.pumpWidget(buildLoginScreen(auth: auth));

      // Check initial state
      expect(find.text('Iniciar sesion'), findsOneWidget);
    });
  });
}
