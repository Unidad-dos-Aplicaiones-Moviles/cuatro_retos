import 'package:cuatro_retos/main.dart';
import 'package:cuatro_retos/retos/gatos/pantalla_gatos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la pantalla de inicio muestra los 4 retos', (tester) async {
    await tester.pumpWidget(const CuatroRetosApp());

    expect(find.textContaining('Recomendador de películas'), findsOneWidget);
    expect(find.textContaining('Memes de gatos'), findsOneWidget);
    expect(find.textContaining('Clima minimalista'), findsOneWidget);
    expect(find.textContaining('Convertidor de criptomonedas'), findsOneWidget);
  });

  testWidgets('el reto de gatos muestra la URL que cambia con el filtro', (tester) async {
    // Pantalla alta para que quepan la imagen, los filtros y la URL.
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: PantallaGatos()));

    expect(find.textContaining('https://cataas.com/cat'), findsOneWidget);
    await tester.tap(find.text('Blanco y negro'));
    await tester.pump();
    expect(find.textContaining('filter=mono'), findsOneWidget);
  });
}
