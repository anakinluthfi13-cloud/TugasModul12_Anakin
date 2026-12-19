import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/upload_file.dart';
import '../models/user_model.dart';

class ApiException implements Exception {
  const ApiException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client}) : client = client ?? http.Client();

  final http.Client client;

  Uri _url(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  Future<Map<String, String>> _headers({bool withToken = false}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (withToken) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 10));
    } catch (_) {
      throw const ApiException(
        'Tidak bisa terhubung ke server. Pastikan Laravel berjalan.',
        0,
      );
    }

    dynamic data;
    try {
      data = response.body.isEmpty ? null : jsonDecode(response.body);
    } catch (_) {
      data = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    String message = 'Terjadi kesalahan (kode ${response.statusCode})';
    if (data is Map && data['message'] == 'Unauthenticated.') {
      message = 'Sesi login habis, silakan login ulang';
    } else if (data is Map && data['errors'] is Map) {
      final errors = data['errors'] as Map;
      message = errors.values
          .map((value) => (value is List ? value.first : value).toString())
          .join('\n');
    } else if (data is Map && data['message'] != null) {
      message = data['message'].toString();
    }
    throw ApiException(message, response.statusCode);
  }

  Future<void> register(String name, String email, String password) async {
    await _send(() async => client.post(
          _url('/auth/register'),
          headers: await _headers(),
          body: jsonEncode({
            'name': name,
            'email': email,
            'password': password,
          }),
        ));
  }

  Future<UserModel> login(String email, String password) async {
    final data = await _send(() async => client.post(
          _url('/auth/login'),
          headers: await _headers(),
          body: jsonEncode({'email': email, 'password': password}),
        ));
    await saveToken(data['access_token']?.toString() ??
        data['token']?.toString() ??
        '');
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<UserModel> getMe() async {
    final data =
        await _send(() async => client.get(_url('/auth/me'), headers: await _headers(withToken: true)));
    return UserModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _send(() async => client.post(
            _url('/auth/logout'),
            headers: await _headers(withToken: true),
          ));
    } finally {
      await removeToken();
    }
  }

  Future<List<dynamic>> getReports() async {
    final data =
        await _send(() async => client.get(_url('/laporan'), headers: await _headers()));
    return data is List ? data : const [];
  }

  Future<dynamic> createReport(
    Map<String, String> fields, {
    UploadFile? file,
  }) async {
    return _send(() => _sendMultipart('/laporan', fields, file));
  }

  Future<dynamic> updateReport(
    String id,
    Map<String, String> fields, {
    UploadFile? file,
    bool removeFile = false,
  }) async {
    final multipartFields = <String, String>{
      '_method': 'PATCH',
      ...fields,
      if (removeFile) 'remove_file': '1',
    };
    return _send(() => _sendMultipart('/laporan/$id', multipartFields, file));
  }

  Future<void> deleteReport(String id) async {
    await _send(() async => client.delete(
          _url('/laporan/$id'),
          headers: await _headers(withToken: true),
        ));
  }

  Future<http.Response> _sendMultipart(
    String path,
    Map<String, String> fields,
    UploadFile? file,
  ) async {
    final request = http.MultipartRequest('POST', _url(path));
    final headers = await _headers(withToken: true);
    headers.remove('Content-Type');
    request.headers.addAll(headers);
    request.fields.addAll(fields);
    if (file != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        file.bytes,
        filename: file.name,
      ));
    }
    final streamed = await client.send(request);
    return http.Response.fromStream(streamed);
  }
}
