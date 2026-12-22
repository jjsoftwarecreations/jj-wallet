import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../compartido/seguridad_ui.dart';
import '../seguridad/archivo_en_uso.dart';
import 'controlador_sesion.dart';

/// Carpeta de datos con problemas: error, o abierta en otra ventana o equipo.
class PantallaEstado extends ConsumerWidget {
  const PantallaEstado({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(controladorSesionProvider);
    final controlador = ref.read(controladorSesionProvider.notifier);
    final reintentar = OutlinedButton(
      onPressed: controlador.reintentar,
      child: const Text('Volver a revisar'),
    );

    return switch (estado) {
      ErrorCarpeta(:final mensaje) => MarcoCentrado(
        icono: Icons.error_outline,
        titulo: 'No se pudo abrir JJ Wallet',
        hijos: [Text(mensaje), const SizedBox(height: 24), reintentar],
      ),
      CarpetaEnUso(:final info, abandonada: false) => MarcoCentrado(
        icono: Icons.lock_clock,
        titulo: 'JJ Wallet ya está abierta',
        hijos: [
          Text(
            'Estos datos están abiertos ${_donde(info)}. Para no dañarlos, solo se pueden usar '
            'en un lugar a la vez. Ciérrala allí y vuelve a revisar.',
          ),
          const SizedBox(height: 24),
          reintentar,
        ],
      ),
      CarpetaEnUso(:final info, abandonada: true) => MarcoCentrado(
        icono: Icons.help_outline,
        titulo: 'JJ Wallet no se cerró bien',
        hijos: [
          Text(
            'Estos datos figuran abiertos ${_donde(info)}, pero hace más de 2 minutos que no da '
            'señales. Probablemente se cerró de forma inesperada.\n\n'
            'Si estás seguro de que no está abierta en otro lugar, toma el control.',
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: controlador.tomarControl, child: const Text('Tomar el control')),
          const SizedBox(height: 8),
          reintentar,
        ],
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }

  static String _donde(InfoEnUso? info) {
    if (info == null) {
      return 'en otro lugar';
    }
    final hora = info.inicio.toLocal();
    final hh = hora.hour.toString().padLeft(2, '0');
    final mm = hora.minute.toString().padLeft(2, '0');
    return 'en el equipo «${info.equipo}» desde las $hh:$mm';
  }
}
