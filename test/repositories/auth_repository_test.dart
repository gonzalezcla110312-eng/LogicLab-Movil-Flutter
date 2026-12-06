import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:logiclab/repositories/auth_repository.dart';

void main() {
  test('posts credentials and parses the returned session', () async {
    late Uri requestedUri;
    late Map<String, dynamic> requestBody;
    final repository = AuthRepository(
      client: MockClient((request) async {
        requestedUri = request.url;
        requestBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'token': 'test-token',
            'usuario': {'id': 7, 'rol': 'mesero'},
          }),
          200,
        );
      }),
      apiBaseUrl: 'http://127.0.0.1:3001/api',
    );
    addTearDown(repository.close);

    final session = await repository.iniciarSesion(
      usuario: 'mesero@example.com',
      contrasena: 'password',
    );

    expect(requestedUri.path, '/api/usuarios/login');
    expect(requestBody, {
      'email': 'mesero@example.com',
      'password': 'password',
    });
    expect(session.token, 'test-token');
    expect(session.user['rol'], 'mesero');
  });

  test('surfaces an authentication error from the API', () async {
    final repository = AuthRepository(
      client: MockClient(
        (_) async => http.Response('{"error":"Credenciales inválidas"}', 401),
      ),
      apiBaseUrl: 'http://127.0.0.1:3001/api',
    );
    addTearDown(repository.close);

    await expectLater(
      repository.iniciarSesion(usuario: 'wrong', contrasena: 'wrong'),
      throwsA(
        isA<AuthRepositoryException>().having(
          (error) => error.message,
          'message',
          'Credenciales inválidas',
        ),
      ),
    );
  });
}
