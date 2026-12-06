import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logiclab/models/platillo.dart';
import 'package:logiclab/repositories/platillos_repository.dart';

void main() {
  test('requests the public endpoint and parses the dish model', () async {
    late Uri requestedUri;
    final repository = PlatillosRepository(
      client: MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode({
            'exito': true,
            'datos': [
              {
                'id': 42,
                'nombre': 'Bandeja',
                'descripcion': 'Especial de la casa',
                'precio': '25000.00',
                'categoria_id': 3,
                'categoria_nombre': 'Especiales',
                'imagen_url': '/uploads/bandeja.jpg',
              },
            ],
          }),
          200,
        );
      }),
      apiBaseUrl: 'http://127.0.0.1:3001/api',
    );
    addTearDown(repository.close);

    final dishes = await repository.obtenerPlatillos();

    expect(requestedUri.path, '/api/platillos');
    expect(dishes, hasLength(1));
    expect(dishes.single, isA<Platillo>());
    expect(dishes.single.nombre, 'Bandeja');
    expect(dishes.single.precio, 25000);
    expect(
      repository.resolverImagen(dishes.single.imagenUrl).toString(),
      'http://127.0.0.1:3001/uploads/bandeja.jpg',
    );
  });

  test('reports an unsuccessful API response', () async {
    final repository = PlatillosRepository(
      client: MockClient((_) async => http.Response('{"exito":false}', 503)),
      apiBaseUrl: 'http://127.0.0.1:3001/api',
    );
    addTearDown(repository.close);

    await expectLater(
      repository.obtenerPlatillos(),
      throwsA(isA<PlatillosRepositoryException>()),
    );
  });
}
