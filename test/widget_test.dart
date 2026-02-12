// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:calculadora_clon/main.dart';

void main() {
  testWidgets('Calculadora muestra 0 inicialmente', (WidgetTester tester) async {
    // Construir la app y renderizar un frame
    await tester.pumpWidget(const CalculadoraApp());

    // Verificar que la calculadora inicia con '0'
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('Calculadora puede sumar números', (WidgetTester tester) async {
    // Construir la app
    await tester.pumpWidget(const CalculadoraApp());

    // Presionar '2'
    await tester.tap(find.text('2'));
    await tester.pump();

    // Presionar '+'
    await tester.tap(find.text('+'));
    await tester.pump();

    // Presionar '3'
    await tester.tap(find.text('3'));
    await tester.pump();

    // Presionar '='
    await tester.tap(find.text('='));
    await tester.pump();

    // Verificar que el resultado es '5'
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('Botón AC reinicia la calculadora', (WidgetTester tester) async {
    // Construir la app
    await tester.pumpWidget(const CalculadoraApp());

    // Presionar '5'
    await tester.tap(find.text('5'));
    await tester.pump();

    // Presionar 'C' (que aparece después de ingresar un número)
    await tester.tap(find.text('C'));
    await tester.pump();

    // Verificar que vuelve a '0'
    expect(find.text('0'), findsOneWidget);
  });
}
