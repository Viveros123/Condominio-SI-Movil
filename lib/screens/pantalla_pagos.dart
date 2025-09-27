import 'package:flutter/material.dart';
import '../services/servicio_pagar_cuota.dart';
import '../services/servicio_autenticacion.dart';

class PantallaPagos extends StatefulWidget {
  final AuthService authService;

  const PantallaPagos({super.key, required this.authService});

  @override
  State<PantallaPagos> createState() => _PantallaPagosState();
}

class _PantallaPagosState extends State<PantallaPagos> {
  late ServicioPagarCuota _servicioPagos;

  List<Map<String, dynamic>> _mensualidades = [];
  List<Map<String, dynamic>> _infracciones = [];

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _servicioPagos = ServicioPagarCuota(authService: widget.authService);
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _loading = true);
    try {
      final mensualidades = await _servicioPagos.listarMensualidades();
      final infracciones = await _servicioPagos.listarInfracciones();

      setState(() {
        _mensualidades = mensualidades;
        _infracciones = infracciones;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al cargar datos: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _pagarCuota(int idCuota, double monto) async {
    try {
      await _servicioPagos.registrarPago(idCuota: idCuota, monto: monto);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pago de cuota realizado correctamente')),
      );
      _cargarDatos();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al pagar cuota: $e')));
    }
  }

  Future<void> _pagarInfraccion(int idInfraccion, double monto) async {
    try {
      await _servicioPagos.registrarPagoInfraccion(
        idInfraccion: idInfraccion,
        monto: monto,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Infracción pagada correctamente')),
      );
      _cargarDatos();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al pagar infracción: $e')));
    }
  }

  Widget _buildMensualidades() {
    return ListView.builder(
      itemCount: _mensualidades.length,
      itemBuilder: (context, index) {
        final cuota = _mensualidades[index];
        final estado = cuota['estado'] ?? 'pendiente';
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: ListTile(
            title: Text('Mes: ${cuota['mes']} / Año: ${cuota['anio']}'),
            subtitle: Text(
              'Monto: ${cuota['monto'] ?? 'Pendiente'}\nEstado: $estado',
            ),
            trailing: estado == 'pendiente'
                ? ElevatedButton(
                    onPressed: () =>
                        _pagarCuota(cuota['id_cuota'], cuota['monto'] ?? 0),
                    child: const Text('Pagar'),
                  )
                : const Icon(Icons.check, color: Colors.green),
          ),
        );
      },
    );
  }

  Widget _buildInfracciones() {
    return ListView.builder(
      itemCount: _infracciones.length,
      itemBuilder: (context, index) {
        final infraccion = _infracciones[index];
        final estado = infraccion['estado'] ?? 'pendiente';
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: ListTile(
            title: Text('Descripción: ${infraccion['descripcion']}'),
            subtitle: Text(
              'Monto: ${infraccion['monto']}\nEstado: $estado\nFecha: ${infraccion['fecha']}',
            ),
            trailing: estado == 'pendiente'
                ? ElevatedButton(
                    onPressed: () => _pagarInfraccion(
                      infraccion['id_infraccion'],
                      double.parse(infraccion['monto'] ?? '0'),
                    ),
                    child: const Text('Pagar'),
                  )
                : const Icon(Icons.check, color: Colors.green),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pagos'),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Mensualidades"),
              Tab(text: "Infracciones"),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [_buildMensualidades(), _buildInfracciones()],
              ),
      ),
    );
  }
}
