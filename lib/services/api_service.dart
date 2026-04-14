import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const kBaseUrl = 'http://192.168.20.232:3000/api';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiService {
  static const _timeout = Duration(seconds: 15);

  // ── Token ──────────────────────────────────────────────────
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ── Helpers ─────────────────────────────────────────────────
  static Map<String, dynamic> _parseResponse(http.Response res) {
    debugPrint('── API ${res.request?.method} ${res.request?.url}');
    debugPrint('   Status : ${res.statusCode}');
    debugPrint('   Body   : ${res.body}');

    // ✅ CORRECCIÓN: si el body está vacío y el status es 2xx, retornar mapa vacío
    if (res.statusCode >= 200 && res.statusCode < 300 && res.body.trim().isEmpty) {
      return {'success': true};
    }

    late dynamic decoded;
    try {
      decoded = jsonDecode(res.body);
    } catch (_) {
      // ✅ CORRECCIÓN: mensaje de error más limpio, sin mostrar HTML crudo al usuario
      final statusMsg = res.statusCode == 404
          ? 'Ruta no encontrada en el servidor (${res.request?.url})'
          : 'Respuesta inesperada del servidor (código ${res.statusCode})';
      throw ApiException(res.statusCode, statusMsg);
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (decoded is Map<String, dynamic>) return decoded;
      return {'data': decoded};
    }

    final message = (decoded is Map)
        ? decoded['message']?.toString() ??
          decoded['error']?.toString() ??
          'Error ${res.statusCode}'
        : 'Error ${res.statusCode}';

    throw ApiException(res.statusCode, message);
  }

  static List<dynamic> _parseListResponse(http.Response res) {
    debugPrint('── API ${res.request?.method} ${res.request?.url}');
    debugPrint('   Status : ${res.statusCode}');
    debugPrint('   Body   : ${res.body}');

    late dynamic decoded;
    try {
      decoded = jsonDecode(res.body);
    } catch (_) {
      throw ApiException(res.statusCode,
          'Respuesta inesperada del servidor (código ${res.statusCode})');
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (decoded is List) return decoded;
      if (decoded is Map && decoded['data'] is List) return decoded['data'] as List;
      return [];
    }

    final message = (decoded is Map)
        ? decoded['message']?.toString() ??
          decoded['error']?.toString() ??
          'Error ${res.statusCode}'
        : 'Error ${res.statusCode}';

    throw ApiException(res.statusCode, message);
  }

  // ── Auth ────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse('$kBaseUrl/auth/register'),
            headers: await _headers(auth: false),
            body: jsonEncode({'name': name, 'email': email, 'password': password}),
          )
          .timeout(_timeout);
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(408, 'El servidor tardó demasiado. Intenta de nuevo.');
    } on SocketException {
      throw ApiException(0, 'Sin conexión a internet o el servidor no responde.');
    } catch (e) {
      throw ApiException(0, 'Error inesperado: $e');
    }
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse('$kBaseUrl/auth/login'),
            headers: await _headers(auth: false),
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(_timeout);
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(408, 'El servidor tardó demasiado. Intenta de nuevo.');
    } on SocketException {
      throw ApiException(0, 'Sin conexión a internet o el servidor no responde.');
    } catch (e) {
      throw ApiException(0, 'Error inesperado: $e');
    }
  }

  // ── Reset Password ──────────────────────────────────────────
  // ✅ CORRECCIÓN PRINCIPAL: manejo robusto de la respuesta del servidor
  static Future<void> resetPassword(String email, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse('$kBaseUrl/auth/reset-password'),
            headers: await _headers(auth: false),
            body: jsonEncode({
              'email': email.toLowerCase().trim(),
              'password': password,
            }),
          )
          .timeout(_timeout);

      // Aceptar 200 o 204 como éxito
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return; // ✅ éxito — no lanzar excepción aunque el body esté vacío
      }

      // Para errores, intentar parsear el mensaje
      late dynamic decoded;
      try {
        decoded = jsonDecode(res.body);
      } catch (_) {
        throw ApiException(res.statusCode,
            'Error del servidor (código ${res.statusCode})');
      }

      final message = (decoded is Map)
          ? decoded['message']?.toString() ??
            decoded['error']?.toString() ??
            'Error al restablecer contraseña'
          : 'Error al restablecer contraseña';

      throw ApiException(res.statusCode, message);

    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(408, 'El servidor tardó demasiado.');
    } on SocketException {
      throw ApiException(0, 'Sin conexión a internet.');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(0, 'Error inesperado: $e');
    }
  }

  // ── Orders ──────────────────────────────────────────────────
  static Future<List<dynamic>> getOrders() async {
    try {
      final res = await http
          .get(
            Uri.parse('$kBaseUrl/orders'),
            headers: await _headers(),
          )
          .timeout(_timeout);
      return _parseListResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(408, 'Tiempo de espera agotado al obtener pedidos.');
    } on SocketException {
      throw ApiException(0, 'Sin conexión a internet.');
    } catch (e) {
      throw ApiException(0, 'Error inesperado: $e');
    }
  }

  static Future<Map<String, dynamic>> createOrder(
      List<Map<String, dynamic>> lines) async {
    try {
      final res = await http
          .post(
            Uri.parse('$kBaseUrl/orders'),
            headers: await _headers(),
            body: jsonEncode({'lines': lines}),
          )
          .timeout(_timeout);
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(408, 'Tiempo de espera agotado al crear el pedido.');
    } on SocketException {
      throw ApiException(0, 'Sin conexión a internet.');
    } catch (e) {
      throw ApiException(0, 'Error inesperado: $e');
    }
  }

  // ── Devoluciones ────────────────────────────────────────────
  static Future<List<dynamic>> getDevoluciones() async {
    try {
      final res = await http
          .get(
            Uri.parse('$kBaseUrl/devoluciones'),
            headers: await _headers(),
          )
          .timeout(_timeout);
      return _parseListResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(408, 'Tiempo de espera agotado al obtener devoluciones.');
    } on SocketException {
      throw ApiException(0, 'Sin conexión a internet.');
    } catch (e) {
      throw ApiException(0, 'Error inesperado: $e');
    }
  }

  static Future<Map<String, dynamic>> createDevolucion(
      Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(
            Uri.parse('$kBaseUrl/devoluciones'),
            headers: await _headers(),
            body: jsonEncode(data),
          )
          .timeout(_timeout);
      return _parseResponse(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(408, 'Tiempo de espera agotado al crear la devolución.');
    } on SocketException {
      throw ApiException(0, 'Sin conexión a internet.');
    } catch (e) {
      throw ApiException(0, 'Error inesperado: $e');
    }
  }
}