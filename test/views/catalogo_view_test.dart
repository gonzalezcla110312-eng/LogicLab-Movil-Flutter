import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logiclab/controllers/platillos_controller.dart';
import 'package:logiclab/repositories/platillos_repository.dart';
import 'package:logiclab/views/catalogo_view.dart';

void main() {
  testWidgets('renders and filters dishes loaded from the API', (tester) async {
    final controller = PlatillosController(
      PlatillosRepository(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'exito': true,
              'datos': [
                {
                  'id': 1,
                  'nombre': 'Sopa',
                  'descripcion': 'Sopa del día',
                  'precio': 12000,
                  'categoria_id': 1,
                  'categoria_nombre': 'Corriente',
                  'imagen_url': null,
                },
                {
                  'id': 2,
                  'nombre': 'Limonada',
                  'descripcion': 'Natural',
                  'precio': 7000,
                  'categoria_id': 4,
                  'categoria_nombre': 'Bebidas',
                  'imagen_url': null,
                },
              ],
            }),
            200,
          ),
        ),
        apiBaseUrl: 'http://127.0.0.1:3001/api',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: CatalogoView(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sopa'), findsOneWidget);
    expect(find.text('Limonada'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('filter-bebidas')));
    await tester.pumpAndSettle();

    expect(find.text('Sopa'), findsNothing);
    expect(find.text('Limonada'), findsOneWidget);
  });
}
