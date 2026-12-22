import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/controlador_sesion.dart';
import '../../app/enrutador.dart';
import '../../compartido/seguridad_ui.dart';
import '../../datos/base/app_database.dart';
import '../../datos/respaldo.dart';
import '../../seguridad/fortaleza.dart';
import 'acciones_respaldo.dart';

/// «Restaurar un respaldo» (Hito 7): desde la bienvenida (carpeta limpia) o desde la pantalla de
/// entrada. Se abre con la contraseña del respaldo o con su clave de recuperación.
class PantallaRestaurar extends ConsumerStatefulWidget {
  const PantallaRestaurar({super.key});

  @override
  ConsumerState<PantallaRestaurar> createState() => _PantallaRestaurarState();
}

class _PantallaRestaurarState extends ConsumerState<PantallaRestaurar> {
  final _contrasena = TextEditingController();
  final _clave = TextEditingController();
  final _nueva = TextEditingController();
  final _repetir = TextEditingController();
  File? _archivo;
  ManifiestoRespaldo? _manifiesto;
  bool _conClave = false;
  bool _ocupado = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_contrasena, _clave, _nueva, _repetir]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_contrasena, _clave, _nueva, _repetir]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _elegirArchivo() async {
    final archivo = await elegirRespaldo();
    if (archivo == null) {
      return;
    }
    try {
      final leido = leerRespaldo(archivo, versionEsquemaActual: versionEsquemaActual);
      setState(() {
        _archivo = archivo;
        _manifiesto = leido.manifiesto;
        _error = null;
      });
    } on Object catch (e) {
      setState(() {
        _archivo = null;
        _manifiesto = null;
        _error = mensajeDeError(e);
      });
    }
  }

  bool get _listo {
    if (_archivo == null) {
      return false;
    }
    if (!_conClave) {
      return _contrasena.text.isNotEmpty;
    }
    return _clave.text.trim().isNotEmpty &&
        evaluarFortaleza(_nueva.text).aceptable &&
        _nueva.text == _repetir.text;
  }

  Future<void> _restaurar() async {
    if (!_listo || _ocupado) {
      return;
    }
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      await ref
          .read(controladorSesionProvider.notifier)
          .restaurar(
            _archivo!,
            contrasena: _conClave ? null : _contrasena.text,
            claveRecuperacion: _conClave ? _clave.text : null,
            nuevaContrasena: _conClave ? _nueva.text : null,
          );
    } on Object catch (e) {
      if (mounted) {
        setState(() => _error = mensajeDeError(e));
      }
    } finally {
      if (mounted) {
        setState(() => _ocupado = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(controladorSesionProvider);
    final volver = estado is SinConfigurar ? Rutas.bienvenida : Rutas.desbloqueo;
    final manifiesto = _manifiesto;
    return MarcoCentrado(
      icono: Icons.settings_backup_restore,
      titulo: 'Restaurar un respaldo',
      subtitulo:
          'Elige un archivo .jjwallet. Lo que haya ahora en la carpeta de datos no se borra: se '
          'guarda aparte en «datos\\antes_de_restaurar_<fecha>».',
      hijos: [
        OutlinedButton.icon(
          onPressed: _ocupado ? null : _elegirArchivo,
          icon: const Icon(Icons.folder_open),
          label: Text(_archivo == null ? 'Elegir archivo…' : 'Elegir otro archivo…'),
        ),
        if (manifiesto != null) ...[
          const SizedBox(height: 8),
          Text(
            'Respaldo del ${manifiesto.creadoEn.toLocal().toString().substring(0, 16)} · '
            'JJ Wallet ${manifiesto.versionApp}',
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Con la contraseña')),
              ButtonSegment(value: true, label: Text('Con la clave de recuperación')),
            ],
            selected: {_conClave},
            onSelectionChanged: (s) => setState(() => _conClave = s.single),
          ),
          const SizedBox(height: 16),
          if (!_conClave)
            CampoContrasena(
              controlador: _contrasena,
              etiqueta: 'Contraseña que tenía el respaldo',
              autofocus: true,
              habilitado: !_ocupado,
              alEnviar: _restaurar,
            )
          else ...[
            TextField(
              controller: _clave,
              enabled: !_ocupado,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(fontFamily: 'Consolas', letterSpacing: 1.2),
              decoration: const InputDecoration(
                labelText: 'Clave de recuperación',
                hintText: 'XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            CampoContrasena(
              controlador: _nueva,
              etiqueta: 'Contraseña nueva',
              habilitado: !_ocupado,
            ),
            const SizedBox(height: 12),
            IndicadorFortaleza(evaluarFortaleza(_nueva.text)),
            const SizedBox(height: 16),
            CampoContrasena(
              controlador: _repetir,
              etiqueta: 'Repite la contraseña nueva',
              habilitado: !_ocupado,
              errorTexto: _repetir.text.isNotEmpty && _nueva.text != _repetir.text
                  ? 'Las contraseñas no coinciden.'
                  : null,
              alEnviar: _restaurar,
            ),
          ],
        ],
        const SizedBox(height: 24),
        TextoError(_error),
        BotonPrincipal(
          texto: 'Restaurar y entrar',
          ocupado: _ocupado,
          textoOcupado: 'Restaurando…',
          alPresionar: _listo ? _restaurar : null,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _ocupado ? null : () => context.go(volver),
          child: const Text('Volver'),
        ),
      ],
    );
  }
}
