import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';
import '../errors/failures.dart';
import 'secure_storage.dart';

/// Client HTTP centralisé.
///
/// Responsabilités :
/// - Injections automatiques du header `Authorization: Bearer <token>`.
/// - Timeout unifié (30 s par défaut).
/// - Décodage JSON + traduction des erreurs HTTP en [Failure] typés.
/// - Logging léger en debug uniquement.
class ApiClient {
  ApiClient({http.Client? httpClient, SecureStorage? storage})
      : _http = httpClient ?? http.Client(),
        _storage = storage ?? SecureStorage();

  final http.Client _http;
  final SecureStorage _storage;
  String? _bearerToken;

  /// Injecte le token (appelé par [AuthProvider] après login).
  void setBearerToken(String? token) {
    _bearerToken = token;
  }

  Map<String, String> _defaultHeaders({bool jsonBody = false}) {
    return {
      'Accept': 'application/json',
      if (jsonBody) 'Content-Type': 'application/json',
      if (_bearerToken != null) 'Authorization': 'Bearer $_bearerToken',
    };
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = Uri.parse(AppConstants.apiBaseUrl);
    final fullPath = base.path.endsWith('/')
        ? '${base.path}${path.startsWith('/') ? path.substring(1) : path}'
        : '${base.path}${path.startsWith('/') ? path : '/$path'}';
    return base.replace(
      path: fullPath,
      queryParameters: query?.map((k, v) => MapEntry(k, '$v')),
    );
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    return _send(() => _http.get(_uri(path, query), headers: _defaultHeaders()));
  }

  Future<dynamic> post(String path, {Object? body}) async {
    return _send(() => _http.post(
          _uri(path),
          headers: _defaultHeaders(jsonBody: true),
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<dynamic> put(String path, {Object? body}) async {
    return _send(() => _http.put(
          _uri(path),
          headers: _defaultHeaders(jsonBody: true),
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    return _send(() => _http.patch(
          _uri(path),
          headers: _defaultHeaders(jsonBody: true),
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<dynamic> delete(String path) async {
    return _send(() => _http.delete(_uri(path), headers: _defaultHeaders()));
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response =
          await request().timeout(AppConstants.apiTimeout);
      return _handle(response);
    } on SocketException {
      throw const NetworkFailure();
    } on TimeoutException {
      throw const NetworkFailure('Délai d\'attente dépassé.');
    } on http.ClientException catch (e) {
      throw NetworkFailure(e.message);
    }
  }

  dynamic _handle(http.Response response) {
    final status = response.statusCode;
    final body = response.body.isEmpty
        ? null
        : jsonDecode(response.body) as Map<String, dynamic>?;

    if (status >= 200 && status < 300) {
      return body;
    }

    final message = body?['message'] as String? ?? 'Erreur HTTP $status';

    if (status == 401 || status == 403) {
      throw AuthFailure(message);
    }
    if (status == 404) {
      throw NotFoundFailure(message);
    }
    if (status >= 400 && status < 500) {
      throw ValidationFailure(message, fieldErrors: _extractFieldErrors(body));
    }
    if (status >= 500) {
      throw ServerFailure(message, statusCode: status);
    }
    throw UnknownFailure(message);
  }

  Map<String, String>? _extractFieldErrors(Map<String, dynamic>? body) {
    final errors = body?['errors'];
    if (errors is Map) {
      return errors.map((k, v) => MapEntry('$k', v.toString()));
    }
    return null;
  }

  void dispose() {
    _http.close();
  }
}

/// Logger debug — désactivé en release.
void debugLog(String label, Object? data) {
  if (!kDebugMode) return;
  // ignore: avoid_print
  print('🔷 [$label] $data');
}