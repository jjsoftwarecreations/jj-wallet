import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/controlador_sesion.dart';
import '../../app/enrutador.dart';
import '../../app/proveedores.dart';
import '../../app/version.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/seguridad_ui.dart';
import '../respaldo/acciones_respaldo.dart';

const _opcionesMinutos = [1, 2, 3, 5, 10, 15, 20, 30];

class PantallaAjustes extends ConsumerWidget {
  const PantallaAjustes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(controladorSesionProvider);
    final controlador = ref.read(controladorSesionProvider.notifier);
    final minutos = estado is Desbloqueada ? estado.minutosBloqueo : 5;
    final tema = Theme.of(context);

    Widget seccion(String titulo) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        titulo,
        style: tema.textTheme.titleSmall?.copyWith(color: tema.colorScheme.primary),
      ),
    );

    return ListView(
      children: [
        const EncabezadoPantalla(titulo: 'Ajustes'),
        seccion('Seguridad'),
        ListTile(
          leading: const Icon(Icons.password),
          title: const Text('Cambiar contraseña'),
          subtitle: const Text('Tus datos no se tocan; solo cambia cómo se abren.'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go(Rutas.cambiarContrasena),
        ),
        ListTile(
          leading: const Icon(Icons.timer_outlined),
          title: const Text('Bloqueo automático'),
          subtitle: const Text('Minutos sin usar la app antes de pedir la contraseña.'),
          trailing: DropdownButton<int>(
            value: minutos,
            items: [
              for (final m in _opcionesMinutos)
                DropdownMenuItem(value: m, child: Text(m == 1 ? '1 minuto' : '$m minutos')),
            ],
            onChanged: (m) async {
              if (m == null) {
                return;
              }
              try {
                await controlador.fijarMinutosBloqueo(m);
              } on Object catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(mensajeDeError(e))));
                }
              }
            },
          ),
        ),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Bloquear ahora'),
          onTap: controlador.bloquear,
        ),
        seccion('Apariencia'),
        SwitchListTile(
          key: const Key('ajuste_efectos'),
          secondary: const Icon(Icons.auto_awesome_motion_outlined),
          title: const Text('Animaciones y efectos'),
          subtitle: const Text(
            'El cursor que parpadea, las cifras que se descifran, el escáner de los gráficos y la '
            'cinta de registro. Apágalos si distraen o si la PC va lenta.',
          ),
          value: ref.watch(efectosProvider).value ?? true,
          onChanged: (encendidos) =>
              ref.read(repoAjustesProvider).fijarEfectos(encendidos: encendidos),
        ),
        seccion('Respaldo y exportación'),
        ListTile(
          leading: const Icon(Icons.backup_outlined),
          title: const Text('Crear respaldo'),
          subtitle: Text(switch (ref.watch(ultimoRespaldoProvider).value) {
            null => 'Aún no has creado ningún respaldo.',
            final ultimo =>
              'Último respaldo: ${haceCuanto(ultimo, DateTime.now())}. Es un archivo .jjwallet '
                  'cifrado.',
          }),
          onTap: () => crearRespaldoInteractivo(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.table_view_outlined),
          title: const Text('Exportar movimientos a CSV'),
          subtitle: const Text('Para abrirlos en Excel. El archivo NO queda cifrado.'),
          onTap: () => exportarCsvInteractivo(context),
        ),
        const ListTile(
          leading: Icon(Icons.settings_backup_restore),
          title: Text('Restaurar un respaldo'),
          subtitle: Text(
            'Bloquea la app (candado arriba a la derecha) y elige «Restaurar un respaldo» en la '
            'pantalla de entrada.',
          ),
        ),
        seccion('Acerca de'),
        const ListTile(
          leading: Icon(Icons.info_outline),
          title: Text('JJ Wallet $versionApp'),
          subtitle: Text('JJ SOFTWARE CREATIONS · Uso personal · Funciona sin internet'),
        ),
      ],
    );
  }
}
