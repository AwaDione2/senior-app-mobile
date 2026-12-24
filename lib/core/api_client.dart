import 'dart:convert';
import 'package:http/http.dart' as http;

/// Defaults to the Railway-deployed NestJS API (api/). Override with
/// `--dart-define=API_BASE_URL=...` to point at a local instance instead —
/// e.g. `http://10.0.2.2:3000` on an Android emulator (it can't reach
/// `localhost` for the host machine).
const _baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://senior-app-api-production.up.railway.app',
);

/// Exposed for content that references files the API serves statically
/// (e.g. a `ContentStep.freeUrl` like "/books/candide.pdf") and needs the
/// full URL to fetch them directly, outside of [ApiClient]'s JSON calls.
String apiUrl(String path) => '$_baseUrl$path';

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// A message safe to show the user, for ANY error an API call can throw —
/// never assume a specific cause (e.g. "already registered") without
/// checking the status code, or a network failure gets mislabelled as a
/// business error. See AuthService/ConflictException on the api/ side for
/// the 409 case, and `_decode` above for how `ApiException.message` is
/// populated from the backend's own response.
String userMessageFor(Object error) {
  if (error is ApiException) {
    switch (error.statusCode) {
      case 401:
        // Deliberately the same wording whether the phone has no account
        // or the PIN is wrong — telling them apart lets someone probe
        // phone numbers to learn who's registered. Never split this.
        return 'Numéro ou code incorrect';
      case 409:
        return 'Ce numéro a déjà un compte';
      default:
        return error.message;
    }
  }
  return 'Impossible de contacter le serveur — vérifiez votre connexion';
}

/// Thin JSON wrapper around [http]. Pass [token] on every call that needs
/// Authorization — once AuthService issues real JWTs this is where a
/// refresh flow would plug in.
class ApiClient {
  ApiClient({String? token}) : _token = token;

  final String? _token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final res =
        await http.post(Uri.parse('$_baseUrl$path'), headers: _headers, body: jsonEncode(body));
    return _decode(res);
  }

  Future<Map<String, dynamic>> get(String path) async {
    final res = await http.get(Uri.parse('$_baseUrl$path'), headers: _headers);
    return _decode(res);
  }

  /// Same as [get], for an endpoint whose body can legitimately be the
  /// JSON literal `null` (e.g. GET /content/daily-digest/today before
  /// anyone has recorded today's) instead of always an object.
  Future<Map<String, dynamic>?> getOrNull(String path) async {
    final res = await http.get(Uri.parse('$_baseUrl$path'), headers: _headers);
    if (res.statusCode >= 400) {
      final decoded = res.body.isEmpty ? null : jsonDecode(res.body);
      final message = decoded is Map && decoded['message'] != null
          ? decoded['message'].toString()
          : 'Request failed';
      throw ApiException(res.statusCode, message);
    }
    if (res.body.isEmpty) return null;
    final decoded = jsonDecode(res.body);
    return decoded == null ? null : decoded as Map<String, dynamic>;
  }

  /// Same as [get], for endpoints that return a bare JSON array
  /// (e.g. GET /content, GET /activities) instead of an object.
  Future<List<dynamic>> getList(String path) async {
    final res = await http.get(Uri.parse('$_baseUrl$path'), headers: _headers);
    if (res.statusCode >= 400) {
      throw ApiException(res.statusCode, 'Request failed');
    }
    return res.body.isEmpty ? [] : jsonDecode(res.body) as List<dynamic>;
  }

  Future<Map<String, dynamic>> patch(String path, Map<String, dynamic> body) async {
    final res =
        await http.patch(Uri.parse('$_baseUrl$path'), headers: _headers, body: jsonEncode(body));
    return _decode(res);
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    final res =
        await http.put(Uri.parse('$_baseUrl$path'), headers: _headers, body: jsonEncode(body));
    return _decode(res);
  }

  Future<Map<String, dynamic>> delete(String path) async {
    final res = await http.delete(Uri.parse('$_baseUrl$path'), headers: _headers);
    return _decode(res);
  }

  Map<String, dynamic> _decode(http.Response res) {
    final decoded = res.body.isEmpty ? <String, dynamic>{} : jsonDecode(res.body);
    if (res.statusCode >= 400) {
      final message = decoded is Map && decoded['message'] != null
          ? decoded['message'].toString()
          : 'Request failed';
      throw ApiException(res.statusCode, message);
    }
    return decoded as Map<String, dynamic>;
  }
}
