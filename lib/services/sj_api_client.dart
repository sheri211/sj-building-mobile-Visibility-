import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class SjApiException implements Exception {
  const SjApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class SjApiSession {
  const SjApiSession({required this.baseUrl, required this.organizationId, required this.role, required this.displayName});
  final String baseUrl;
  final String organizationId;
  final String role;
  final String displayName;
}

class SjApiClient {
  SjApiClient._();
  static final SjApiClient instance = SjApiClient._();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _baseUrlKey = 'sj.api.base_url';
  static const String _tokenKey = 'sj.api.access_token';
  static const String _organizationKey = 'sj.api.organization_id';
  static const String _roleKey = 'sj.api.role';
  static const String _displayNameKey = 'sj.api.display_name';
  final http.Client _http = http.Client();
  final ValueNotifier<SjApiSession?> sessionState = ValueNotifier<SjApiSession?>(null);

  Future<String?> savedBaseUrl() => _storage.read(key: _baseUrlKey);

  Future<SjApiSession?> session() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null || token.isEmpty) {
      sessionState.value = null;
      return null;
    }
    final base = await _storage.read(key: _baseUrlKey);
    final org = await _storage.read(key: _organizationKey);
    if (base == null || org == null) {
      sessionState.value = null;
      return null;
    }
    final current = SjApiSession(
      baseUrl: base,
      organizationId: org,
      role: await _storage.read(key: _roleKey) ?? '',
      displayName: await _storage.read(key: _displayNameKey) ?? '',
    );
    sessionState.value = current;
    return current;
  }

  Future<void> login({
    required String baseUrl,
    required String userName,
    required String password,
    required String organizationId,
  }) async {
    final normalized = _validateBaseUrl(baseUrl);
    final uri = Uri.parse(normalized).resolve('/api/v1/auth/login');
    final response = await _http
        .post(uri,
            headers: const {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode({
              'userName': userName.trim(),
              'password': password,
              'organizationId': organizationId.trim(),
            }))
        .timeout(const Duration(seconds: 20));
    final data = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SjApiException(_message(data, 'ورود انجام نشد.'), statusCode: response.statusCode);
    }
    final token = data['accessToken'] as String?;
    final user = data['user'] as Map<String, dynamic>?;
    if (token == null || token.isEmpty || user == null) {
      throw const SjApiException('پاسخ سرور ناقص است؛ توکن ورود دریافت نشد.');
    }
    await _storage.write(key: _baseUrlKey, value: normalized);
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(key: _organizationKey, value: organizationId.trim());
    await _storage.write(key: _roleKey, value: user['role']?.toString() ?? '');
    final displayName = user['displayName']?.toString() ?? '';
    await _storage.write(key: _displayNameKey, value: displayName);
    sessionState.value = SjApiSession(baseUrl: normalized, organizationId: organizationId.trim(), role: user['role']?.toString() ?? '', displayName: displayName);
  }

  Future<void> acceptInvitation({
    required String baseUrl,
    required String token,
    required String userName,
    required String displayName,
    required String password,
  }) async {
    final normalized = _validateBaseUrl(baseUrl);
    final uri = Uri.parse(normalized).resolve('/api/v1/auth/accept-invitation');
    final response = await _http.post(
      uri,
      headers: const {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'token': token.trim(),
        'userName': userName.trim(),
        'displayName': displayName.trim(),
        'password': password,
      }),
    ).timeout(const Duration(seconds: 20));
    final data = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SjApiException(_message(data, 'پذیرش دعوت‌نامه انجام نشد.'), statusCode: response.statusCode);
    }
    final accessToken = data['accessToken'] as String?;
    final organizationId = data['organizationId']?.toString();
    final role = data['role']?.toString() ?? '';
    if (accessToken == null || accessToken.isEmpty || organizationId == null || organizationId.isEmpty) {
      throw const SjApiException('پاسخ سرور برای تکمیل ثبت‌نام ناقص است.');
    }
    await _storage.write(key: _baseUrlKey, value: normalized);
    await _storage.write(key: _tokenKey, value: accessToken);
    await _storage.write(key: _organizationKey, value: organizationId);
    await _storage.write(key: _roleKey, value: role);
    await _storage.write(key: _displayNameKey, value: displayName.trim());
    sessionState.value = SjApiSession(baseUrl: normalized, organizationId: organizationId, role: role, displayName: displayName.trim());
  }

  Future<void> validateSession() async {
    final current = await session();
    if (current == null) throw const SjApiException('نشستی برای اعتبارسنجی وجود ندارد.');
    try {
      await getJson('/api/v1/auth/me');
    } on SjApiException catch (error) {
      if (error.statusCode != 401) sessionState.value = null;
      rethrow;
    }
  }

  Future<dynamic> getJson(String path) => _request('GET', path);
  Future<dynamic> postJson(String path, Map<String, dynamic> body) => _request('POST', path, body: body);
  Future<dynamic> patchJson(String path, Map<String, dynamic> body) => _request('PATCH', path, body: body);

  Future<dynamic> _request(String method, String path, {Map<String, dynamic>? body}) async {
    final base = await _storage.read(key: _baseUrlKey);
    final token = await _storage.read(key: _tokenKey);
    if (base == null || token == null) throw const SjApiException('ابتدا به سرور SJ وارد شوید.');
    final uri = Uri.parse(base).resolve(path.startsWith('/') ? path : '/$path');
    final headers = {'Accept': 'application/json', 'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};
    late http.Response response;
    try {
      final requestBody = body == null ? null : jsonEncode(body);
      switch (method) {
        case 'GET':
          response = await _http.get(uri, headers: headers).timeout(const Duration(seconds: 20));
          break;
        case 'POST':
          response = await _http.post(uri, headers: headers, body: requestBody).timeout(const Duration(seconds: 20));
          break;
        case 'PATCH':
          response = await _http.patch(uri, headers: headers, body: requestBody).timeout(const Duration(seconds: 20));
          break;
        default:
          throw const SjApiException('روش درخواست پشتیبانی نمی‌شود.');
      }
    } on SjApiException {
      rethrow;
    } catch (_) {
      throw const SjApiException('ارتباط با سرور برقرار نشد؛ نشانی سرور و اینترنت را بررسی کنید.');
    }
    if (response.statusCode == 401) {
      await logout();
      throw const SjApiException('نشست شما منقضی شده است؛ دوباره وارد شوید.', statusCode: 401);
    }
    final data = _decode(response);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw SjApiException(_message(data, 'درخواست ناموفق بود.'), statusCode: response.statusCode);
    }
    return data;
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _organizationKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _displayNameKey);
    sessionState.value = null;
  }

  String _validateBaseUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty || (uri.path.isNotEmpty && uri.path != '/') || uri.hasQuery || uri.hasFragment || uri.userInfo.isNotEmpty) {
      throw const SjApiException('نشانی سرور معتبر نیست.');
    }
    if (uri.scheme != 'https') {
      throw const SjApiException('برای اتصال امن، نشانی سرور باید با HTTPS شروع شود.');
    }
    return 'https://${uri.authority}';
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.body.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is List) return {'items': decoded};
      return {'value': decoded};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  String _message(Map<String, dynamic> data, String fallback) {
    final detail = data['detail']?.toString();
    final error = data['error']?.toString();
    final title = data['title']?.toString();
    final candidates = [detail, error, title].where((x) => x != null && x.isNotEmpty).toList();
    return candidates.isEmpty ? fallback : candidates.first!;
  }
}
