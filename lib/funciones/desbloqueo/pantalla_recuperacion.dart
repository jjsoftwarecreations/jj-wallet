import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/controlador_sesion.dart';
import '../../app/enrutador.dart';
import '../../compartido/seguridad_ui.dart';
import '../../seguridad/fortaleza.dart';

/// «Olvidé mi contraseña»: la clave de recuperación permite fijar una contraseña nueva.
class PantallaRecuperacion extends ConsumerStatefulWidget {
  const PantallaRecuperacion({super.key});

  @override
  ConsumerState<PantallaRecuperacion> createState() => _PantallaRecuperacionState();
}

class _PantallaRecuperacionState extends ConsumerState<PantallaRecuperacion> {
  final _clave = TextEditingController();
  final _nueva = TextEditingController();
  final _repetir = TextEditingController();
  bool _ocupado = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final c in [_clave, _nueva, _repetir]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_clave, _nueva, _repetir]) {
      c.dispose();
    }
    super.dispose();
  }

  Fortaleza get _fortaleza => evaluarFortaleza(_nueva.text);

  bool get _listo =>
      _clave.text.trim().isNotEmpty && _fortaleza.aceptable && _nueva.text == _repetir.text;

  Future<void> _recuperar() async {
    if (!_listo || _ocupado) {
      return;
    }
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      await ref.read(controladorSesionProvider.notifier).recuperar(_clave.text, _nueva.text);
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
  Widget build(BuildContext context) => MarcoCentrado(
    icono: Icons.key,
    titulo: 'Recuperar el acceso',
    subtitulo:
        'Escribe la clave de recuperación que imprimiste al configurar JJ Wallet y elige una '
        'contraseña nueva. Tus datos no cambian.',
    hijos: [
      TextField(
        controller: _clave,
        autofocus: true,
        enabled: !_ocupado,
        autocorrect: false,
        textCapitalization: TextCapitalization.characters,
        style: const TextStyle(fontFamily: 'Consolas', letterSpacing: 1.2),
        decoration: const InputDecoration(
          labelText: 'Clave de recuperación',
          hintText: 'XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX',
          border: OutlineInputBorder(),
        ),
      ),
      const SizedBox(height: 16),
      CampoContrasena(controlador: _nueva, etiqueta: 'Contraseña nueva', habilitado: !_ocupado),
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
        alEnviar: _recuperar,
      ),
      const SizedBox(height: 24),
      TextoError(_error),
      BotonPrincipal(
        texto: 'Guardar contraseña nueva y entrar',
        ocupado: _ocupado,
        textoOcupado: 'Verificando la clave…',
        alPresionar: _listo ? _recuperar : null,
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _ocupado ? null : () => context.go(Rutas.desbloqueo),
        child: const Text('Volver'),
      ),
    ],
  );
}
