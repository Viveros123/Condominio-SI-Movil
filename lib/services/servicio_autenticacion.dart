import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => message;
}

class AuthService {
  final String baseUrl;
  final FlutterSecureStorage _storage;

  AuthService({required this.baseUrl, FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  // login
  Future<bool> login(String correo, String password) async {
    final uri = Uri.parse('$baseUrl/personas/login/');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'correo': correo, 'passwor': password}),
    );

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final token = data['token'] as String?;
      final idPersona = data['id'] as int?;
      if (token == null) throw AuthException('No se recibió token');
      await _storage.write(key: 'access_token', value: token);
      await _storage.write(key: 'id_persona', value: idPersona.toString());
      return true;
    } else if (resp.statusCode == 400 || resp.statusCode == 401) {
      throw AuthException(_extractMessage(resp));
    } else {
      throw AuthException('Error del servidor (${resp.statusCode})');
    }
  }

  // mensaje de error
  String _extractMessage(http.Response resp) {
    try {
      final d = jsonDecode(resp.body);
      if (d is Map<String, dynamic>) {
        if (d.containsKey('error')) return d['error'].toString();
        final first = d.values.first;
        return first is List ? first.join(' ') : first.toString();
      }
    } catch (_) {}
    return 'Credenciales inválidas';
  }

  Future<void> saveLoginData(Map<String, dynamic> data) async {
    // Guardamos token y idPersona localmente (SharedPreferences, Hive, etc.)
    await _storage.write(key: 'access_token', value: data['token']);
    await _storage.write(key: 'id_persona', value: data['id'].toString());
  }

  Future<int?> getIdPersona() async {
    final idStr = await _storage.read(key: 'id_persona');
    return idStr != null ? int.tryParse(idStr) : null;
  }

  // logout
  Future<void> logout() async {
    await _storage.delete(key: 'access_token');
  }

  //token generado
  Future<String?> getAccessToken() async =>
      await _storage.read(key: 'access_token');

  //peeeticion protegida
  Future<http.Response> get(String path) async {
    final token = await getAccessToken();
    if (token == null) throw AuthException('No autenticado');

    final uri = Uri.parse('$baseUrl$path');
    return await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        //'Authorization': 'Bearer $token',
        'Cookie': 'access_token=$token',
      },
    );
  }

  Future<http.Response> post(String path, Map<String, dynamic> body) async {
    final token = await getAccessToken();
    if (token == null) throw AuthException('No autenticado');

    final uri = Uri.parse('$baseUrl$path');
    return await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
  }

  Future<Map<String, dynamic>> obtenerDatos() async {
    final resp = await get("/personas/obtener_datos/");
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body) as Map<String, dynamic>;
    } else if (resp.statusCode == 401) {
      throw AuthException("Token inválido o expirado");
    } else {
      throw AuthException("Error: ${resp.statusCode}");
    }
  }
}
