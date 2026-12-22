import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/controlador_sesion.dart';
import '../../app/enrutador.dart';
import '../../compartido/seguridad_ui.dart';

class PantallaBienvenida extends ConsumerWidget {
  const PantallaBienvenida({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(controladorSesionProvider);
    final hayBaseHuerfana = estado is SinConfigurar && estado.hayBaseHuerfana;

    return MarcoCentrado(
      icono: Icons.account_balance_wallet_outlined,
      titulo: 'Bienvenido a JJ Wallet',
      subtitulo: 'Tus finanzas personales y las de Casa Mirador, en esta carpeta y sin internet.',
      hijos: [
        const _Punto(
          Icons.lock_outline,
          'Todo se guarda cifrado en la carpeta «datos», junto al programa.',
        ),
        const _Punto(
          Icons.password,
          'Vas a crear una contraseña maestra (mínimo 12 caracteres) y recibirás una clave de '
          'recuperación para imprimir.',
        ),
        const _Punto(
          Icons.warning_amber,
          'Si pierdes la contraseña y también la clave de recuperación, nadie podrá abrir tus '
          'datos. Ni siquiera JJ SOFTWARE CREATIONS.',
        ),
        if (hayBaseHuerfana)
          const _Punto(
            Icons.info_outline,
            'Se encontró una base de datos anterior sin archivo de llaves (por ejemplo, de la '
            'versión de prueba). No se borrará: se guardará aparte con otro nombre.',
          ),
        const SizedBox(height: 24),
        BotonPrincipal(texto: 'Empezar', alPresionar: () => context.go(Rutas.configurar)),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(Rutas.restaurar),
          child: const Text('Ya tengo un respaldo: restaurarlo'),
        ),
      ],
    );
  }
}

class _Punto extends StatelessWidget {
  const _Punto(this.icono, this.texto);

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(texto)),
      ],
    ),
  );
}
