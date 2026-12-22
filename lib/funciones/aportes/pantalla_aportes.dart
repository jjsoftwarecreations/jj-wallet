import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../core/dinero.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import 'dialogo_aporte.dart';

/// Aportes al negocio y retiros de utilidades (Hito 14): acumulados por persona, el neto y el
/// historial.
class PantallaAportes extends ConsumerWidget {
  const PantallaAportes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personas = ref.watch(personasProvider).value ?? <Persona>[];
    final nombres = {for (final p in personas) p.id: p.nombre};
    final cuentas = {
      for (final c in ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[]) c.id: c.nombre,
    };
    return ListView(
      children: [
        EncabezadoPantalla(
          titulo: 'Aportes y retiros',
          ayuda:
              'Lo que el titular y su pareja ponen en Casa Mirador y las utilidades que sacan. No son '
              'gasto ni ingreso: solo mueven dinero entre sus cuentas y la del negocio.',
          textoBoton: 'Registrar aporte',
          alBoton: () => abrirAporte(context, tipo: TipoMovimiento.aporte),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () => abrirAporte(context, tipo: TipoMovimiento.retiro),
              icon: const Icon(Icons.outbox),
              label: const Text('Registrar retiro'),
            ),
          ),
        ),
        VistaAsync(
          ref.watch(resumenAportesProvider),
          datos: (resumen) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Wrap(
                  children: [
                    for (final p in personas)
                      _TarjetaPersona(
                        clave: p.id,
                        nombre: p.nombre,
                        aportes: resumen.porPersona[p.id]?.aportes ?? Dinero.cero,
                        retiros: resumen.porPersona[p.id]?.retiros ?? Dinero.cero,
                      ),
                    _TarjetaPersona(
                      clave: 'total',
                      nombre: 'Entre los dos',
                      aportes: resumen.aportes,
                      retiros: resumen.retiros,
                    ),
                  ],
                ),
              ),
              if (resumen.historial.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Todavía no hay aportes ni retiros.'),
                )
              else
                for (final m in resumen.historial)
                  _FilaAporte(m, persona: nombres[m.personaId], cuentas: cuentas),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

class _TarjetaPersona extends StatelessWidget {
  const _TarjetaPersona({
    required this.clave,
    required this.nombre,
    required this.aportes,
    required this.retiros,
  });

  final String clave;
  final String nombre;
  final Dinero aportes;
  final Dinero retiros;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    Widget fila(String texto, Dinero monto, String prefijo, {bool fuerte = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(texto)),
          Text(
            monto.formatear(),
            key: ValueKey('${prefijo}_$clave'),
            style: fuerte ? tema.textTheme.titleMedium : null,
          ),
        ],
      ),
    );
    return SizedBox(
      width: 280,
      child: Card(
        margin: const EdgeInsets.all(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(nombre, style: tema.textTheme.titleMedium),
              const SizedBox(height: 8),
              fila('Aportes', aportes, 'aportes'),
              fila('Retiros', retiros, 'retiros'),
              const Divider(),
              fila('Neto puesto en el negocio', aportes - retiros, 'neto', fuerte: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilaAporte extends ConsumerWidget {
  const _FilaAporte(this.movimiento, {required this.persona, required this.cuentas});

  final Movimiento movimiento;
  final String? persona;
  final Map<String, String> cuentas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = movimiento;
    final esAporte = m.tipo == TipoMovimiento.aporte;
    final titulo = '${esAporte ? 'Aporte' : 'Retiro'} de ${persona ?? 'alguien'}';
    final ruta = [
      for (final id in [m.cuentaOrigenId, m.cuentaDestinoId])
        if (id != null) cuentas[id] ?? 'cuenta borrada',
    ].join(' → ');
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      leading: Icon(esAporte ? Icons.volunteer_activism : Icons.outbox),
      title: Text(titulo),
      subtitle: Text([m.fecha.corta, ruta, ?m.nota].join(' · ')),
      onTap: () => abrirAporte(context, tipo: m.tipo, existente: m),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(m.monto.formatear(), style: const TextStyle(fontWeight: FontWeight.w600)),
          PopupMenuButton<String>(
            tooltip: 'Opciones de «$titulo»',
            onSelected: (opcion) async {
              if (opcion == 'editar') {
                await abrirAporte(context, tipo: m.tipo, existente: m);
                return;
              }
              final repo = ref.read(repoMovimientosProvider);
              await repo.eliminar(m.id);
              if (context.mounted) {
                avisar(
                  context,
                  'Se eliminó «$titulo» por ${m.monto.formatear()}.',
                  accion: 'Deshacer',
                  alAccion: () => repo.restaurar(m.id),
                );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'editar', child: Text('Editar')),
              PopupMenuItem(value: 'eliminar', child: Text('Eliminar')),
            ],
          ),
        ],
      ),
    );
  }
}
