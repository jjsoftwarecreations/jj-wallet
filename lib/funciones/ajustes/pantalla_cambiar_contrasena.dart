import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/controlador_sesion.dart';
import '../../app/enrutador.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/seguridad_ui.dart';
import '../../seguridad/fortaleza.dart';

class PantallaCambiarContrasena extends ConsumerStatefulWidget {
  const PantallaCambiarContrasena({super.key});

  @override
  ConsumerState<PantallaCambiarContrasena> createState() => _PantallaCambiarContrasenaState();
}

class _PantallaCambiarContrasenaState extends ConsumerState<PantallaCambiarContrasena> {
  final _actual = TextEditingController();
  final _nueva = TextEditingController();
  final _repetir = TextEditingController();
  bool _ocupado = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_actual, _nueva, _repetir]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_actual, _nueva, _repetir]) {
      c.dispose();
    }
    super.dispose();
  }

  Fortaleza get _fortaleza => evaluarFortaleza(_nueva.text);

  bool get _listo =>
      _actual.text.isNotEmpty && _fortaleza.aceptable && _nueva.text == _repetir.text;

  Future<void> _guardar() async {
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
          .cambiarContrasena(_actual.text, _nueva.text);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Contraseña cambiada.')));
        context.go(Rutas.ajustes);
      }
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
  Widget build(BuildContext context) => ListView(
    children: [
      const EncabezadoPantalla(titulo: 'Cambiar contraseña'),
      Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampoContrasena(
                controlador: _actual,
                etiqueta: 'Contraseña actual',
                autofocus: true,
                habilitado: !_ocupado,
              ),
              const SizedBox(height: 16),
              CampoContrasena(
                controlador: _nueva,
                etiqueta: 'Contraseña nueva',
                habilitado: !_ocupado,
              ),
              const SizedBox(height: 12),
              IndicadorFortaleza(_fortaleza),
              const SizedBox(height: 16),
              CampoContrasena(
                controlador: _repetir,
                etiqueta: 'Repite la contraseña nueva',
                habilitado: !_ocupado,
                errorTexto: _repetir.text.isNotEmpty && _nueva.text != _repetir.text
                    ? 'Las contraseñas no coinciden.'
                    : null,
                alEnviar: _guardar,
              ),
              const SizedBox(height: 24),
              TextoError(_error),
              BotonPrincipal(
                texto: 'Guardar',
                ocupado: _ocupado,
                textoOcupado: 'Guardando…',
                alPresionar: _listo ? _guardar : null,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _ocupado ? null : () => context.go(Rutas.ajustes),
                child: const Text('Volver a Ajustes'),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
