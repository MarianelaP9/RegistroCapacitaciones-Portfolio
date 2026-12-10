import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_flutter/features/auth/views/login_screen.dart';

void main() {
  testWidgets('Pantalla original de acceso muestra los dos campos y permite validar sin red', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Iniciar Sesión'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets('El correo vacío se rechaza antes de contactar servicios', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    final button=find.byType(ElevatedButton).first;
    await tester.ensureVisible(button);await tester.tap(button);await tester.pump();
    expect(find.text('El correo es obligatorio'),findsOneWidget);
  });
  testWidgets('El formato de correo inválido se rechaza antes de contactar servicios', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.enterText(find.byType(TextField).at(0),'sin-arroba');
    final button=find.byType(ElevatedButton).first;
    await tester.ensureVisible(button);await tester.tap(button);await tester.pump();
    expect(find.text('Formato de correo inválido'),findsOneWidget);
  });
  testWidgets('La contraseña corta se rechaza antes de contactar servicios', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.enterText(find.byType(TextField).at(0),'qa@empresa.example.test');
    await tester.enterText(find.byType(TextField).at(1),'abc');
    final button=find.byType(ElevatedButton).first;
    await tester.ensureVisible(button);await tester.tap(button);await tester.pump();
    expect(find.text('Debe tener al menos 6 caracteres'),findsOneWidget);
  });
}
