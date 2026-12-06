import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/platillo.dart';

class PlatillosRepositoryException implements Exception {
  const PlatillosRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PlatillosRepository {
  static const _defaultApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:3001/api',
  );

  PlatillosRepository({http.Client? client, String? apiBaseUrl})
    : _client = client ?? http.Client(),
      _ownsClient = client == null,
      _apiBaseUrl = apiBaseUrl ?? _defaultApiBaseUrl;

  final http.Client _client;
  final bool _ownsClient;
  final String _apiBaseUrl;

  Future<List<Platillo>> obtenerPlatillos() async {
    final baseUrl = _apiBaseUrl.endsWith('/') ? _apiBaseUrl : '$_apiBaseUrl/';
    final baseUri = Uri.tryParse(baseUrl);
    if (baseUri == null ||
        !baseUri.hasAuthority ||
        !const ['http', 'https'].contains(baseUri.scheme)) {
      throw const PlatillosRepositoryException(
        'La URL de la API no es válida.',
      );
    }

    late final http.Response response;
    try {
      response = await _client
          .get(baseUri.resolve('platillos'))
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const PlatillosRepositoryException(
        'La API no respondió en 10 segundos.',
      );
    } on http.ClientException catch (error) {
      throw PlatillosRepositoryException(
        'No se pudo conectar con la API: ${error.message}',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw PlatillosRepositoryException(
        'La API respondió con el estado HTTP ${response.statusCode}.',
      );
    }

    try {
      final payload = jsonDecode(response.body);
      if (payload is! Map<String, dynamic> || payload['exito'] != true) {
        throw const FormatException('Respuesta inesperada de la API.');
      }

      final data = payload['datos'];
      if (data is! List) {
        throw const FormatException('La lista de platillos no es válida.');
      }

      return data
          .map((item) {
            if (item is! Map) {
              throw const FormatException('Un platillo tiene datos inválidos.');
            }
            return Platillo.fromJson(Map<String, dynamic>.from(item));
          })
          .toList(growable: false);
    } on FormatException catch (error) {
      throw PlatillosRepositoryException(
        'No se pudo interpretar la respuesta de la API: ${error.message}',
      );
    }
  }

  Uri? resolverImagen(String? imagenUrl) {
    final path = imagenUrl?.trim();
    if (path == null || path.isEmpty) return null;

    final imageUri = Uri.tryParse(path);
    if (imageUri != null &&
        imageUri.hasAuthority &&
        const ['http', 'https'].contains(imageUri.scheme)) {
      return imageUri;
    }

    final baseUrl = _apiBaseUrl.endsWith('/') ? _apiBaseUrl : '$_apiBaseUrl/';
    final baseUri = Uri.tryParse(baseUrl);
    if (baseUri == null || !baseUri.hasAuthority) return null;

    return baseUri
        .resolve('../')
        .resolve(path.replaceFirst(RegExp(r'^/+'), ''));
  }

  void close() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
