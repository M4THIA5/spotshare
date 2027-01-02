import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:spotshare/core/api/api_client.dart';
import 'package:spotshare/core/error/failure.dart';

const baseUrl = 'https://api.test';

/// [ApiClient] branché sur un faux serveur [handler]. [tokens] enregistre
/// chaque demande de jeton (`true` = rafraîchissement forcé).
ApiClient createClient(
  MockClientHandler handler, {
  String? token = 'tok',
  List<bool>? tokens,
  Duration timeout = const Duration(seconds: 10),
}) {
  return ApiClient(
    httpClient: MockClient(handler),
    baseUrl: baseUrl,
    timeout: timeout,
    getIdToken: ({forceRefresh = false}) async {
      tokens?.add(forceRefresh);
      return token;
    },
  );
}

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

void main() {
  group('post', () {
    test('envoie le jeton et le corps JSON, renvoie la réponse', () async {
      late http.Request sent;
      final client = createClient((request) async {
        sent = request;
        return jsonResponse({'label': 'Paris'});
      });

      final result = await client.post('/v1/reverse-geocode', {'lat': 1});

      expect(sent.method, 'POST');
      expect(sent.url.toString(), '$baseUrl/v1/reverse-geocode');
      expect(sent.headers['Authorization'], 'Bearer tok');
      expect(sent.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(sent.body), {'lat': 1});
      expect(result, {'label': 'Paris'});
    });

    test(
      'sans utilisateur connecté : PermissionFailure, aucun appel',
      () async {
        var calls = 0;
        final client = createClient((_) async {
          calls++;
          return jsonResponse({});
        }, token: null);

        await expectLater(
          client.post('/v1/x', {}),
          throwsA(isA<PermissionFailure>()),
        );
        expect(calls, 0);
      },
    );
  });

  test('delete : 204 accepté', () async {
    late http.Request sent;
    final client = createClient((request) async {
      sent = request;
      return http.Response('', 204);
    });

    await client.delete('/v1/media/me');

    expect(sent.method, 'DELETE');
    expect(sent.headers['Authorization'], 'Bearer tok');
  });

  group('401', () {
    test('rafraîchit le jeton et réessaie une fois', () async {
      final tokens = <bool>[];
      var calls = 0;
      final client = createClient((_) async {
        calls++;
        return calls == 1 ? jsonResponse({}, 401) : jsonResponse({'ok': true});
      }, tokens: tokens);

      final result = await client.post('/v1/x', {});

      expect(result, {'ok': true});
      expect(tokens, [false, true]);
    });

    test('deux 401 de suite : PermissionFailure', () async {
      final client = createClient((_) async => jsonResponse({}, 401));

      await expectLater(
        client.post('/v1/x', {}),
        throwsA(isA<PermissionFailure>()),
      );
    });
  });

  group('codes HTTP → Failure', () {
    final cases = <int, Matcher>{
      400: isA<ValidationFailure>(),
      403: isA<PermissionFailure>(),
      404: isA<UnknownFailure>(),
      429: isA<NetworkFailure>(),
      500: isA<UnknownFailure>(),
      502: isA<NetworkFailure>(),
      503: isA<NetworkFailure>(),
    };
    for (final MapEntry(key: status, value: matcher) in cases.entries) {
      test('$status', () async {
        final client = createClient((_) async => jsonResponse({}, status));

        await expectLater(client.post('/v1/x', {}), throwsA(matcher));
      });
    }
  });

  test('erreur réseau : NetworkFailure', () async {
    final client = createClient(
      (_) async => throw http.ClientException('down'),
    );

    await expectLater(client.post('/v1/x', {}), throwsA(isA<NetworkFailure>()));
  });

  test('délai dépassé : NetworkFailure', () async {
    final client = createClient(
      (_) => Completer<http.Response>().future,
      timeout: const Duration(milliseconds: 10),
    );

    await expectLater(client.post('/v1/x', {}), throwsA(isA<NetworkFailure>()));
  });

  group('jeton impossible à obtenir', () {
    ApiClient clientWithTokenError(String code) => ApiClient(
      httpClient: MockClient((_) async => jsonResponse({})),
      baseUrl: baseUrl,
      getIdToken: ({forceRefresh = false}) async =>
          throw FirebaseAuthException(code: code),
    );

    test('hors connexion : NetworkFailure', () async {
      await expectLater(
        clientWithTokenError('network-request-failed').post('/v1/x', {}),
        throwsA(isA<NetworkFailure>()),
      );
    });

    test('session invalide : PermissionFailure', () async {
      await expectLater(
        clientWithTokenError('user-token-expired').post('/v1/x', {}),
        throwsA(isA<PermissionFailure>()),
      );
    });
  });

  test('réponse 200 qui n’est pas un objet JSON : UnknownFailure', () async {
    for (final body in ['<html></html>', '[]']) {
      final client = createClient((_) async => http.Response(body, 200));

      await expectLater(
        client.post('/v1/x', {}),
        throwsA(isA<UnknownFailure>()),
      );
    }
  });
}
