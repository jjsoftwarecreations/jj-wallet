import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/colores.dart';
import '../../compartido/seguridad_ui.dart';
import '../../compartido/selector_periodo.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../motores/presupuesto.dart';

/// Color de cada estado del semáforo (se usa aquí y en el aviso del registro).
Color colorSemaforo(Semaforo s, ColorScheme esquema) => switch (s) {
  Semaforo.verde => esquema.exito,
  Semaforo.amarillo => esquema.advertencia,
  Semaforo.rojo => esquema.error,
};

/// Presupuesto del libro por mes (Hito 9): barras con semáforo por categoría de gasto.
class PantallaPresupuesto extends ConsumerStatefulWidget {
  const PantallaPresupuesto({super.key});

  @override
  ConsumerState<PantallaPresupuesto> createState() => _PantallaPresupuestoState();
}

class _PantallaPresupuestoState extends ConsumerState<PantallaPresupuesto> {
  Periodo _periodo = Periodo.actual();

  @override
  Widget build(BuildContext context) {
    final libroId = ref.watch(libroActivoProvider);
    final categorias = (ref.watch(categoriasDelLibroProvider(libroId)).value ?? <Categoria>[])
        .where((c) => c.tipo == TipoCategoria.gasto)
        .toList();
    final tema = Theme.of(context);

    return ListView(
      children: [
        const EncabezadoPantalla(
          titulo: 'Presupuesto',
          ayuda:
              'Tope mensual por categoría de gasto. Rige desde el mes en que lo fijas hasta que lo '
              'cambies. Azul: menos del 80 %; amarillo: del 80 % al 100 %; rojo: se pasó.',
        ),
        SelectorPeriodo(periodo: _periodo, alCambiar: (p) => setState(() => _periodo = p)),
        VistaAsync(
          ref.watch(estadoPresupuestoProvider((libroId, _periodo))),
          datos: (estados) {
            final porCategoria = {for (final e in estados) e.categoriaId: e};
            final conTope = categorias.where((c) => porCategoria.containsKey(c.id)).toList();
            final sinTope = categorias
                .where((c) => c.activa && !porCategoria.containsKey(c.id))
                .toList();
            final presupuestado = Dinero.suma(estados.map((e) => e.presupuesto));
            final gastado = Dinero.suma(estados.map((e) => e.gastado));
            final disponible = presupuestado - gastado;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (estados.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        spacing: 32,
                        runSpacing: 8,
                        children: [
                          _Cifra('Presupuestado', presupuestado),
                          _Cifra('Gastado', gastado),
                          _Cifra(
                            disponible.esNegativo ? 'Pasado' : 'Disponible',
                            disponible.esNegativo ? -disponible : disponible,
                            clave: const Key('disponible_mes'),
                          ),
                        ],
                      ),
                    ),
                  ),
                for (final c in conTope)
                  _FilaPresupuesto(categoria: c, estado: porCategoria[c.id]!, periodo: _periodo),
                if (sinTope.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                    child: Text('Sin presupuesto', style: tema.textTheme.titleSmall),
                  ),
                  for (final c in sinTope)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                      leading: Icon(iconoDeCategoria(c.icono)),
                      title: Text(c.nombre),
                      trailing: TextButton(
                        onPressed: () =>
                            abrirFormularioTope(context, categoria: c, periodo: _periodo),
                        child: const Text('Poner tope'),
                      ),
                    ),
                ],
                const SizedBox(height: 24),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Cifra extends StatelessWidget {
  const _Cifra(this.titulo, this.monto, {this.clave});

  final String titulo;
  final Dinero monto;
  final Key? clave;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(titulo, style: Theme.of(context).textTheme.bodySmall),
      Text(monto.formatear(), key: clave, style: Theme.of(context).textTheme.titleLarge),
    ],
  );
}

class _FilaPresupuesto extends StatelessWidget {
  const _FilaPresupuesto({required this.categoria, required this.estado, required this.periodo});

  final Categoria categoria;
  final EstadoPresupuesto estado;
  final Periodo periodo;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final color = colorSemaforo(estado.semaforo, esquema);
    final restante = estado.restante;
    return InkWell(
      onTap: () => abrirFormularioTope(
        context,
        categoria: categoria,
        periodo: periodo,
        actual: estado.presupuesto,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(iconoDeCategoria(categoria.icono), size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(categoria.nombre)),
                Text(
                  '${estado.gastado.formatear()} de ${estado.presupuesto.formatear()}',
                  key: ValueKey('texto_${categoria.id}'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Semantics(
              label: 'Semáforo ${estado.semaforo.name}',
              child: LinearProgressIndicator(
                key: ValueKey('barra_${categoria.id}'),
                value: (estado.puntosBasicos / 10000).clamp(0, 1),
                color: color,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              restante.esNegativo
                  ? 'Se pasó por ${(-restante).formatear()}'
                  : 'Quedan ${restante.formatear()}',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Fija el tope de [categoria] desde [periodo] en adelante (o lo quita desde ese mes).
Future<void> abrirFormularioTope(
  BuildContext context, {
  required Categoria categoria,
  required Periodo periodo,
  Dinero? actual,
}) => showDialog<void>(
  context: context,
  builder: (_) => _FormularioTope(categoria: categoria, periodo: periodo, actual: actual),
);

class _FormularioTope extends ConsumerStatefulWidget {
  const _FormularioTope({required this.categoria, required this.periodo, required this.actual});

  final Categoria categoria;
  final Periodo periodo;
  final Dinero? actual;

  @override
  ConsumerState<_FormularioTope> createState() => _FormularioTopeState();
}

class _FormularioTopeState extends ConsumerState<_FormularioTope> {
  final _clave = GlobalKey<FormState>();
  late final _monto = TextEditingController(text: widget.actual?.formatear(conSimbolo: false));
  String? _error;

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  Future<void> _guardar(Dinero monto) async {
    final r = await ref
        .read(repoPresupuestosProvider)
        .fijar(widget.categoria.id, widget.periodo, monto);
    if (!mounted) {
      return;
    }
    switch (r) {
      case Exito():
        Navigator.pop(context);
      case Fallo(:final error):
        setState(() => _error = mensajeDeError(error));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Presupuesto de ${widget.categoria.nombre}'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _clave,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CampoDinero(
              controlador: _monto,
              etiqueta: 'Tope mensual',
              permitirCero: false,
              autofocus: true,
              alEnviar: () {
                if (_clave.currentState!.validate()) {
                  _guardar(CampoDinero.leer(_monto)!);
                }
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Rige desde ${widget.periodo.nombre} en adelante. Los meses anteriores conservan su '
              'tope.',
            ),
            const SizedBox(height: 8),
            TextoError(_error),
          ],
        ),
      ),
    ),
    actions: [
      if (widget.actual != null)
        TextButton(
          onPressed: () => _guardar(Dinero.cero),
          child: Text('Quitar desde ${widget.periodo.nombre}'),
        ),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      FilledButton(
        onPressed: () {
          if (_clave.currentState!.validate()) {
            _guardar(CampoDinero.leer(_monto)!);
          }
        },
        child: const Text('Guardar'),
      ),
    ],
  );
}
