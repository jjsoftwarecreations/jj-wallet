import 'package:flutter/material.dart';

import '../core/fechas.dart';

/// Nombre del mes con flechas para ir al anterior o al siguiente.
class SelectorPeriodo extends StatelessWidget {
  const SelectorPeriodo({required this.periodo, required this.alCambiar, super.key});

  final Periodo periodo;
  final ValueChanged<Periodo> alCambiar;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Mes anterior',
          onPressed: () => alCambiar(periodo.anterior),
          icon: const Icon(Icons.chevron_left),
        ),
        Text(periodo.nombre, style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          tooltip: 'Mes siguiente',
          onPressed: () => alCambiar(periodo.siguiente),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
  );
}
