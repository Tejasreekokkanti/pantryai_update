import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/recipe.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class RecipeApi {
  RecipeApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> payload, {
    Duration timeout = const Duration(seconds: 120),
  }) async {
    final uri = Uri.parse('$kApiBaseUrl$path');

    final http.Response response;
    try {
      response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const ApiException('The request took too long. Please try again.');
    } catch (_) {
      throw const ApiException(
          'Could not reach the PantryAI server. Is the backend running and the API address correct?');
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw ApiException('Unexpected server response (${response.statusCode}).');
    }

    if (response.statusCode != 200) {
      throw ApiException(
          (body['error'] as String?) ?? 'Request failed (${response.statusCode}).');
    }
    return body;
  }

  Future<RecipeResponse> generate(RecipeRequest request) async {
    return RecipeResponse.fromJson(await _post('/api/recipes', request.toJson()));
  }

  /// Protein grams per 100 g for each ingredient. Keys are lower-case names;
  /// the value is null when the AI could not tell.
  Future<Map<String, double?>> proteinPer100g(List<String> names) async {
    final body = await _post(
      '/api/protein',
      {'ingredients': names},
      timeout: const Duration(seconds: 45),
    );
    final out = <String, double?>{};
    for (final item in (body['items'] as List? ?? []).whereType<Map>()) {
      final name = '${item['name'] ?? ''}'.toLowerCase();
      final v = item['protein_per_100g'];
      out[name] = v is num ? v.toDouble() : null;
    }
    return out;
  }
}
