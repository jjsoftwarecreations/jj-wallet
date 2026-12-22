import 'dart:io';
import 'dart:math';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/controlador_sesion.dart';
import '../../app/enrutador.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/fechas.dart';
import '../../seguridad/clave_recuperacion.dart';
import '../../seguridad/fortaleza.dart';
import '../../seguridad/sesion.dart';

enum _Paso { contrasena, clave, confirmar, listo }

/// Configuración inicial: crear contraseña → ver la clave de recuperación → confirmarla → listo.
class PantallaConfiguracion extends ConsumerStatefulWidget {
  const PantallaConfiguracion({super.key});

  @override
  ConsumerState<PantallaConfiguracion> createState() => _PantallaConfiguracionState();
}

class _PantallaConfiguracionState extends ConsumerState<PantallaConfiguracion> {
  final _contrasena = TextEditingController();
  final _repetir = TextEditingController();
  final _grupoA = TextEditingController();
  final _grupoB = TextEditingController();

  _Paso _paso = _Paso.contrasena;
  ConfiguracionPendiente? _pendiente;
  bool _ocupado = false;
  bool _anotada = false;
  String? _error;
  late List<int> _gruposPedidos;

  ControladorSesion get _controlador => ref.read(controladorSesionProvider.notifier);

  @override
  void initState() {
    super.initState();
    _contrasena.addListener(() => setState(() {}));
    _repetir.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    if (_paso != _Paso.listo) {
      _pendiente?.descartar();
    }
    for (final c in [_contrasena, _repetir, _grupoA, _grupoB]) {
      c.dispose();
    }
    super.dispose();
  }

  Fortaleza get _fortaleza => evaluarFortaleza(_contrasena.text);

  bool get _coinciden => _contrasena.text == _repetir.text;

  Future<void> _prepararLlaves() async {
    if (!_fortaleza.aceptable || !_coinciden || _ocupado) {
      return;
    }
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      final pendiente = await _controlador.prepararConfiguracion(_contrasena.text);
      _contrasena.clear();
      _repetir.clear();
      setState(() {
        _pendiente = pendiente;
        _paso = _Paso.clave;
      });
    } on Object catch (e) {
      setState(() => _error = mensajeDeError(e));
    } finally {
      if (mounted) {
        setState(() => _ocupado = false);
      }
    }
  }

  void _irAConfirmar() {
    final aleatorio = Random.secure();
    final a = aleatorio.nextInt(gruposClaveRecuperacion);
    var b = aleatorio.nextInt(gruposClaveRecuperacion - 1);
    if (b >= a) {
      b++;
    }
    setState(() {
      _gruposPedidos = [min(a, b), max(a, b)];
      _grupoA.clear();
      _grupoB.clear();
      _error = null;
      _paso = _Paso.confirmar;
    });
  }

  Future<void> _confirmar() async {
    final clave = _pendiente!.claveRecuperacion;
    final correcto =
        ClaveRecuperacion.normalizar(_grupoA.text) == clave.grupos[_gruposPedidos[0]] &&
        ClaveRecuperacion.normalizar(_grupoB.text) == clave.grupos[_gruposPedidos[1]];
    if (!correcto) {
      setState(() => _error = 'No coincide con la clave. Revisa lo que anotaste.');
      return;
    }
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      await _controlador.completarConfiguracion(_pendiente!);
      setState(() => _paso = _Paso.listo);
    } on Object catch (e) {
      setState(() => _error = mensajeDeError(e));
    } finally {
      if (mounted) {
        setState(() => _ocupado = false);
      }
    }
  }

  Future<void> _guardarComoTexto() async {
    final clave = _pendiente!.claveRecuperacion;
    final destino = await getSaveLocation(
      suggestedName: 'JJ_Wallet_clave_de_recuperacion.txt',
      acceptedTypeGroups: const [
        XTypeGroup(label: 'Texto', extensions: ['txt']),
      ],
    );
    if (destino == null) {
      return;
    }
    final texto =
        'JJ WALLET - CLAVE DE RECUPERACIÓN\r\n'
        'Creada el ${Fecha.hoy().corta}\r\n\r\n'
        '    ${clave.formateada}\r\n\r\n'
        'Sirve para entrar si olvidas la contraseña maestra.\r\n'
        'Imprime esta hoja y guárdala en un lugar seguro, lejos de la PC.\r\n'
        'Después, borra este archivo de la computadora.\r\n';
    try {
      await File(destino.path).writeAsString('﻿$texto', flush: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Guardada en ${destino.path}. Imprímela y luego borra el archivo de la PC.',
            ),
          ),
        );
      }
    } on FileSystemException {
      setState(() => _error = 'No se pudo guardar el archivo en esa ubicación. Prueba con otra.');
    }
  }

  @override
  Widget build(BuildContext context) => switch (_paso) {
    _Paso.contrasena => _pasoContrasena(),
    _Paso.clave => _pasoClave(),
    _Paso.confirmar => _pasoConfirmar(),
    _Paso.listo => _pasoListo(),
  };

  Widget _pasoContrasena() => MarcoCentrado(
    icono: Icons.password,
    titulo: 'Crea tu contraseña maestra',
    subtitulo:
        'Al menos 12 caracteres. Una frase de varias palabras es fuerte y fácil de recordar.',
    hijos: [
      CampoContrasena(
        controlador: _contrasena,
        etiqueta: 'Contraseña maestra',
        autofocus: true,
        habilitado: !_ocupado,
      ),
      const SizedBox(height: 12),
      IndicadorFortaleza(_fortaleza),
      const SizedBox(height: 16),
      CampoContrasena(
        controlador: _repetir,
        etiqueta: 'Repite la contraseña',
        habilitado: !_ocupado,
        errorTexto: _repetir.text.isNotEmpty && !_coinciden
            ? 'Las contraseñas no coinciden.'
            : null,
        alEnviar: _prepararLlaves,
      ),
      const SizedBox(height: 24),
      TextoError(_error),
      BotonPrincipal(
        texto: 'Continuar',
        ocupado: _ocupado,
        textoOcupado: 'Preparando el cifrado (unos segundos)…',
        alPresionar: _fortaleza.aceptable && _coinciden && _repetir.text.isNotEmpty
            ? _prepararLlaves
            : null,
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _ocupado ? null : () => context.go(Rutas.bienvenida),
        child: const Text('Volver'),
      ),
    ],
  );

  Widget _pasoClave() {
    final clave = _pendiente!.claveRecuperacion;
    final tema = Theme.of(context);
    return MarcoCentrado(
      icono: Icons.key,
      titulo: 'Tu clave de recuperación',
      subtitulo:
          'Es la única forma de entrar si olvidas la contraseña. Anótala en papel o guárdala e '
          'imprímela. No se volverá a mostrar.',
      hijos: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tema.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: SelectableText(
            clave.formateada,
            textAlign: TextAlign.center,
            style: tema.textTheme.titleLarge?.copyWith(
              fontFamily: 'Consolas',
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _guardarComoTexto,
          icon: const Icon(Icons.save_alt),
          label: const Text('Guardar como archivo de texto para imprimir…'),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          value: _anotada,
          onChanged: (v) => setState(() => _anotada = v ?? false),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Ya anoté la clave y la guardé en un lugar seguro, fuera de esta PC.'),
        ),
        const SizedBox(height: 16),
        TextoError(_error),
        BotonPrincipal(texto: 'Continuar', alPresionar: _anotada ? _irAConfirmar : null),
      ],
    );
  }

  Widget _pasoConfirmar() => MarcoCentrado(
    icono: Icons.fact_check_outlined,
    titulo: 'Confirma que la anotaste',
    subtitulo:
        'Escribe los grupos ${_gruposPedidos[0] + 1} y ${_gruposPedidos[1] + 1} de tu clave '
        '(cada grupo son 4 caracteres, contando de izquierda a derecha).',
    hijos: [
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _grupoA,
              autofocus: true,
              enabled: !_ocupado,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: 'Grupo ${_gruposPedidos[0] + 1}',
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextField(
              controller: _grupoB,
              enabled: !_ocupado,
              textCapitalization: TextCapitalization.characters,
              onSubmitted: (_) => _confirmar(),
              decoration: InputDecoration(
                labelText: 'Grupo ${_gruposPedidos[1] + 1}',
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      TextoError(_error),
      BotonPrincipal(
        texto: 'Confirmar y crear mis datos',
        ocupado: _ocupado,
        textoOcupado: 'Creando tu base cifrada…',
        alPresionar: _confirmar,
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _ocupado ? null : () => setState(() => _paso = _Paso.clave),
        child: const Text('Volver a ver la clave'),
      ),
    ],
  );

  Widget _pasoListo() {
    final estado = ref.watch(controladorSesionProvider);
    final minutos = estado is Desbloqueada ? estado.minutosBloqueo : 5;
    return MarcoCentrado(
      icono: Icons.check_circle_outline,
      titulo: 'Todo listo',
      hijos: [
        Text(
          'Tus datos quedan cifrados en la carpeta «datos». JJ Wallet se bloquea sola tras '
          '$minutos minutos sin uso; puedes cambiarlo en Ajustes.',
        ),
        const SizedBox(height: 24),
        BotonPrincipal(
          texto: 'Empezar a usar JJ Wallet',
          alPresionar: _controlador.terminarBienvenida,
        ),
      ],
    );
  }
}
