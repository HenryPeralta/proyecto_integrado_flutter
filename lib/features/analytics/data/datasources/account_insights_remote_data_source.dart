import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../domain/entities/account_insight.dart';

class AccountInsightsException implements Exception {
  final String message;

  const AccountInsightsException(this.message);

  @override
  String toString() => message;
}

class AccountInsightsRemoteDataSource implements AccountInsightsService {
  final FirebaseAuth _auth;
  final http.Client _client;
  final String _baseUrl;

  AccountInsightsRemoteDataSource({
    required FirebaseAuth auth,
    required http.Client client,
    required String baseUrl,
  }) : _auth = auth,
       _client = client,
       _baseUrl = baseUrl;

  @override
  Future<AccountInsight> analyzeAccount({
    required String accountId,
    required String period,
  }) async {
    final normalizedAccountId = accountId.trim();
    if (normalizedAccountId.isEmpty) {
      throw const AccountInsightsException('Selecciona una cuenta para analizar.');
    }
    if (!{'week', 'month', 'year'}.contains(period)) {
      throw const AccountInsightsException('El período seleccionado no es válido.');
    }

    final user = _auth.currentUser;
    if (user == null) {
      throw const AccountInsightsException('Inicia sesión para solicitar el análisis.');
    }

    if (_baseUrl.trim().isEmpty) {
      throw const AccountInsightsException(
        'Configura MCP_API_BASE_URL para conectar con el servidor de análisis.',
      );
    }

    final baseUri = Uri.tryParse(_baseUrl);
    if (baseUri == null ||
        !baseUri.hasAuthority ||
        !{'http', 'https'}.contains(baseUri.scheme)) {
      throw const AccountInsightsException(
        'MCP_API_BASE_URL debe ser una URL HTTP o HTTPS válida.',
      );
    }

    final idToken = await user.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw const AccountInsightsException(
        'No se pudo obtener el token de autenticación.',
      );
    }

    final response = await _client
        .post(
          baseUri.resolve('/api/account-insights'),
          headers: {
            'Authorization': 'Bearer $idToken',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'accountId': normalizedAccountId,
            'period': period,
          }),
        )
        .timeout(const Duration(seconds: 45));

    final Object? decodedBody;
    try {
      decodedBody = jsonDecode(response.body);
    } on FormatException {
      throw AccountInsightsException(
        'El servidor devolvió una respuesta inválida (HTTP ${response.statusCode}).',
      );
    }
    if (decodedBody is! Map<String, dynamic>) {
      throw const AccountInsightsException(
        'El servidor devolvió una respuesta con formato inválido.',
      );
    }

    if (response.statusCode != 200) {
      final error = decodedBody['error'];
      throw AccountInsightsException(
        error is String
            ? error
            : 'No se pudo generar el análisis (HTTP ${response.statusCode}).',
      );
    }

    try {
      return AccountInsight.fromJson(decodedBody);
    } on FormatException catch (error) {
      throw AccountInsightsException(error.message);
    }
  }
}
