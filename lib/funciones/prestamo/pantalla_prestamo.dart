import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../datos/base/app_database.dart';
import 'archivo_prestamo_ui.dart';
import 'detalle_prestamo.dart';
import 'formulario_prestamo.dart';

/// Préstamo del negocio (Hitos 12, 13 y 19). Sin préstamos, muestra el formulario para crearlo (con
/// la tabla calculada o la del banco); con préstamos, el detalle del elegido para pagar sus cuotas.
/// Toda la pantalla acepta que la persona suelte encima el Excel o el CSV de la tabla.
class PantallaPrestamo extends ConsumerStatefulWidget {
  const PantallaPrestamo({super.key});

  @override
  ConsumerState<PantallaPrestamo> createState() => _PantallaPrestamoState();
}

class _PantallaPrestamoState extends ConsumerState<PantallaPrestamo> {
  var _creando = false;
  String? _elegido;

  // Desplazamiento de una sola pieza, no ListView: la tabla del banco puede tener 300 cuotas y un
  // ListView estima mal su largo; al saltar al final (la barra o Ctrl+Fin) caía más allá del
  // contenido, lo descartaba y el formulario volvía vacío, sin la tabla importada.
  @override
  Widget build(BuildContext context) => ZonaSoltarArchivo(
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          VistaAsync(
            ref.watch(prestamosProvider),
            datos: (prestamos) {
              if (prestamos.isEmpty || _creando) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const EncabezadoPantalla(
                      titulo: 'Nuevo préstamo',
                      ayuda:
                          'Con los datos del préstamo se calcula la tabla alemana. Si importas la del '
                          'banco (Excel o CSV, o arrastrándolo aquí), se guarda esa: si no coinciden, '
                          'manda la del banco.',
                    ),
                    FormularioPrestamo(
                      alGuardar: (id) => setState(() {
                        _creando = false;
                        _elegido = id;
                      }),
                      alCancelar: prestamos.isEmpty ? null : () => setState(() => _creando = false),
                    ),
                  ],
                );
              }
              final elegido =
                  prestamos.where((p) => p.id == _elegido).firstOrNull ?? prestamos.first;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EncabezadoPantalla(
                    titulo: 'Préstamo',
                    ayuda:
                        'Cada cuota se paga con dos movimientos en Casa Mirador: el interés y los '
                        'seguros como gasto y el capital como pago de capital. Si el banco la debita '
                        'de tu cuenta personal, se registra también tu aporte.',
                    textoBoton: 'Nuevo préstamo',
                    alBoton: () => setState(() => _creando = true),
                  ),
                  if (prestamos.length > 1)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                      child: SegmentedButton<String>(
                        segments: [
                          for (final Prestamo p in prestamos)
                            ButtonSegment(value: p.id, label: Text(p.nombre)),
                        ],
                        selected: {elegido.id},
                        onSelectionChanged: (s) => setState(() => _elegido = s.single),
                      ),
                    ),
                  DetallePrestamo(elegido.id, key: ValueKey(elegido.id)),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}
