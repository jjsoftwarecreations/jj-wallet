import 'package:flutter/material.dart';

import '../core/fechas.dart';

/// Fecha que se escribe (`15/01/2027`, `15-ene-2027`, `2027-01-15`) o se elige en el calendario.
class CampoFecha extends StatelessWidget {
  const CampoFecha({required this.controlador, required this.etiqueta, super.key});

  final TextEditingController controlador;
  final String etiqueta;

  /// La fecha escrita; `null` si está vacía o no es válida.
  static Fecha? leer(TextEditingController controlador) => leerFecha(controlador.text);

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controlador,
    keyboardType: TextInputType.datetime,
    decoration: InputDecoration(
      labelText: etiqueta,
      hintText: 'dd/mm/aaaa',
      border: const OutlineInputBorder(),
      suffixIcon: IconButton(
        tooltip: 'Elegir «$etiqueta» en el calendario',
        icon: const Icon(Icons.event),
        onPressed: () async {
          final actual = leer(controlador) ?? Fecha.hoy();
          final elegida = await showDatePicker(
            context: context,
            initialDate: DateTime(actual.anio, actual.mes, actual.dia),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            helpText: etiqueta,
          );
          if (elegida != null) {
            controlador.text = Fecha.desdeDateTime(elegida).corta;
          }
        },
      ),
    ),
    validator: (texto) =>
        leerFecha(texto ?? '') == null ? 'Escribe una fecha como 15/01/2027.' : null,
  );
}
