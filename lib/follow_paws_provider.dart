import 'package:flutter/material.dart';
import 'api_service.dart';

class FollowPawsProvider extends ChangeNotifier {
  // Datos del usuario actual
  String nombreUsuario = '';
  String correoUsuario = '';
  bool sesionIniciada = false;

  // Token de Laravel Sanctum (se envía como Bearer en cada petición)
  String? token;

  // Lista de mascotas registradas
  List mascotas = [];

  // Vacunas que vienen de la API de Laravel
  List<dynamic> vacunas = [];
  bool cargandoVacunas = false;
  String? errorVacunas;

  // Preferencias del dashboard
  String servicioSeleccionado = 'Consulta General';
  bool recordatoriosActivos = true;

  // ---------- Conexión con Laravel ----------
  // Todos devuelven null si salió bien, o el mensaje de error si falló.

  Future<String?> login(String correo, String password) async {
    try {
      final r = await ApiService.login(correo, password);
      _guardarSesion(r);
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }

  Future<String?> registrar(
      String nombre, String correo, String password, String confirmacion) async {
    try {
      final r = await ApiService.registrar(nombre, correo, password, confirmacion);
      _guardarSesion(r);
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }

  Future<String?> crearCita({
    required String mascota,
    required String fecha, // formato yyyy-MM-dd
    required String hora,
    required String motivo,
    required String veterinario,
  }) async {
    if (token == null) return 'Tu sesión expiró, inicia sesión de nuevo.';
    try {
      await ApiService.crearCita(token!, {
        'mascota_nombre': mascota,
        'fecha': fecha,
        'hora': hora,
        'motivo': motivo,
        'veterinario': veterinario,
        'estado': 'Confirmada',
      });
      return null;
    } on ApiException catch (e) {
      return e.mensaje;
    } catch (_) {
      return 'Ocurrió un error inesperado.';
    }
  }

  Future<void> cargarVacunas() async {
    if (token == null) return;
    cargandoVacunas = true;
    errorVacunas = null;
    notifyListeners();
    try {
      vacunas = await ApiService.obtenerVacunas(token!);
    } on ApiException catch (e) {
      errorVacunas = e.mensaje;
    } catch (_) {
      errorVacunas = 'Ocurrió un error inesperado.';
    }
    cargandoVacunas = false;
    notifyListeners();
  }

  void _guardarSesion(Map<String, dynamic> respuesta) {
    token = respuesta['token'] as String?;
    final usuario = Map<String, dynamic>.from(respuesta['user'] as Map);
    nombreUsuario = usuario['name']?.toString() ?? '';
    correoUsuario = usuario['email']?.toString() ?? '';
    sesionIniciada = true;
    notifyListeners();
  }

  // ---------- Lo que ya existía ----------

  // Iniciar sesión (local)
  void iniciarSesion(String correo, [String nombre = 'Laura']) {
    correoUsuario = correo;
    nombreUsuario = nombre;
    sesionIniciada = true;
    notifyListeners();
  }

  // Actualiza nombre y correo en la app (lo usa Mi perfil)
  void registrarUsuario(String nombre, String correo) {
    nombreUsuario = nombre;
    correoUsuario = correo;
    sesionIniciada = true;
    notifyListeners();
  }

  // Agregar una mascota
  void agregarMascota(String nombre, String especie, String raza) {
    mascotas.add({
      'nombre': nombre,
      'especie': especie,
      'raza': raza,
    });
    notifyListeners();
  }

  // Cambiar servicio o recordatorios
  void seleccionarServicio(String nuevoServicio) {
    servicioSeleccionado = nuevoServicio;
    notifyListeners();
  }

  void cambiarRecordatorios(bool valor) {
    recordatoriosActivos = valor;
    notifyListeners();
  }

  // Cerrar sesión: limpia la app y revoca el token en Laravel
  Future<void> cerrarSesion() async {
    final tokenAnterior = token;
    nombreUsuario = '';
    correoUsuario = '';
    sesionIniciada = false;
    token = null;
    vacunas = [];
    errorVacunas = null;
    notifyListeners();
    if (tokenAnterior != null) {
      try {
        await ApiService.logout(tokenAnterior);
      } catch (_) {
        // si falla, igual la sesión local ya se cerró
      }
    }
  }
}
