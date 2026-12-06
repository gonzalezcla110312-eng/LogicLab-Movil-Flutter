import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/auth_session.dart';

class AuthRepositoryException implements Exception {
  const AuthRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  static const _defaultApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:3001/api',
  );

  AuthRepository({http.Client? client, String? apiBaseUrl})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _apiBaseUrl = apiBaseUrl ?? _defaultApiBaseUrl;

  final http.Client _client;
  final bool _ownsClient;
  final String _apiBaseUrl;

  Future<AuthSession> iniciarSesion({
    required String usuario,
    required String contrasena,
  }) async {
    final baseUrl = _apiBaseUrl.endsWith('/') ? _apiBaseUrl : '$_apiBaseUrl/';
    final baseUri = Uri.tryParse(baseUrl);
    if (baseUri == null ||
        !baseUri.hasAuthority ||
        !const ['http', 'https'].contains(baseUri.scheme)) {
      throw const AuthRepositoryException('La URL de la API no es válida.');
    }

    late final http.Response response;
    try {
      response = await _client
          .post(
            baseUri.resolve('usuarios/login'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'email': usuario, 'password': contrasena}),
          )
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const AuthRepositoryException(
        'La API no respondió en 10 segundos.',
      );
    } on http.ClientException catch (error) {
      throw AuthRepositoryException(
        'No se pudo conectar con la API: ${error.message}',
      );
    }

    final payload = _decodeResponse(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = payload is Map<String, dynamic>
          ? payload['error']?.toString()
          : null;
      throw AuthRepositoryException(
        message ??
            'La API respondió con el estado HTTP ${response.statusCode}.',
      );
    }

    if (payload is! Map<String, dynamic>) {
      throw const AuthRepositoryException(
        'La API devolvió una respuesta inesperada.',
      );
    }

    final token = payload['token'];
    final user = payload['usuario'];
    if (token is! String || user is! Map) {
      throw const AuthRepositoryException(
        'La respuesta de inicio de sesión está incompleta.',
      );
    }

    return AuthSession(
      token: token,
      user: Map<String, dynamic>.unmodifiable(Map<String, dynamic>.from(user)),
    );
  }

  Object? _decodeResponse(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw const AuthRepositoryException(
        'La API devolvió una respuesta JSON inválida.',
      );
    }
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
