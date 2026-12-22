import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/campo_sugerencias.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tasa.dart';
import '../../core/texto.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../repositorios/repositorio_movimientos.dart';
import '../../repositorios/repositorio_presupuestos.dart';
import '../presupuesto/pantalla_presupuesto.dart';
import 'lote.dart';

/// Abre el registro en lote (Ctrl+N). Al cerrarlo con Esc, muestra el resumen del lote.
Future<void> abrirRegistroEnLote(
  BuildContext context,
  WidgetRef ref, {
  TipoMovimiento tipo = TipoMovimiento.gasto,
}) async {
  final lote = <MovimientoDelLote>[];
  await showDialog<void>(
    context: context,
    builder: (_) => FormularioRegistro(
      lote: lote,
      libroInicial: ref.read(libroActivoProvider),
      tipoInicial: tipo,
    ),
  );
  if (lote.isNotEmpty && context.mounted) {
    await mostrarResumenLote(context, lote);
  }
}

const _nombresTipo = {
  TipoMovimiento.gasto: 'Gasto',
  TipoMovimiento.ingreso: 'Ingreso',
  TipoMovimiento.transferencia: 'Transferencia',
};

/// Formulario de registro por teclado (Hito 5).
///
/// Orden: atajo → monto → categoría → cuenta → perfil → nota. La fecha se cambia desde cualquier
/// campo con ↑/↓ (un día) y Ctrl+↑/↓ (una semana) y se hereda al registro siguiente. Enter guarda
/// y deja el formulario listo; Esc cierra. Ctrl+G, Ctrl+I y Ctrl+T eligen gasto, ingreso o
/// transferencia; Ctrl+L cambia de libro.
class FormularioRegistro extends ConsumerStatefulWidget {
  const FormularioRegistro({
    required this.lote,
    required this.libroInicial,
    this.tipoInicial = TipoMovimiento.gasto,
    super.key,
  });

  /// Se va llenando con cada movimiento guardado; quien abre el formulario lo resume al cerrar.
  final List<MovimientoDelLote> lote;
  final String libroInicial;

  /// Con qué tipo se abre (los botones grandes del Inicio abren gasto o ingreso).
  final TipoMovimiento tipoInicial;

  @override
  ConsumerState<FormularioRegistro> createState() => _FormularioRegistroState();
}

class _FormularioRegistroState extends ConsumerState<FormularioRegistro> {
  late String _libroId = widget.libroInicial;
  late TipoMovimiento _tipo = widget.tipoInicial;
  Fecha _fecha = Fecha.hoy();
  Categoria? _categoria;
  Cuenta? _cuenta;
  Cuenta? _destino;
  Perfil? _perfil;
  bool _guardando = false;
  String? _error;

  /// Compra con tarjeta de crédito diferida en cuotas (Hito 16). Se desmarca tras cada registro.
  bool _diferir = false;
  final _cCuotas = TextEditingController();
  final _cTasa = TextEditingController(text: '0');

  /// Aviso del presupuesto tras guardar un gasto (5.6), con su color del semáforo.
  AvisoPresupuesto? _aviso;

  final _cAtajo = TextEditingController();
  final _cMonto = TextEditingController();
  final _cCategoria = TextEditingController();
  final _cCuenta = TextEditingController();
  final _cDestino = TextEditingController();
  final _cPerfil = TextEditingController();
  final _cNota = TextEditingController();

  final _fAtajo = FocusNode(debugLabel: 'atajo');
  final _fMonto = FocusNode(debugLabel: 'monto');
  final _fCategoria = FocusNode(debugLabel: 'categoria');
  final _fCuenta = FocusNode(debugLabel: 'cuenta');
  final _fDestino = FocusNode(debugLabel: 'destino');
  final _fPerfil = FocusNode(debugLabel: 'perfil');
  final _fNota = FocusNode(debugLabel: 'nota');

  @override
  void initState() {
    super.initState();
    _cargarCuentaRecordada();
  }

  @override
  void dispose() {
    for (final c in [
      _cAtajo,
      _cMonto,
      _cCategoria,
      _cCuenta,
      _cDestino,
      _cPerfil,
      _cNota,
      _cCuotas,
      _cTasa,
    ]) {
      c.dispose();
    }
    for (final f in [_fAtajo, _fMonto, _fCategoria, _fCuenta, _fDestino, _fPerfil, _fNota]) {
      f.dispose();
    }
    super.dispose();
  }

  /// La última cuenta usada en este libro, si sigue activa.
  Future<void> _cargarCuentaRecordada() async {
    final libro = _libroId;
    final id = await ref.read(repoAjustesProvider).ultimaCuenta(libro);
    if (id == null) {
      return;
    }
    final cuenta = await ref.read(repoCuentasProvider).porId(id);
    if (!mounted || libro != _libroId || cuenta == null || !cuenta.activa) {
      return;
    }
    if (_cuenta == null) {
      setState(() => _fijarCuenta(cuenta));
    }
  }

  void _fijarCuenta(Cuenta? cuenta) {
    _cuenta = cuenta;
    _cCuenta.text = cuenta?.nombre ?? '';
  }

  void _fijarCategoria(Categoria? categoria) {
    _categoria = categoria;
    _cCategoria.text = categoria?.nombre ?? '';
  }

  void _fijarPerfil(Perfil? perfil) {
    _perfil = perfil;
    _cPerfil.text = perfil?.nombre ?? '';
  }

  void _cambiarTipo(TipoMovimiento tipo) {
    if (tipo == _tipo) {
      return;
    }
    setState(() {
      _tipo = tipo;
      _fijarCategoria(null);
      _destino = null;
      _cDestino.clear();
      if (tipo != TipoMovimiento.gasto) {
        _fijarPerfil(null);
      }
      _error = null;
    });
  }

  void _cambiarLibro(List<Libro> libros) {
    if (libros.length < 2) {
      return;
    }
    final i = libros.indexWhere((l) => l.id == _libroId);
    setState(() {
      _libroId = libros[(i + 1) % libros.length].id;
      _fijarCategoria(null);
      _fijarCuenta(null);
      _destino = null;
      _cDestino.clear();
      _cAtajo.clear();
      _error = null;
    });
    _cargarCuentaRecordada();
  }

  void _moverFecha(int dias) => setState(() => _fecha = _fecha.sumarDias(dias));

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: DateTime(_fecha.anio, _fecha.mes, _fecha.dia),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (elegida != null) {
      setState(() => _fecha = Fecha.desdeDateTime(elegida));
    }
  }

  void _aplicarAtajo(
    Atajo atajo,
    List<Categoria> categorias,
    List<Cuenta> cuentas,
    List<Perfil> perfiles,
  ) {
    final categoria = categorias.where((c) => c.id == atajo.categoriaId).firstOrNull;
    if (categoria == null) {
      setState(() => _error = 'La categoría del atajo «${atajo.nombre}» ya no está activa.');
      return;
    }
    setState(() {
      _tipo = categoria.tipo == TipoCategoria.ingreso
          ? TipoMovimiento.ingreso
          : TipoMovimiento.gasto;
      _fijarCategoria(categoria);
      if (atajo.monto != null) {
        _cMonto.text = atajo.monto!.formatear(conSimbolo: false);
      }
      final cuenta = cuentas.where((c) => c.id == atajo.cuentaId).firstOrNull;
      if (cuenta != null) {
        _fijarCuenta(cuenta);
      }
      _fijarPerfil(
        _tipo == TipoMovimiento.gasto
            ? perfiles.where((p) => p.id == atajo.perfilId).firstOrNull
            : null,
      );
      _cAtajo.clear();
      _error = null;
    });
    // Con monto en el atajo, Enter ya guarda; si no, se escribe el monto.
    _fMonto.requestFocus();
  }

  void _mostrarError(String mensaje, FocusNode foco) {
    setState(() => _error = mensaje);
    foco.requestFocus();
  }

  Future<void> _guardar() async {
    if (_guardando) {
      return;
    }
    final resultadoMonto = Dinero.parsear(_cMonto.text);
    final monto = resultadoMonto.valorONulo;
    if (monto == null || !monto.esPositivo) {
      return _mostrarError(
        monto == null ? resultadoMonto.errorONulo!.mensaje : 'El monto debe ser mayor que cero.',
        _fMonto,
      );
    }
    final esTransferencia = _tipo == TipoMovimiento.transferencia;
    if (!esTransferencia && _categoria == null) {
      return _mostrarError('Elige una categoría.', _fCategoria);
    }
    if (_cuenta == null) {
      return _mostrarError(switch (_tipo) {
        TipoMovimiento.ingreso => 'Elige la cuenta donde entra el dinero.',
        TipoMovimiento.transferencia => 'Elige la cuenta de donde sale el dinero.',
        _ => 'Elige con qué cuenta o medio pagaste.',
      }, _fCuenta);
    }
    if (esTransferencia && _destino == null) {
      return _mostrarError('Elige la cuenta a donde va el dinero.', _fDestino);
    }
    final diferido = _diferir && _puedeDiferir;
    final cuotas = int.tryParse(_cCuotas.text.trim());
    final tasa = Tasa.parsear(_cTasa.text.trim().isEmpty ? '0' : _cTasa.text);
    if (diferido) {
      if (cuotas == null) {
        return _mostrarError('Escribe en cuántas cuotas se difiere.', _fCuenta);
      }
      if (tasa case Fallo(:final error)) {
        return _mostrarError(mensajeDeError(error), _fCuenta);
      }
    }

    final nuevo = NuevoMovimiento(
      libroId: _libroId,
      tipo: _tipo,
      fecha: _fecha,
      monto: monto,
      cuentaOrigenId: _tipo == TipoMovimiento.ingreso ? null : _cuenta!.id,
      cuentaDestinoId: switch (_tipo) {
        TipoMovimiento.ingreso => _cuenta!.id,
        TipoMovimiento.transferencia => _destino!.id,
        _ => null,
      },
      categoriaId: _categoria?.id,
      perfilId: _perfil?.id,
      nota: _cNota.text,
    );

    setState(() {
      _guardando = true;
      _error = null;
      _aviso = null;
    });
    final resultado = diferido
        ? await ref
              .read(repoTarjetasProvider)
              .registrarCompraDiferida(nuevo, cuotas: cuotas!, tasaAnual: tasa.valorOLanzar)
        : await ref.read(repoMovimientosProvider).registrar(nuevo);
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case Fallo(:final error):
        setState(() => _guardando = false);
        final foco = switch (error.codigo) {
          'monto_invalido' => _fMonto,
          'categoria_faltante' || 'categoria_invalida' => _fCategoria,
          'misma_cuenta' => _fDestino,
          _ => _fCuenta,
        };
        _mostrarError(mensajeDeError(error), foco);
      case Exito(valor: final id):
        await ref.read(repoAjustesProvider).recordarCuenta(_libroId, _cuenta!.id);
        widget.lote.add(
          MovimientoDelLote(
            id: id,
            tipo: _tipo,
            fecha: _fecha,
            monto: monto,
            descripcion: esTransferencia
                ? '${_cuenta!.nombre} → ${_destino!.nombre}'
                : diferido
                ? '${_categoria!.nombre} (diferido en $cuotas cuotas)'
                : _categoria!.nombre,
          ),
        );
        final aviso = _tipo == TipoMovimiento.gasto
            ? await ref.read(repoPresupuestosProvider).avisoParaGasto(_categoria!.id, _fecha)
            : null;
        if (!mounted) {
          return;
        }
        // Listo para el siguiente: se conservan libro, tipo, fecha y cuenta.
        setState(() {
          _aviso = aviso;
          _guardando = false;
          _cMonto.clear();
          _fijarCategoria(null);
          _fijarPerfil(null);
          _destino = null;
          _cDestino.clear();
          _cNota.clear();
          _cAtajo.clear();
          _diferir = false;
          _cCuotas.clear();
          _cTasa.text = '0';
        });
        _fAtajo.requestFocus();
    }
  }

  /// Solo un gasto con tarjeta de crédito se puede diferir (5.7).
  bool get _puedeDiferir =>
      _tipo == TipoMovimiento.gasto && _cuenta?.tipo == TipoCuenta.tarjetaCredito;

  KeyEventResult _alTeclear(List<Libro> libros, KeyEvent evento) {
    if (evento is! KeyDownEvent && evento is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final control = HardwareKeyboard.instance.isControlPressed;
    switch (evento.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        _moverFecha(control ? 7 : 1);
      case LogicalKeyboardKey.arrowDown:
        _moverFecha(control ? -7 : -1);
      case LogicalKeyboardKey.keyG when control:
        _cambiarTipo(TipoMovimiento.gasto);
      case LogicalKeyboardKey.keyI when control:
        _cambiarTipo(TipoMovimiento.ingreso);
      case LogicalKeyboardKey.keyT when control:
        _cambiarTipo(TipoMovimiento.transferencia);
      case LogicalKeyboardKey.keyL when control:
        _cambiarLibro(libros);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final libros = ref.watch(librosProvider).value;
    final todasCategorias = ref.watch(categoriasDelLibroProvider(_libroId)).value;
    final todasCuentas = ref.watch(cuentasDelLibroProvider(_libroId)).value;
    final todosPerfiles = ref.watch(perfilesProvider).value;
    final atajos = ref.watch(atajosDelLibroProvider(_libroId)).value;
    if (libros == null ||
        todasCategorias == null ||
        todasCuentas == null ||
        todosPerfiles == null ||
        atajos == null) {
      return const AlertDialog(
        content: SizedBox(height: 80, child: Center(child: CircularProgressIndicator())),
      );
    }

    final categoriasActivas = todasCategorias.where((c) => c.activa).toList();
    final categorias = categoriasActivas
        .where(
          (c) =>
              c.tipo ==
              (_tipo == TipoMovimiento.ingreso ? TipoCategoria.ingreso : TipoCategoria.gasto),
        )
        .toList();
    final cuentas = todasCuentas.where((c) => c.activa).toList();
    final perfiles = todosPerfiles.where((p) => p.activo).toList();
    final numeroDe = {for (final (i, a) in atajos.indexed) a.id: i + 1};
    final nombresCategoria = {for (final c in todasCategorias) c.id: c.nombre};
    final libro = libros.where((l) => l.id == _libroId).firstOrNull;
    final tema = Theme.of(context);

    return AlertDialog(
      title: Text('Registrar en ${libro?.nombre ?? ''}'),
      content: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (_, evento) => _alTeclear(libros, evento),
        child: SizedBox(
          width: 640,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Controles de ratón; con el teclado se usan los atajos que indican.
                ExcludeFocus(
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedButton<TipoMovimiento>(
                        showSelectedIcon: false,
                        segments: [
                          for (final MapEntry(key: tipo, value: nombre) in _nombresTipo.entries)
                            ButtonSegment(value: tipo, label: Text(nombre)),
                        ],
                        selected: {_tipo},
                        onSelectionChanged: (s) => _cambiarTipo(s.single),
                      ),
                      if (libros.length > 1)
                        TextButton.icon(
                          onPressed: () => _cambiarLibro(libros),
                          icon: const Icon(Icons.swap_horiz),
                          label: const Text('Cambiar libro'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ctrl+G gasto · Ctrl+I ingreso · Ctrl+T transferencia · Ctrl+L libro',
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                ExcludeFocus(
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Día anterior (↓)',
                        onPressed: () => _moverFecha(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          _fecha.larga,
                          key: const Key('fecha_registro'),
                          textAlign: TextAlign.center,
                          style: tema.textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Día siguiente (↑)',
                        onPressed: () => _moverFecha(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                      IconButton(
                        tooltip: 'Elegir fecha',
                        onPressed: _elegirFecha,
                        icon: const Icon(Icons.event),
                      ),
                    ],
                  ),
                ),
                Text(
                  '↑/↓ cambia el día · Ctrl+↑/↓ la semana',
                  textAlign: TextAlign.center,
                  style: tema.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                CampoSugerencias<Atajo>(
                  etiqueta: 'Atajo (nombre o número)',
                  icono: Icons.bolt,
                  ayuda: atajos.isEmpty ? 'Crea atajos en el menú Atajos.' : 'Tab para saltarlo',
                  opciones: atajos,
                  valor: null,
                  controlador: _cAtajo,
                  nodoFoco: _fAtajo,
                  avanzarAlElegir: false,
                  autofocus: true,
                  texto: (a) => a.nombre,
                  detalle: (a) => [
                    '${numeroDe[a.id]}',
                    nombresCategoria[a.categoriaId] ?? '',
                    if (a.monto != null) a.monto!.formatear(),
                  ].join(' · '),
                  coincide: (a, consulta) {
                    final numero = int.tryParse(consulta.trim());
                    return numero != null
                        ? numeroDe[a.id] == numero
                        : coincidePorPrefijo(a.nombre, consulta);
                  },
                  alCambiar: (a) {
                    if (a != null) {
                      _aplicarAtajo(a, categoriasActivas, cuentas, perfiles);
                    }
                  },
                  alEnviar: _guardar,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _cMonto,
                  focusNode: _fMonto,
                  autofocus: false,
                  textAlign: TextAlign.right,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onSubmitted: (_) => _guardar(),
                  onEditingComplete: () {}, // el foco lo maneja el formulario
                  decoration: const InputDecoration(
                    labelText: 'Monto',
                    prefixText: r'$ ',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                if (_tipo != TipoMovimiento.transferencia) ...[
                  CampoSugerencias<Categoria>(
                    etiqueta: 'Categoría',
                    icono: Icons.category_outlined,
                    opciones: categorias,
                    valor: _categoria,
                    controlador: _cCategoria,
                    nodoFoco: _fCategoria,
                    texto: (c) => c.nombre,
                    alCambiar: (c) => setState(() => _categoria = c),
                    alEnviar: _guardar,
                  ),
                  const SizedBox(height: 12),
                ],
                CampoSugerencias<Cuenta>(
                  etiqueta: switch (_tipo) {
                    TipoMovimiento.ingreso => 'Cuenta donde entra',
                    TipoMovimiento.transferencia => 'Desde la cuenta',
                    _ => 'Cuenta o medio de pago',
                  },
                  icono: Icons.account_balance_wallet_outlined,
                  opciones: cuentas,
                  valor: _cuenta,
                  controlador: _cCuenta,
                  nodoFoco: _fCuenta,
                  texto: (c) => c.nombre,
                  alCambiar: (c) => setState(() => _cuenta = c),
                  alEnviar: _guardar,
                ),
                const SizedBox(height: 12),
                if (_puedeDiferir) ...[
                  Row(
                    children: [
                      Checkbox(
                        key: const Key('diferir'),
                        value: _diferir,
                        onChanged: (v) => setState(() => _diferir = v ?? false),
                      ),
                      const Text('Diferir'),
                      if (_diferir) ...[
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 110,
                          child: TextField(
                            controller: _cCuotas,
                            textAlign: TextAlign.right,
                            keyboardType: TextInputType.number,
                            onSubmitted: (_) => _guardar(),
                            onEditingComplete: () {}, // el foco lo maneja el formulario
                            decoration: const InputDecoration(
                              labelText: 'Cuotas',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        SizedBox(
                          width: 150,
                          child: TextField(
                            controller: _cTasa,
                            textAlign: TextAlign.right,
                            onSubmitted: (_) => _guardar(),
                            onEditingComplete: () {}, // el foco lo maneja el formulario
                            decoration: const InputDecoration(
                              labelText: 'Interés anual',
                              suffixText: '%',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                if (_tipo == TipoMovimiento.transferencia) ...[
                  CampoSugerencias<Cuenta>(
                    etiqueta: 'Hacia la cuenta',
                    icono: Icons.arrow_forward,
                    opciones: cuentas.where((c) => c.id != _cuenta?.id).toList(),
                    valor: _destino,
                    controlador: _cDestino,
                    nodoFoco: _fDestino,
                    texto: (c) => c.nombre,
                    alCambiar: (c) => setState(() => _destino = c),
                    alEnviar: _guardar,
                  ),
                  const SizedBox(height: 12),
                ],
                if (_tipo == TipoMovimiento.gasto) ...[
                  CampoSugerencias<Perfil>(
                    etiqueta: 'Perfil (opcional)',
                    icono: Icons.pets_outlined,
                    opciones: perfiles,
                    valor: _perfil,
                    controlador: _cPerfil,
                    nodoFoco: _fPerfil,
                    texto: (p) => p.nombre,
                    alCambiar: (p) => setState(() => _perfil = p),
                    alEnviar: _guardar,
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _cNota,
                  focusNode: _fNota,
                  onSubmitted: (_) => _guardar(),
                  onEditingComplete: () {}, // el foco lo maneja el formulario
                  decoration: const InputDecoration(
                    labelText: 'Nota (opcional)',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                TextoError(_error),
                if (_aviso case final aviso?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber,
                          color: colorSemaforo(aviso.semaforo, tema.colorScheme),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            aviso.mensaje,
                            key: const Key('aviso_presupuesto'),
                            style: TextStyle(
                              color: colorSemaforo(aviso.semaforo, tema.colorScheme),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                _ListaLote(widget.lote),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar (Esc)')),
        FilledButton(onPressed: _guardando ? null : _guardar, child: const Text('Guardar (Enter)')),
      ],
    );
  }
}

/// Lo último guardado en este lote, para confirmar de un vistazo.
class _ListaLote extends StatelessWidget {
  const _ListaLote(this.lote);

  final List<MovimientoDelLote> lote;

  @override
  Widget build(BuildContext context) {
    if (lote.isEmpty) {
      return const SizedBox.shrink();
    }
    final tema = Theme.of(context);
    final recientes = lote.reversed.take(5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('En este lote: ${lote.length}', style: tema.textTheme.titleSmall),
        for (final m in recientes)
          Row(
            children: [
              SizedBox(width: 90, child: Text(m.fecha.corta)),
              Expanded(child: Text(m.descripcion, overflow: TextOverflow.ellipsis)),
              Text(
                m.tipo == TipoMovimiento.ingreso ? '+${m.monto.formatear()}' : m.monto.formatear(),
                style: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
              ),
            ],
          ),
      ],
    );
  }
}

/// Resumen del lote: total por categoría (5, «Esc cierra y muestra el resumen»).
Future<void> mostrarResumenLote(BuildContext context, List<MovimientoDelLote> lote) {
  final resumen = ResumenLote.de(lote);
  final tema = Theme.of(context);
  final cifras = tema.textTheme.bodyMedium?.copyWith(
    fontFeatures: const [FontFeature.tabularFigures()],
  );
  Widget fila(String texto, Dinero monto, {bool resaltar = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(texto, style: resaltar ? tema.textTheme.titleSmall : null)),
        Text(monto.formatear(), style: resaltar ? tema.textTheme.titleSmall : cifras),
      ],
    ),
  );
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Resumen del lote'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                resumen.cantidad == 1
                    ? 'Registraste 1 movimiento.'
                    : 'Registraste ${resumen.cantidad} movimientos.',
              ),
              const SizedBox(height: 12),
              for (final f in resumen.filas)
                fila(
                  '${f.tipo == TipoMovimiento.ingreso ? 'Ingreso · ' : ''}${f.descripcion}'
                  '${f.cantidad > 1 ? ' (${f.cantidad})' : ''}',
                  f.total,
                ),
              const Divider(),
              if (!resumen.totalGastos.esCero)
                fila('Total de gastos', resumen.totalGastos, resaltar: true),
              if (!resumen.totalIngresos.esCero)
                fila('Total de ingresos', resumen.totalIngresos, resaltar: true),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          autofocus: true,
          onPressed: () => Navigator.pop(context),
          child: const Text('Listo'),
        ),
      ],
    ),
  );
}
