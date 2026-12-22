import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/colores.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/texto.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../datos/semillas.dart';
import '../../repositorios/repositorio_movimientos.dart';
import '../aportes/dialogo_aporte.dart';
import '../registro/formulario_registro.dart';
import 'dialogo_ajuste.dart';
import 'formulario_movimiento.dart';

/// Nombres para describir movimientos en la lista.
final class NombresMovimiento {
  const NombresMovimiento({
    required this.categorias,
    required this.cuentas,
    required this.perfiles,
    this.personas = const {},
  });

  final Map<String, String> categorias;
  final Map<String, String> cuentas;
  final Map<String, String> perfiles;

  /// El titular y su pareja, para los aportes y retiros.
  final Map<String, String> personas;

  String _cuenta(String? id) => cuentas[id] ?? 'cuenta desconocida';

  /// Título de la fila: la categoría, las cuentas de una transferencia o el tipo.
  String titulo(Movimiento m) => switch (m.tipo) {
    TipoMovimiento.gasto || TipoMovimiento.ingreso => categorias[m.categoriaId] ?? 'Sin categoría',
    TipoMovimiento.transferencia => '${_cuenta(m.cuentaOrigenId)} → ${_cuenta(m.cuentaDestinoId)}',
    TipoMovimiento.ajuste => 'Ajuste de saldo',
    TipoMovimiento.aporte => 'Aporte de ${personas[m.personaId] ?? 'alguien'}',
    TipoMovimiento.retiro => 'Retiro de ${personas[m.personaId] ?? 'alguien'}',
    TipoMovimiento.pagoCapital => 'Pago de capital',
  };

  /// Cuenta de la fila (en transferencias ya va en el título).
  String? cuenta(Movimiento m) => switch (m.tipo) {
    TipoMovimiento.gasto || TipoMovimiento.pagoCapital => _cuenta(m.cuentaOrigenId),
    TipoMovimiento.ingreso || TipoMovimiento.ajuste => _cuenta(m.cuentaDestinoId),
    // La cuenta de la pareja no existe: su dinero viene de fuera o sale hacia fuera.
    TipoMovimiento.aporte || TipoMovimiento.retiro => [
      for (final id in [m.cuentaOrigenId, m.cuentaDestinoId])
        if (id != null) _cuenta(id),
    ].join(' → '),
    TipoMovimiento.transferencia => null,
  };

  /// `true` si el texto buscado aparece en la nota, el título, la cuenta o el perfil (sin tildes).
  bool contiene(Movimiento m, String texto) {
    final buscado = normalizarBusqueda(texto);
    if (buscado.isEmpty) {
      return true;
    }
    return [
      m.nota,
      titulo(m),
      cuenta(m),
      perfiles[m.perfilId],
    ].whereType<String>().any((t) => normalizarBusqueda(t).contains(buscado));
  }
}

/// Monto con el signo que tiene para la persona: los gastos restan y los ingresos suman.
String montoConSigno(Movimiento m) => switch (m.tipo) {
  TipoMovimiento.gasto || TipoMovimiento.pagoCapital => '−${m.monto.formatear()}',
  TipoMovimiento.ingreso => '+${m.monto.formatear()}',
  TipoMovimiento.ajuste =>
    m.monto.esNegativo ? '−${(-m.monto).formatear()}' : '+${m.monto.formatear()}',
  _ => m.monto.formatear(),
};

const _iconosTipo = {
  TipoMovimiento.gasto: Icons.arrow_upward,
  TipoMovimiento.ingreso: Icons.arrow_downward,
  TipoMovimiento.transferencia: Icons.swap_horiz,
  TipoMovimiento.ajuste: Icons.tune,
  TipoMovimiento.aporte: Icons.volunteer_activism,
  TipoMovimiento.retiro: Icons.outbox,
  TipoMovimiento.pagoCapital: Icons.account_balance,
};

class PantallaMovimientos extends ConsumerWidget {
  const PantallaMovimientos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libroId = ref.watch(libroActivoProvider);
    final filtros = ref.watch(filtrosMovimientosProvider);
    final notificador = ref.read(filtrosMovimientosProvider.notifier);
    final periodo = filtros.periodo ?? Periodo.actual();
    final filtro = FiltroMovimientos(
      libroId: libroId,
      periodo: filtros.todosLosMeses ? null : periodo,
      cuentaId: filtros.cuentaId,
      categoriaId: filtros.categoriaId,
      perfilId: filtros.perfilId,
    );

    final categorias = ref.watch(categoriasDelLibroProvider(libroId)).value ?? <Categoria>[];
    final cuentasLibro = ref.watch(cuentasDelLibroProvider(libroId)).value ?? <Cuenta>[];
    final todasCuentas = ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[];
    final perfiles = ref.watch(perfilesProvider).value ?? <Perfil>[];
    final saldos = ref.watch(saldosProvider).value ?? const <String, Dinero>{};
    final nombres = NombresMovimiento(
      categorias: {for (final c in categorias) c.id: c.nombre},
      cuentas: {for (final c in todasCuentas) c.id: c.nombre},
      perfiles: {for (final p in perfiles) p.id: p.nombre},
      personas: {for (final p in ref.watch(personasProvider).value ?? <Persona>[]) p.id: p.nombre},
    );
    final cuentaFiltrada = cuentasLibro.where((c) => c.id == filtros.cuentaId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EncabezadoPantalla(
          titulo: 'Movimientos',
          ayuda: 'Toca un movimiento para corregirlo. Lo eliminado se puede deshacer.',
          textoBoton: 'Registrar (Ctrl+N)',
          alBoton: () => abrirRegistroEnLote(context, ref),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _SelectorPeriodo(
                periodo: periodo,
                todos: filtros.todosLosMeses,
                alCambiar: (p) =>
                    notificador.cambiar((f) => f.copiar(periodo: p, todosLosMeses: false)),
                alTodos: (todos) => notificador.cambiar((f) => f.copiar(todosLosMeses: todos)),
              ),
              _Filtro<Cuenta>(
                etiqueta: 'Cuenta',
                valor: filtros.cuentaId,
                opciones: cuentasLibro,
                id: (c) => c.id,
                nombre: (c) => c.activa ? c.nombre : '${c.nombre} (archivada)',
                alCambiar: (v) => notificador.cambiar((f) => f.copiar(cuentaId: () => v)),
              ),
              _Filtro<Categoria>(
                etiqueta: 'Categoría',
                valor: filtros.categoriaId,
                opciones: categorias,
                id: (c) => c.id,
                nombre: (c) => c.tipo == TipoCategoria.ingreso ? '${c.nombre} (ingreso)' : c.nombre,
                alCambiar: (v) => notificador.cambiar((f) => f.copiar(categoriaId: () => v)),
              ),
              _Filtro<Perfil>(
                etiqueta: 'Perfil',
                valor: filtros.perfilId,
                opciones: perfiles,
                id: (p) => p.id,
                nombre: (p) => p.nombre,
                alCambiar: (v) => notificador.cambiar((f) => f.copiar(perfilId: () => v)),
              ),
              SizedBox(
                width: 220,
                child: TextFormField(
                  initialValue: filtros.texto,
                  decoration: const InputDecoration(
                    labelText: 'Buscar',
                    hintText: 'Nota, categoría o cuenta',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (t) => notificador.cambiar((f) => f.copiar(texto: t)),
                ),
              ),
              TextButton(onPressed: notificador.limpiar, child: const Text('Limpiar filtros')),
            ],
          ),
        ),
        if (cuentaFiltrada != null && cuentaFiltrada.controlaSaldo)
          _TarjetaSaldo(cuenta: cuentaFiltrada, saldo: saldos[cuentaFiltrada.id]),
        Expanded(
          child: VistaAsync(
            ref.watch(movimientosFiltradosProvider(filtro)),
            datos: (movimientos) {
              final visibles = movimientos
                  .where((m) => nombres.contiene(m, filtros.texto))
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Totales(visibles),
                  const Divider(height: 1),
                  Expanded(
                    child: visibles.isEmpty
                        ? const Center(child: Text('No hay movimientos con estos filtros.'))
                        : ListView.builder(
                            itemCount: visibles.length,
                            itemBuilder: (context, i) => _FilaMovimiento(visibles[i], nombres),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SelectorPeriodo extends StatelessWidget {
  const _SelectorPeriodo({
    required this.periodo,
    required this.todos,
    required this.alCambiar,
    required this.alTodos,
  });

  final Periodo periodo;
  final bool todos;
  final ValueChanged<Periodo> alCambiar;
  final ValueChanged<bool> alTodos;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'Mes anterior',
        onPressed: todos ? null : () => alCambiar(periodo.anterior),
        icon: const Icon(Icons.chevron_left),
      ),
      SizedBox(
        width: 140,
        child: Text(
          todos ? 'Todos los meses' : periodo.nombre,
          key: const Key('periodo_movimientos'),
          textAlign: TextAlign.center,
        ),
      ),
      IconButton(
        tooltip: 'Mes siguiente',
        onPressed: todos ? null : () => alCambiar(periodo.siguiente),
        icon: const Icon(Icons.chevron_right),
      ),
      FilterChip(label: const Text('Todos'), selected: todos, onSelected: alTodos),
    ],
  );
}

class _Filtro<T> extends StatelessWidget {
  const _Filtro({
    required this.etiqueta,
    required this.valor,
    required this.opciones,
    required this.id,
    required this.nombre,
    required this.alCambiar,
  });

  final String etiqueta;
  final String? valor;
  final List<T> opciones;
  final String Function(T) id;
  final String Function(T) nombre;
  final ValueChanged<String?> alCambiar;

  @override
  Widget build(BuildContext context) {
    // Si lo elegido ya no está en la lista (por ejemplo, tras cambiar de libro), se muestra
    // «Todas».
    final vigente = opciones.any((o) => id(o) == valor) ? valor : null;
    return SizedBox(
      width: 200,
      child: DropdownButtonFormField<String?>(
        key: ValueKey('$etiqueta-$vigente'),
        isExpanded: true,
        initialValue: vigente,
        decoration: InputDecoration(
          labelText: etiqueta,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
        items: [
          const DropdownMenuItem(child: Text('Todas')),
          for (final o in opciones) DropdownMenuItem(value: id(o), child: Text(nombre(o))),
        ],
        onChanged: alCambiar,
      ),
    );
  }
}

class _TarjetaSaldo extends StatelessWidget {
  const _TarjetaSaldo({required this.cuenta, required this.saldo});

  final Cuenta cuenta;
  final Dinero? saldo;

  @override
  Widget build(BuildContext context) {
    final esTarjeta = cuenta.tipo == TipoCuenta.tarjetaCredito;
    final texto = saldo == null
        ? '…'
        : esTarjeta
        ? 'deuda de ${(-saldo!).formatear()}'
        : saldo!.formatear();
    return Card(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: ListTile(
        leading: const Icon(Icons.account_balance_wallet_outlined),
        title: Text('Saldo de ${cuenta.nombre}: $texto', key: const Key('saldo_cuenta_filtrada')),
        subtitle: const Text('Calculado: saldo inicial + entradas − salidas.'),
        trailing: TextButton(
          onPressed: () async {
            final mensaje = await abrirAjusteSaldo(context, cuenta);
            if (mensaje != null && context.mounted) {
              avisar(context, mensaje);
            }
          },
          child: const Text('Ajustar al saldo real'),
        ),
      ),
    );
  }
}

class _Totales extends StatelessWidget {
  const _Totales(this.movimientos);

  final List<Movimiento> movimientos;

  @override
  Widget build(BuildContext context) {
    // Transferencias, ajustes, aportes y retiros no cuentan como gasto ni ingreso (5.2).
    Dinero total(TipoMovimiento tipo) =>
        Dinero.suma(movimientos.where((m) => m.tipo == tipo).map((m) => m.monto));
    final estilo = Theme.of(context).textTheme.titleSmall;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Wrap(
        spacing: 24,
        children: [
          Text('${movimientos.length} movimientos', style: estilo),
          Text(
            'Gastos: ${total(TipoMovimiento.gasto).formatear()}',
            key: const Key('total_gastos'),
            style: estilo,
          ),
          Text(
            'Ingresos: ${total(TipoMovimiento.ingreso).formatear()}',
            key: const Key('total_ingresos'),
            style: estilo,
          ),
        ],
      ),
    );
  }
}

class _FilaMovimiento extends ConsumerWidget {
  const _FilaMovimiento(this.movimiento, this.nombres);

  final Movimiento movimiento;
  final NombresMovimiento nombres;

  Future<void> _editar(BuildContext context, WidgetRef ref) async {
    if (movimiento.cuotaPrestamoId != null) {
      avisar(
        context,
        'Es parte del pago de una cuota del préstamo: para corregirlo, deshaz el pago en «Préstamo» '
        'y vuelve a pagarlo.',
      );
      return;
    }
    if (movimiento.tipo == TipoMovimiento.ajuste) {
      avisar(context, 'Un ajuste no se edita: elimínalo y vuelve a ajustar al saldo real.');
      return;
    }
    if (_esCompraDiferida) {
      avisar(context, 'Es una compra diferida: para cambiarla, elimínala y regístrala de nuevo.');
      return;
    }
    if (RepositorioMovimientos.tiposEntreLibros.contains(movimiento.tipo)) {
      await abrirAporte(context, tipo: movimiento.tipo, existente: movimiento);
      return;
    }
    final guardado = await abrirEdicionMovimiento(context, movimiento);
    if (!guardado || movimiento.tipo != TipoMovimiento.gasto || !context.mounted) {
      return;
    }
    // Tras corregir un gasto, el mismo aviso del presupuesto que al registrarlo (5.6).
    final editado = await ref.read(repoMovimientosProvider).porId(movimiento.id);
    if (editado?.categoriaId == null || !context.mounted) {
      return;
    }
    final aviso = await ref
        .read(repoPresupuestosProvider)
        .avisoParaGasto(editado!.categoriaId!, editado.fecha);
    if (aviso != null && context.mounted) {
      avisar(context, aviso.mensaje);
    }
  }

  /// El gasto completo de una compra diferida (sus intereses son gastos normales).
  bool get _esCompraDiferida =>
      movimiento.compraDiferidaId != null &&
      movimiento.categoriaId != IdsSemilla.categoriaInteresesTarjeta;

  static const _avisoDiferida =
      'Es una compra diferida: también se borran sus cuotas y los intereses ya cobrados.\n';

  static const _avisoCuota =
      'Es parte del pago de una cuota del préstamo: se deshace el pago completo (también el otro '
      'movimiento de la cuota) y la cuota vuelve a pendiente.\n';

  Future<void> _eliminar(BuildContext context, WidgetRef ref) async {
    final titulo = nombres.titulo(movimiento);
    final seguro = await confirmar(
      context,
      titulo: '¿Eliminar este movimiento?',
      mensaje:
          '$titulo · ${montoConSigno(movimiento)} · ${movimiento.fecha.corta}\n'
          '${movimiento.cuotaPrestamoId == null ? '' : _avisoCuota}'
          '${_esCompraDiferida ? _avisoDiferida : ''}'
          'Dejará de contar en saldos y totales. Podrás deshacerlo enseguida.',
      accion: 'Eliminar',
    );
    if (!seguro || !context.mounted) {
      return;
    }
    final repo = ref.read(repoMovimientosProvider);
    await repo.eliminar(movimiento.id);
    if (context.mounted) {
      avisar(
        context,
        'Se eliminó «$titulo» por ${montoConSigno(movimiento)}.',
        accion: 'Deshacer',
        alAccion: () => repo.restaurar(movimiento.id),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = movimiento;
    final esquema = Theme.of(context).colorScheme;
    final color = switch (m.tipo) {
      TipoMovimiento.gasto => esquema.error,
      TipoMovimiento.ingreso => esquema.exito,
      _ => null,
    };
    final detalle = [
      m.fecha.corta,
      ?nombres.cuenta(m),
      ?nombres.perfiles[m.perfilId],
      ?m.nota,
    ].join(' · ');
    return ListTile(
      leading: Icon(_iconosTipo[m.tipo]),
      title: Text(nombres.titulo(m)),
      subtitle: Text(detalle, maxLines: 2, overflow: TextOverflow.ellipsis),
      onTap: () => _editar(context, ref),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            montoConSigno(m),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Opciones del movimiento',
            onSelected: (opcion) =>
                opcion == 'editar' ? _editar(context, ref) : _eliminar(context, ref),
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
