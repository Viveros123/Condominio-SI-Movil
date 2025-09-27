import 'dart:convert';
import 'package:http/http.dart' as http;
import 'servicio_autenticacion.dart';

class ServicioPagarCuota {
  final String baseUrl = "http://10.0.2.2:8000";
  final AuthService authService;

  ServicioPagarCuota({required this.authService});

  Future<int?> _getIdPersona() async {
    return await authService.getIdPersona();
  }

  Future<List<Map<String, dynamic>>> listarMensualidades() async {
    final token = await authService.getAccessToken();
    final idPersona = await _getIdPersona();

    if (token == null || idPersona == null) {
      throw Exception("No se pudo obtener token o idPersona");
    }

    final response = await http.get(
      Uri.parse("$baseUrl/personas/listar_mensualidades/$idPersona/"),
      headers: {
        //'Authorization': 'Bearer $token',
        'Cookie': 'access_token=$token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data.map((e) => e as Map<String, dynamic>).toList();
    } else {
      throw Exception("Error al obtener mensualidades: ${response.body}");
    }
  }

  Future<void> registrarPago({
    required int idCuota,
    required double monto,
  }) async {
    final token = await authService.getAccessToken();
    final idPersona = await _getIdPersona();
    if (token == null || idPersona == null) {
      throw Exception("No se pudo obtener token o idPersona");
    }

    final response = await http.post(
      Uri.parse("$baseUrl/personas/registrar_pago/"),
      headers: {
        'Cookie': 'access_token=$token',
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "id_cuota": idCuota,
        "id_persona": idPersona,
        "monto": monto,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception("Error al registrar pago: ${response.body}");
    }
  }

  Future<void> registrarPagoInfraccion({
    required int idInfraccion,
    required double monto,
  }) async {
    final token = await authService.getAccessToken();
    final idPersona = await _getIdPersona();

    if (token == null || idPersona == null) {
      throw Exception("No se pudo obtener token o idPersona");
    }

    final response = await http.post(
      Uri.parse("$baseUrl/personas/registrar_pago_infraccion/"),
      headers: {
        'Cookie': 'access_token=$token',
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        'id_infraccion': idInfraccion,
        'id_persona': idPersona,
        'monto': monto,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(
        "Error al registrar pago de infracción: ${response.body}",
      );
    }
  }

  Future<List<Map<String, dynamic>>> listarInfracciones() async {
    final token = await authService.getAccessToken();
    final idPersona = await _getIdPersona();

    if (token == null || idPersona == null) {
      throw Exception("No se pudo obtener token o idPersona");
    }

    final response = await http.get(
      Uri.parse("$baseUrl/personas/listar_infracciones/$idPersona/"),
      headers: {
        'Cookie': 'access_token=$token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List<dynamic>;
      return data.map((e) => e as Map<String, dynamic>).toList();
    } else {
      throw Exception("Error al obtener infracciones: ${response.body}");
    }
  }
}
