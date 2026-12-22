import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tasa.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../motores/rol_anual.dart';
import '../../repositorios/repositorio_rol.dart';
import 'formulario_concepto.dart';

/// Rol de pagos por año (Hito 8): haber, SBU, conceptos y vista previa del sueldo del mes.
class PantallaRol extends ConsumerStatefulWidget {
  const PantallaRol({super.key});

  @override
  ConsumerState<PantallaRol> createState() => _PantallaRolState();
}

class _PantallaRolState extends ConsumerState<PantallaRol> {
  int _anio = Fecha.hoy().anio;

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      const EncabezadoPantalla(
        titulo: 'Rol de pagos',
        ayuda:
            'Haber, SBU y conceptos de cada año. Con ellos se calcula el sueldo sugerido del mes.',
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Año anterior',
              onPressed: () => setState(() => _anio--),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '$_anio',
              key: const Key('anio_rol'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            IconButton(
              tooltip: 'Año siguiente',
              onPressed: () => setState(() => _anio++),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
      VistaAsync(
        ref.watch(rolDelAnioProvider(_anio)),
        datos: (rol) =>
            rol == null ? _SinRol(anio: _anio) : _EditorRol(key: ValueKey(rol.rol.id), rol: rol),
      ),
    ],
  );
}

class _SinRol extends ConsumerWidget {
  const _SinRol({required this.anio});

  final int anio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final anterior = ref.watch(rolDelAnioProvider(anio - 1)).value;
    return Card(
      margin: const EdgeInsets.all(24),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Todavía no hay rol de $anio.', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (anterior != null)
                  FilledButton.icon(
                    onPressed: () async {
                      final r = await ref
                          .read(repoRolProvider)
                          .copiar(desde: anio - 1, hacia: anio);
                      if (r case Fallo(:final error) when context.mounted) {
                        avisar(context, mensajeDeError(error));
                      }
                    },
                    icon: const Icon(Icons.copy),
                    label: Text('Copiar el rol de ${anio - 1}'),
                  ),
                OutlinedButton.icon(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => _DialogoCrearRol(anio: anio),
                  ),
                  icon: const Icon(Icons.add),
                  label: Text('Crear rol $anio desde cero'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogoCrearRol extends ConsumerStatefulWidget {
  const _DialogoCrearRol({required this.anio});

  final int anio;

  @override
  ConsumerState<_DialogoCrearRol> createState() => _DialogoCrearRolState();
}

class _DialogoCrearRolState extends ConsumerState<_DialogoCrearRol> {
  final _clave = GlobalKey<FormState>();
  final _haber = TextEditingController();
  final _sbu = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _haber.dispose();
    _sbu.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final r = await ref
        .read(repoRolProvider)
        .crear(anio: widget.anio, haber: CampoDinero.leer(_haber)!, sbu: CampoDinero.leer(_sbu)!);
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
    title: Text('Rol de ${widget.anio}'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _clave,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Se crea con los conceptos habituales (Seguridad social, décimos, fondos de reserva y '
              'descuentos fijos en \$0). Luego ajustas los montos.',
            ),
            const SizedBox(height: 16),
            CampoDinero(
              controlador: _haber,
              etiqueta: 'Haber mensual',
              permitirCero: false,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            CampoDinero(
              controlador: _sbu,
              etiqueta: 'Salario básico unificado (SBU)',
              permitirCero: false,
              alEnviar: _crear,
            ),
            const SizedBox(height: 8),
            TextoError(_error),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
      FilledButton(onPressed: _crear, child: const Text('Crear')),
    ],
  );
}

class _EditorRol extends ConsumerStatefulWidget {
  const _EditorRol({required this.rol, super.key});

  final RolCompleto rol;

  @override
  ConsumerState<_EditorRol> createState() => _EditorRolState();
}

class _EditorRolState extends ConsumerState<_EditorRol> {
  late final _haber = TextEditingController(
    text: widget.rol.rol.haber.formatear(conSimbolo: false),
  );
  late final _sbu = TextEditingController(text: widget.rol.rol.sbu.formatear(conSimbolo: false));

  @override
  void initState() {
    super.initState();
    _haber.addListener(() => setState(() {}));
    _sbu.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _haber.dispose();
    _sbu.dispose();
    super.dispose();
  }

  Dinero? _leer(TextEditingController c) {
    final monto = Dinero.parsear(c.text).valorONulo;
    return monto != null && monto.esPositivo ? monto : null;
  }

  bool get _cambiado => _leer(_haber) != widget.rol.rol.haber || _leer(_sbu) != widget.rol.rol.sbu;

  Future<void> _guardar() async {
    final haber = _leer(_haber);
    final sbu = _leer(_sbu);
    if (haber == null || sbu == null) {
      avisar(context, 'Revisa el haber y el SBU: deben ser montos mayores que cero.');
      return;
    }
    await ref.read(repoRolProvider).fijarHaberYSbu(widget.rol.rol.id, haber: haber, sbu: sbu);
    if (mounted) {
      avisar(context, 'Se guardó el rol de ${widget.rol.rol.anio}.');
    }
  }

  static String _descripcion(RolConcepto c) {
    final base = switch (c.baseCalculo) {
      BaseCalculoRol.fijo => 'monto fijo',
      BaseCalculoRol.porcentajeHaber => '${Tasa.ppm(c.valor).formatear()} del haber',
      BaseCalculoRol.haberDiv12 => 'haber ÷ 12',
      BaseCalculoRol.sbuDiv12 => 'SBU ÷ 12',
    };
    final tipo = c.tipo == TipoConceptoRol.ingreso ? 'Ingreso' : 'Descuento';
    final dondeVa = c.tipo == TipoConceptoRol.ingreso
        ? (c.descontadoEnRol ? 'se cobra con el sueldo' : 'se cobra aparte')
        : (c.descontadoEnRol ? 'se resta en el rol' : 'se paga por fuera');
    return '$tipo · $base · $dondeVa';
  }

  Future<void> _quitar(RolConcepto c) async {
    final repo = ref.read(repoRolProvider);
    await repo.quitarConcepto(c.id);
    if (mounted) {
      avisar(
        context,
        'Se quitó «${c.nombre}» del rol.',
        accion: 'Deshacer',
        alAccion: () => repo.restaurarConcepto(c.id),
      );
    }
  }

  Future<void> _mover(int desde, int hasta) {
    final ids = widget.rol.conceptos.map((c) => c.id).toList();
    final id = ids.removeAt(desde);
    ids.insert(hasta, id);
    return ref.read(repoRolProvider).reordenarConceptos(ids);
  }

  @override
  Widget build(BuildContext context) {
    final rol = widget.rol;
    // Vista previa: con lo que la persona está escribiendo, aunque todavía no lo haya guardado.
    final datos = DatosRol(
      anio: rol.rol.anio,
      haber: _leer(_haber) ?? rol.rol.haber,
      sbu: _leer(_sbu) ?? rol.rol.sbu,
      conceptos: rol.datos.conceptos,
    );
    final calculo = calcularRol(datos);
    final tema = Theme.of(context);
    final cifras = const TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

    Widget filaTotal(String texto, String monto, {Key? clave, bool fuerte = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: fuerte ? tema.textTheme.titleMedium : null)),
          Text(monto, key: clave, style: fuerte ? tema.textTheme.titleMedium : cifras),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CampoDinero(controlador: _haber, etiqueta: 'Haber mensual'),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CampoDinero(controlador: _sbu, etiqueta: 'SBU'),
              ),
              const SizedBox(width: 16),
              FilledButton(onPressed: _cambiado ? _guardar : null, child: const Text('Guardar')),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Vista previa del mes', style: tema.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  filaTotal('Haber', datos.haber.formatear()),
                  filaTotal('+ Ingresos en el rol', calculo.ingresosEnRol.formatear()),
                  filaTotal('− Descuentos en el rol', calculo.descuentosEnRol.formatear()),
                  const Divider(),
                  filaTotal(
                    'Sueldo sugerido del mes',
                    calculo.ingresoSugerido.formatear(),
                    clave: const Key('sueldo_sugerido'),
                    fuerte: true,
                  ),
                  if (!calculo.ingresosFuera.esCero || !calculo.descuentosFuera.esCero) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Aparte del rol: ingresos ${calculo.ingresosFuera.formatear()} · '
                      'descuentos ${calculo.descuentosFuera.formatear()}',
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text('Conceptos', style: tema.textTheme.titleMedium)),
              TextButton.icon(
                onPressed: () => abrirFormularioConcepto(context, rolId: rol.rol.id),
                icon: const Icon(Icons.add),
                label: const Text('Agregar concepto'),
              ),
            ],
          ),
          for (final (i, linea) in calculo.lineas.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(rol.conceptos[i].nombre),
              subtitle: Text(_descripcion(rol.conceptos[i])),
              onTap: () =>
                  abrirFormularioConcepto(context, rolId: rol.rol.id, concepto: rol.conceptos[i]),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${linea.concepto.tipo == TipoConceptoRol.ingreso ? '+' : '−'}'
                    '${linea.monto.formatear()}',
                    style: cifras.copyWith(
                      color: linea.concepto.enRol ? null : tema.disabledColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Opciones de «${rol.conceptos[i].nombre}»',
                    onSelected: (o) => switch (o) {
                      'editar' => abrirFormularioConcepto(
                        context,
                        rolId: rol.rol.id,
                        concepto: rol.conceptos[i],
                      ),
                      'subir' => _mover(i, i - 1),
                      'bajar' => _mover(i, i + 1),
                      _ => _quitar(rol.conceptos[i]),
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'editar', child: Text('Editar')),
                      if (i > 0) const PopupMenuItem(value: 'subir', child: Text('Subir')),
                      if (i < calculo.lineas.length - 1)
                        const PopupMenuItem(value: 'bajar', child: Text('Bajar')),
                      const PopupMenuItem(value: 'quitar', child: Text('Quitar')),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
