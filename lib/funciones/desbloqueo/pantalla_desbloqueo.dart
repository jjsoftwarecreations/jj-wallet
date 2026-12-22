import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/controlador_sesion.dart';
import '../../app/enrutador.dart';
import '../../compartido/seguridad_ui.dart';

class PantallaDesbloqueo extends ConsumerStatefulWidget {
  const PantallaDesbloqueo({super.key});

  @override
  ConsumerState<PantallaDesbloqueo> createState() => _PantallaDesbloqueoState();
}

class _PantallaDesbloqueoState extends ConsumerState<PantallaDesbloqueo> {
  final _contrasena = TextEditingController();
  bool _ocupado = false;
  String? _error;

  @override
  void dispose() {
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _desbloquear() async {
    if (_ocupado || _contrasena.text.isEmpty) {
      return;
    }
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      await ref.read(controladorSesionProvider.notifier).desbloquear(_contrasena.text);
    } on Object catch (e) {
      if (mounted) {
        _contrasena.clear();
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
    final porInactividad = estado is Bloqueada && estado.porInactividad;
    return MarcoCentrado(
      icono: Icons.lock_outline,
      titulo: 'JJ Wallet',
      subtitulo: porInactividad
          ? 'Se bloqueó por inactividad. Escribe tu contraseña para continuar.'
          : 'Escribe tu contraseña maestra para abrir tus datos.',
      hijos: [
        CampoContrasena(
          controlador: _contrasena,
          etiqueta: 'Contraseña maestra',
          autofocus: true,
          habilitado: !_ocupado,
          errorTexto: _error,
          alEnviar: _desbloquear,
        ),
        const SizedBox(height: 24),
        BotonPrincipal(
          texto: 'Desbloquear',
          ocupado: _ocupado,
          textoOcupado: 'Verificando…',
          alPresionar: _desbloquear,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _ocupado ? null : () => context.go(Rutas.recuperar),
          child: const Text('Olvidé mi contraseña'),
        ),
        TextButton(
          onPressed: _ocupado ? null : () => context.go(Rutas.restaurar),
          child: const Text('Restaurar un respaldo'),
        ),
      ],
    );
  }
}
