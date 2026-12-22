import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/campo_fecha.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tasa.dart';
import '../../core/texto.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../datos/importar_tabla_banco.dart';
import '../../datos/plantilla_prestamo.dart';
import '../../datos/semillas.dart';
import '../../motores/amortizacion_alemana.dart';
import '../../repositorios/repositorio_prestamos.dart';
import 'archivo_prestamo_ui.dart';
import 'tabla_cuotas.dart';

const nombresConvencion = {
  ConvencionInteres.mensual30360: 'Mensual 30/360 (tasa ÷ 12)',
  ConvencionInteres.diasReales360: 'Días reales / 360',
  ConvencionInteres.diasReales365: 'Días reales / 365',
};

/// Cuentas personales de las que el banco puede debitar la cuota: banco o ahorro, activas.
List<Cuenta> cuentasDeDebito(List<Cuenta> personales) => [
  for (final c in personales)
    if (c.activa && c.controlaSaldo && c.tipo != TipoCuenta.tarjetaCredito) c,
];

/// Valida la fecha tope escrita: vacía o un día del 1 al 31.
String? validarDiaDebito(String? texto) {
  final t = (texto ?? '').trim();
  if (t.isEmpty) {
    return null;
  }
  final dia = int.tryParse(t);
  return dia == null || dia < 1 || dia > 31 ? 'Un día del 1 al 31.' : null;
}

enum _Vista { calculada, banco }

/// Crea un préstamo (Hitos 13 y 19): con los datos se calcula la tabla alemana; si se importa la
/// del banco (un Excel, la plantilla o un CSV, elegido o arrastrado a la pantalla), se guarda esa
/// y, si es la plantilla, sus datos llenan el formulario. Antes de guardar se ven ambas tablas y su
/// comparación.
class FormularioPrestamo extends ConsumerStatefulWidget {
  const FormularioPrestamo({required this.alGuardar, this.alCancelar, super.key});

  final ValueChanged<String> alGuardar;
  final VoidCallback? alCancelar;

  @override
  ConsumerState<FormularioPrestamo> createState() => _FormularioPrestamoState();
}

class _FormularioPrestamoState extends ConsumerState<FormularioPrestamo> {
  final _clave = GlobalKey<FormState>();
  final _nombre = TextEditingController(text: 'Préstamo del negocio');
  final _entidad = TextEditingController();
  final _monto = TextEditingController();
  final _tasa = TextEditingController();
  final _plazo = TextEditingController();
  final _desembolso = TextEditingController();
  final _primera = TextEditingController();
  final _seguros = TextEditingController();
  final _yaPagadas = TextEditingController(text: '0');
  final _diaDebito = TextEditingController();
  var _convencion = ConvencionInteres.mensual30360;
  String? _cuentaId;
  String? _cuentaDebitoId;
  List<Cuota>? _calculada;
  TablaImportada? _banco;
  ArchivoElegido? _archivo;
  String? _error;
  var _vista = _Vista.calculada;
  var _guardando = false;

  @override
  void initState() {
    super.initState();
    // Un archivo soltado antes de que el formulario apareciera (por ejemplo, sin préstamos).
    WidgetsBinding.instance.addPostFrameCallback((_) => _tomarSoltado());
  }

  @override
  void dispose() {
    for (final c in [
      _nombre,
      _entidad,
      _monto,
      _tasa,
      _plazo,
      _desembolso,
      _primera,
      _seguros,
      _yaPagadas,
      _diaDebito,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  DatosPrestamo _datos() => DatosPrestamo(
    monto: CampoDinero.leer(_monto)!,
    tasaAnual: Tasa.parsear(_tasa.text).valorOLanzar,
    plazoMeses: int.parse(_plazo.text.trim()),
    fechaDesembolso: CampoFecha.leer(_desembolso)!,
    fechaPrimeraCuota: CampoFecha.leer(_primera)!,
    convencion: _convencion,
    segurosPorCuota: CampoDinero.leer(_seguros) ?? Dinero.cero,
  );

  /// Valida el formulario y calcula la tabla; `null` (y el error a la vista) si algo falla.
  List<Cuota>? _calcular() {
    if (!_clave.currentState!.validate()) {
      return null;
    }
    final resultado = calcularTablaAlemana(_datos());
    setState(() {
      switch (resultado) {
        case Exito(valor: final tabla):
          _calculada = tabla;
          _error = null;
          if (_banco == null) {
            _vista = _Vista.calculada;
          }
        case Fallo(:final error):
          _error = mensajeDeError(error);
      }
    });
    return resultado.valorONulo;
  }

  Future<void> _elegir() async {
    final elegido = await ref.read(lectorArchivoPrestamoProvider)();
    if (elegido != null && mounted) {
      await _importar(elegido);
    }
  }

  void _tomarSoltado() {
    if (!mounted) {
      return;
    }
    final soltado = ref.read(archivoSoltadoProvider.notifier).tomar();
    if (soltado != null) {
      _importar(soltado);
    }
  }

  Future<void> _importar(ArchivoElegido elegido, {bool revisarColumnas = false}) async {
    final importacion = await importarArchivoPrestamo(
      context,
      elegido,
      revisarColumnas: revisarColumnas,
    );
    if (importacion == null || !mounted) {
      return;
    }
    setState(() {
      _archivo = elegido;
      _banco = importacion.tabla;
      _vista = _Vista.banco;
      _llenarDesde(importacion.archivo, importacion.tabla.cuotas);
    });
  }

  /// Lo que trae la plantilla llena el formulario; lo que no, se deduce de la tabla si el campo
  /// está vacío (monto = capital total, plazo = número de cuotas, primera cuota).
  void _llenarDesde(ArchivoPrestamo archivo, List<Cuota> cuotas) {
    void poner(TextEditingController c, String? valor, {bool siVacio = false}) {
      if (valor != null && (!siVacio || c.text.trim().isEmpty)) {
        c.text = valor;
      }
    }

    poner(_nombre, archivo.dato(CampoPrestamo.nombre));
    poner(_entidad, archivo.dato(CampoPrestamo.entidad));
    poner(_monto, archivo.monto?.formatear(conSimbolo: false));
    poner(_tasa, archivo.tasa?.formatear(separadorDecimal: ',').replaceAll(' %', ''));
    poner(_plazo, archivo.plazo?.toString());
    poner(_desembolso, archivo.desembolso?.corta);
    poner(_diaDebito, archivo.diaDebito?.toString());
    poner(_yaPagadas, archivo.yaPagadas?.toString());
    if (cuotas.isNotEmpty) {
      final capital = Dinero.suma(cuotas.map((c) => c.capital));
      poner(_monto, capital.formatear(conSimbolo: false), siVacio: true);
      poner(_plazo, '${cuotas.length}', siVacio: true);
      poner(_primera, cuotas.first.fechaVencimiento.corta);
    }
    if (archivo.cuentaDebito case final nombre?) {
      final personales = cuentasDeDebito(
        ref.read(cuentasDelLibroProvider(IdsSemilla.libroPersonal)).value ?? const [],
      );
      _cuentaDebitoId = personales
          .where((c) => normalizarBusqueda(c.nombre) == normalizarBusqueda(nombre))
          .firstOrNull
          ?.id;
    }
  }

  Future<void> _guardar() async {
    final calculada = _calcular();
    if (calculada == null) {
      return;
    }
    final banco = _banco;
    setState(() => _guardando = true);
    final resultado = await ref
        .read(repoPrestamosProvider)
        .crear(
          NuevoPrestamo(
            nombre: _nombre.text,
            entidad: _entidad.text,
            datos: _datos(),
            cuentaPagoId: _cuentaId!,
            cuentaDebitoId: _cuentaDebitoId,
            diaDebito: int.tryParse(_diaDebito.text.trim()),
          ),
          tabla: banco?.cuotas ?? calculada,
          fuente: banco == null ? FuenteTabla.calculada : FuenteTabla.importada,
          cuotasYaPagadas: int.parse(_yaPagadas.text.trim()),
        );
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case Exito(valor: final id):
        widget.alGuardar(id);
      case Fallo(:final error):
        setState(() {
          _guardando = false;
          _error = mensajeDeError(error);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(archivoSoltadoProvider, (_, archivo) {
      if (archivo != null) {
        _tomarSoltado();
      }
    });
    final calculada = _calculada;
    final banco = _banco;
    final diferencias = calculada != null && banco != null
        ? compararTablas(calculada, banco.cuotas)
        : null;
    final tabla = switch (_vista) {
      _Vista.banco => banco?.cuotas ?? calculada,
      _Vista.calculada => calculada ?? banco?.cuotas,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _formulario(tabla),
        if (diferencias != null) TarjetaComparacion(diferencias),
        if (banco != null && banco.avisos.isNotEmpty) TarjetaAvisos(banco.avisos),
        if (calculada != null && banco != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: SegmentedButton<_Vista>(
              segments: const [
                ButtonSegment(value: _Vista.calculada, label: Text('Tabla calculada')),
                ButtonSegment(value: _Vista.banco, label: Text('Tabla del banco')),
              ],
              selected: {_vista},
              onSelectionChanged: (s) => setState(() => _vista = s.single),
            ),
          ),
        if (tabla != null) ...[
          TarjetaResumenTabla(tabla),
          TablaCuotas(
            tabla,
            diferentes: {for (final d in diferencias ?? const <DiferenciaCuota>[]) d.numero},
          ),
        ],
      ],
    );
  }

  Widget _formulario(List<Cuota>? tabla) {
    final cuentas =
        (ref.watch(cuentasDelLibroProvider(IdsSemilla.libroNegocio)).value ?? <Cuenta>[])
            .where((c) => c.activa && c.controlaSaldo)
            .toList();
    if (_cuentaId == null && cuentas.length == 1) {
      _cuentaId = cuentas.single.id;
    }
    final personales = cuentasDeDebito(
      ref.watch(cuentasDelLibroProvider(IdsSemilla.libroPersonal)).value ?? const [],
    );
    final hoy = Fecha.desdeDateTime(ref.watch(relojProvider)());
    final vencidas = tabla?.where((c) => c.fechaVencimiento.esAntesDe(hoy)).length ?? 0;
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _clave,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Consejo: descarga la plantilla, llénala en Excel con la tabla del banco y '
                'arrástrala a esta pantalla. La app llena los datos y revisa la tabla.',
                style: tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _ancho(
                    TextFormField(
                      controller: _nombre,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        border: OutlineInputBorder(),
                      ),
                      validator: (t) => (t ?? '').trim().isEmpty ? 'Ponle un nombre.' : null,
                    ),
                  ),
                  _ancho(
                    TextFormField(
                      controller: _entidad,
                      decoration: const InputDecoration(
                        labelText: 'Banco o cooperativa',
                        border: OutlineInputBorder(),
                      ),
                      validator: (t) => (t ?? '').trim().isEmpty ? 'Escribe la entidad.' : null,
                    ),
                  ),
                  _ancho(
                    DropdownButtonFormField<String>(
                      // Se recrea cuando llegan las cuentas, para tomar la preseleccionada.
                      key: ValueKey('cuenta_pago_${cuentas.length}'),
                      isExpanded: true,
                      initialValue: cuentas.any((c) => c.id == _cuentaId) ? _cuentaId : null,
                      decoration: const InputDecoration(
                        labelText: 'Se paga desde',
                        helperText: 'Cuenta de Casa Mirador',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final c in cuentas)
                          DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                      ],
                      validator: (v) => v == null
                          ? cuentas.isEmpty
                                ? 'Crea antes la cuenta del negocio en Cuentas.'
                                : 'Elige la cuenta.'
                          : null,
                      onChanged: (v) => setState(() => _cuentaId = v),
                    ),
                  ),
                  _ancho(
                    DropdownButtonFormField<String?>(
                      key: ValueKey('cuenta_debito_${personales.length}_$_cuentaDebitoId'),
                      isExpanded: true,
                      initialValue: personales.any((c) => c.id == _cuentaDebitoId)
                          ? _cuentaDebitoId
                          : null,
                      decoration: const InputDecoration(
                        labelText: 'El banco lo debita de',
                        helperText: 'Si sale de tu cuenta personal',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(child: Text('De la cuenta de pago')),
                        for (final c in personales)
                          DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                      ],
                      onChanged: (v) => setState(() => _cuentaDebitoId = v),
                    ),
                  ),
                  _ancho(
                    TextFormField(
                      controller: _diaDebito,
                      textAlign: TextAlign.right,
                      decoration: const InputDecoration(
                        labelText: 'Fecha tope',
                        prefixText: 'Día ',
                        helperText: 'Del mes, cuando te debitan',
                        border: OutlineInputBorder(),
                      ),
                      validator: validarDiaDebito,
                    ),
                  ),
                  _ancho(CampoDinero(controlador: _monto, etiqueta: 'Monto', permitirCero: false)),
                  _ancho(
                    TextFormField(
                      controller: _tasa,
                      textAlign: TextAlign.right,
                      decoration: const InputDecoration(
                        labelText: 'Tasa anual',
                        suffixText: '%',
                        border: OutlineInputBorder(),
                      ),
                      validator: (t) => Tasa.parsear(t ?? '').errorONulo?.mensaje,
                    ),
                  ),
                  _ancho(
                    TextFormField(
                      controller: _plazo,
                      textAlign: TextAlign.right,
                      decoration: const InputDecoration(
                        labelText: 'Plazo',
                        suffixText: 'meses',
                        border: OutlineInputBorder(),
                      ),
                      validator: (t) {
                        final meses = int.tryParse((t ?? '').trim());
                        return meses == null || meses < 1 || meses > plazoMaximoMeses
                            ? 'Entre 1 y $plazoMaximoMeses meses.'
                            : null;
                      },
                    ),
                  ),
                  _ancho(CampoFecha(controlador: _desembolso, etiqueta: 'Desembolso')),
                  _ancho(CampoFecha(controlador: _primera, etiqueta: 'Primera cuota')),
                  _ancho(
                    CampoDinero(
                      controlador: _seguros,
                      etiqueta: 'Seguros por cuota',
                      obligatorio: false,
                    ),
                  ),
                  SizedBox(
                    width: 2 * 250 + 16,
                    child: DropdownButtonFormField<ConvencionInteres>(
                      isExpanded: true,
                      initialValue: _convencion,
                      decoration: const InputDecoration(
                        labelText: 'Cálculo del interés',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final MapEntry(key: c, value: nombre) in nombresConvencion.entries)
                          DropdownMenuItem(value: c, child: Text(nombre)),
                      ],
                      onChanged: (c) => setState(() => _convencion = c!),
                    ),
                  ),
                  _ancho(
                    TextFormField(
                      controller: _yaPagadas,
                      textAlign: TextAlign.right,
                      decoration: const InputDecoration(
                        labelText: 'Cuotas ya pagadas',
                        helperText: 'Antes de usar JJ Wallet',
                        border: OutlineInputBorder(),
                      ),
                      validator: (t) {
                        final n = int.tryParse((t ?? '').trim());
                        return n == null || n < 0 ? 'Escribe 0 o más.' : null;
                      },
                    ),
                  ),
                ],
              ),
              if (vencidas > 0) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        vencidas == 1
                            ? 'Según las fechas, ya venció 1 cuota. Las cuotas ya pagadas se '
                                  'marcan sin registrar movimientos: ese dinero ya salió antes del '
                                  'saldo inicial de la cuenta.'
                            : 'Según las fechas, ya vencieron $vencidas cuotas. Las cuotas ya '
                                  'pagadas se marcan sin registrar movimientos: ese dinero ya salió '
                                  'antes del saldo inicial de la cuenta.',
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _yaPagadas.text = '$vencidas'),
                      child: Text('Usar $vencidas'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              TextoError(_error),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: _calcular,
                    icon: const Icon(Icons.calculate_outlined),
                    label: const Text('Calcular tabla'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _elegir,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Importar desde Excel o CSV'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => descargarPlantilla(context, ref),
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Descargar plantilla'),
                  ),
                  if (_archivo case final archivo?)
                    TextButton(
                      onPressed: () => _importar(archivo, revisarColumnas: true),
                      child: const Text('Revisar columnas'),
                    ),
                  FilledButton.icon(
                    onPressed: _guardando ? null : _guardar,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _banco == null ? 'Guardar préstamo' : 'Guardar con la tabla del banco',
                    ),
                  ),
                  if (widget.alCancelar != null)
                    TextButton(onPressed: widget.alCancelar, child: const Text('Cancelar')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _ancho(Widget campo) => SizedBox(width: 250, child: campo);
}
