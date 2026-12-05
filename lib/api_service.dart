import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String mensaje;
  final int? status;
  ApiException(this.mensaje, [this.status]);

  @override
  String toString() => mensaje;
}

/// Cliente HTTP para la API de Laravel (FollowPaws).
class ApiService {
  // Se puede cambiar al ejecutar:
  //   flutter run --dart-define=API_URL=http://192.168.1.50:8000/api
  static const String _urlDefinida = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_urlDefinida.isNotEmpty) return _urlDefinida;
    // El emulador de Android ve el PC como 10.0.2.2 (127.0.0.1 sería el propio emulador)
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api'; // Chrome, Windows
  }

  static Future<dynamic> _enviar(
    String metodo,
    String ruta, {
    Map<String, dynamic>? cuerpo,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$ruta');
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    http.Response res;
    try {
      if (metodo == 'POST') {
        res = await http
            .post(uri, headers: headers, body: jsonEncode(cuerpo ?? {}))
            .timeout(const Duration(seconds: 10));
      } else {
        res = await http
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 10));
      }
    } catch (_) {
      throw ApiException(
          'No se pudo conectar con el servidor ($baseUrl). Verifica que Laravel esté corriendo.');
    }

    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(res.body);
      } catch (_) {
        data = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    var mensaje = 'Error del servidor (${res.statusCode})';
    if (data is Map) {
      final errores = data['errors'];
      if (errores is Map && errores.isNotEmpty) {
        final primero = errores.values.first;
        if (primero is List && primero.isNotEmpty) {
          mensaje = primero.first.toString();
        }
      } else if (data['message'] is String) {
        mensaje = data['message'] as String;
      }
    }
    throw ApiException(mensaje, res.statusCode);
  }

  // ---- Autenticación ----
  static Future<Map<String, dynamic>> login(String correo, String password) async {
    final r = await _enviar('POST', '/login',
        cuerpo: {'email': correo, 'password': password});
    return Map<String, dynamic>.from(r as Map);
  }

  static Future<Map<String, dynamic>> registrar(
      String nombre, String correo, String password, String confirmacion) async {
    final r = await _enviar('POST', '/register', cuerpo: {
      'name': nombre,
      'email': correo,
      'password': password,
      'password_confirmation': confirmacion,
    });
    return Map<String, dynamic>.from(r as Map);
  }

  static Future<void> logout(String token) async {
    await _enviar('POST', '/logout', token: token);
  }

  // ---- Citas y vacunas ----
  static Future<Map<String, dynamic>> crearCita(
      String token, Map<String, dynamic> datos) async {
    final r = await _enviar('POST', '/citas', cuerpo: datos, token: token);
    return Map<String, dynamic>.from(r as Map);
  }

  static Future<List<dynamic>> obtenerVacunas(String token) async {
    final r = await _enviar('GET', '/vacunas', token: token);
    return r is List ? r : <dynamic>[];
  }
}
