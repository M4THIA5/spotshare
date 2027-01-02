import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../config/env.dart';
import '../error/failure.dart';
import '../firebase/firebase_providers.dart';

/// Renvoie l'ID token Firebase de l'utilisateur connecté (`null` si personne).
/// [forceRefresh] demande un jeton neuf, après un `401` du Worker.
typedef IdTokenGetter = Future<String?> Function({bool forceRefresh});

/// Client HTTP du Cloudflare Worker (`docs/backend.md` §7).
///
/// Ajoute `Authorization: Bearer <ID token>` à chaque requête et convertit
/// toute erreur (HTTP, réseau, délai dépassé, jeton) en [Failure] : au-dessus
/// de ce client, aucune exception `http` ou Firebase ne circule.
final class ApiClient {
  ApiClient({
    required http.Client httpClient,
    required this.getIdToken,
    required this.baseUrl,
    this.timeout = const Duration(seconds: 10),
  }) : _http = httpClient;

  final http.Client _http;
  final IdTokenGetter getIdToken;

  /// URL du Worker, sans `/` final (`Env.apiBaseUrl`).
  final String baseUrl;
  final Duration timeout;

  /// `POST` JSON sur [path] (ex. `/v1/geocode`) ; renvoie le corps JSON.
  Future<Map<String, Object?>> post(
    String path,
    Map<String, Object?> body,
  ) async {
    final response = await _send(
      (headers) => _http.post(
        _uri(path),
        headers: {...headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
    return _decodeObject(response.body);
  }

  /// `DELETE` sur [path] (ex. `/v1/media/me`) ; le Worker répond `204`.
  Future<void> delete(String path) async {
    await _send((headers) => _http.delete(_uri(path), headers: headers));
  }

  /// Un corps illisible ne vient pas du Worker (ex. page d'un portail Wi-Fi).
  Map<String, Object?> _decodeObject(String body) {
    try {
      if (jsonDecode(body) case final Map<String, Object?> json) return json;
    } on FormatException {
      // Traité comme un JSON qui n'est pas un objet.
    }
    throw const UnknownFailure();
  }

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  /// Envoie la requête avec le jeton courant. Sur `401` (jeton expiré ou
  /// révoqué), redemande un jeton neuf et réessaie **une** fois.
  Future<http.Response> _send(
    Future<http.Response> Function(Map<String, String> headers) request,
  ) async {
    var response = await _attempt(request, forceRefresh: false);
    if (response.statusCode == 401) {
      response = await _attempt(request, forceRefresh: true);
    }
    return switch (response.statusCode) {
      200 || 204 => response,
      400 => throw const ValidationFailure('api'),
      401 || 403 => throw const PermissionFailure(),
      429 || 502 || 503 => throw const NetworkFailure(),
      _ => throw const UnknownFailure(),
    };
  }

  Future<http.Response> _attempt(
    Future<http.Response> Function(Map<String, String> headers) request, {
    required bool forceRefresh,
  }) async {
    try {
      final token = await getIdToken(forceRefresh: forceRefresh);
      if (token == null) throw const PermissionFailure();
      return await request({'Authorization': 'Bearer $token'}).timeout(timeout);
    } on TimeoutException {
      throw const NetworkFailure();
    } on http.ClientException {
      throw const NetworkFailure();
    } on FirebaseAuthException catch (e) {
      // Jeton expiré impossible à renouveler : hors connexion ou session morte.
      throw e.code == 'network-request-failed'
          ? const NetworkFailure()
          : const PermissionFailure();
    }
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  final httpClient = http.Client();
  ref.onDispose(httpClient.close);

  final auth = ref.watch(firebaseAuthProvider);

  return ApiClient(
    httpClient: httpClient,
    baseUrl: Env.apiBaseUrl,
    getIdToken: ({forceRefresh = false}) async =>
        auth.currentUser?.getIdToken(forceRefresh),
  );
});
