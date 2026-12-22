import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../compartido/hacker.dart';
import '../funciones/pendientes/pendientes.dart';
import '../funciones/registro/formulario_registro.dart';
import 'cinta_registro.dart';
import 'controlador_sesion.dart';
import 'enrutador.dart';
import 'proveedores.dart';
import 'tema.dart';
import 'version.dart';

const _destinos = [
  (Rutas.inicio, Icons.home_outlined, Icons.home, 'Inicio'),
  (Rutas.analisis, Icons.insights_outlined, Icons.insights, 'Análisis'),
  (Rutas.resumen, Icons.summarize_outlined, Icons.summarize, 'Resumen'),
  (Rutas.movimientos, Icons.receipt_long_outlined, Icons.receipt_long, 'Movimientos'),
  (Rutas.rol, Icons.badge_outlined, Icons.badge, 'Rol de pagos'),
  (Rutas.checklist, Icons.checklist_outlined, Icons.checklist, 'Pagos del mes'),
  (Rutas.presupuesto, Icons.donut_small_outlined, Icons.donut_small, 'Presupuesto'),
  (Rutas.metas, Icons.flag_outlined, Icons.flag, 'Metas'),
  (Rutas.perfiles, Icons.pets_outlined, Icons.pets, 'Perfiles'),
  (Rutas.tarjeta, Icons.credit_card_outlined, Icons.credit_card, 'Tarjeta'),
  (Rutas.prestamo, Icons.account_balance_outlined, Icons.account_balance, 'Préstamo'),
  (Rutas.aportes, Icons.volunteer_activism_outlined, Icons.volunteer_activism, 'Aportes'),
  (Rutas.cuentas, Icons.account_balance_wallet_outlined, Icons.account_balance_wallet, 'Cuentas'),
  (Rutas.categorias, Icons.category_outlined, Icons.category, 'Categorías'),
  (Rutas.atajos, Icons.bolt_outlined, Icons.bolt, 'Atajos'),
  (Rutas.ajustes, Icons.settings_outlined, Icons.settings, 'Ajustes'),
];

/// Estructura de la app desbloqueada: barra superior con el selector de libro, menú lateral y,
/// abajo, la cinta de registro (Hito 20).
class MarcoPrincipal extends ConsumerWidget {
  const MarcoPrincipal({required this.ubicacion, required this.hijo, super.key});

  final String ubicacion;
  final Widget hijo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Al bloquearse, este marco se redibuja antes de que el enrutador cambie de pantalla: no se
    // dibuja ninguna pantalla con datos, porque la base ya está cerrada.
    if (ref.watch(controladorSesionProvider) is! Desbloqueada) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final seleccionado = _destinos.indexWhere((d) => ubicacion.startsWith(d.$1));
    // Ctrl+N abre el registro desde cualquier pantalla. El Focus con autofocus garantiza que el
    // atajo funcione aunque ningún campo tenga el foco.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
            abrirRegistroEnLote(context, ref),
      },
      child: Focus(autofocus: true, child: _andamio(context, ref, seleccionado)),
    );
  }

  Widget _andamio(BuildContext context, WidgetRef ref, int seleccionado) {
    // Número de cosas por hacer junto a «Inicio», que muestra los pendientes.
    final pendientes = switch (ref.watch(pendientesProvider)) {
      AsyncData(:final value) => cantidadPendientes(value),
      _ => 0,
    };
    return Scaffold(
      appBar: AppBar(
        title: const _Titulo(),
        actions: [
          FilledButton.tonalIcon(
            onPressed: () => abrirRegistroEnLote(context, ref),
            icon: const Icon(Icons.add),
            label: const Text('Registrar (Ctrl+N)'),
          ),
          const SizedBox(width: 16),
          const SelectorLibro(),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Bloquear',
            icon: const Icon(Icons.lock_outline),
            onPressed: () => ref.read(controladorSesionProvider.notifier).bloquear(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          // Desplazable: con la ventana baja, o con más secciones, el menú no se corta.
          LayoutBuilder(
            builder: (context, restricciones) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: restricciones.maxHeight),
                child: IntrinsicHeight(
                  child: NavigationRail(
                    selectedIndex: seleccionado < 0 ? 0 : seleccionado,
                    // En ventanas anchas, ícono y nombre en una fila: cada entrada ocupa menos
                    // alto y el menú entero suele caber sin desplazarse.
                    extended: MediaQuery.sizeOf(context).width >= 1200,
                    labelType: MediaQuery.sizeOf(context).width >= 1200
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    onDestinationSelected: (i) => context.go(_destinos[i].$1),
                    destinations: [
                      for (final (ruta, icono, iconoActivo, nombre) in _destinos)
                        NavigationRailDestination(
                          icon: _conNumero(Icon(icono), ruta, pendientes),
                          selectedIcon: _conNumero(Icon(iconoActivo), ruta, pendientes),
                          label: Text(nombre),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: FondoHacker(
              child: Align(
                alignment: Alignment.topCenter,
                // El tablero de análisis aprovecha las ventanas anchas; el resto se lee mejor
                // angosto.
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: ubicacion.startsWith(Rutas.analisis) ? 1400 : 900,
                  ),
                  child: hijo,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const CintaRegistro(),
    );
  }
}

/// El nombre de la app como el de una sesión de terminal: `jj_wallet@kali`. En ventanas anchas,
/// con la versión y el cifrado.
class _Titulo extends StatelessWidget {
  const _Titulo();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'jj_wallet'),
          const TextSpan(
            text: '@',
            style: TextStyle(color: TemaKali.cian),
          ),
          const TextSpan(text: 'kali'),
          if (MediaQuery.sizeOf(context).width >= 1200)
            TextSpan(
              text: '  v$versionApp · cifrado AES-256',
              style: tema.textTheme.bodySmall?.copyWith(color: TemaKali.tenue, shadows: const []),
            ),
        ],
      ),
      semanticsLabel: 'JJ Wallet',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

Widget _conNumero(Widget icono, String ruta, int pendientes) =>
    ruta == Rutas.inicio && pendientes > 0
    ? Badge(key: const Key('numero_pendientes'), label: Text('$pendientes'), child: icono)
    : icono;

/// Elige el libro con el que se trabaja: Personal o Casa Mirador.
class SelectorLibro extends ConsumerWidget {
  const SelectorLibro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libros = ref.watch(librosProvider).value;
    if (libros == null || libros.isEmpty) {
      return const SizedBox.shrink();
    }
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [for (final l in libros) ButtonSegment(value: l.id, label: Text(l.nombre))],
      selected: {ref.watch(libroActivoProvider)},
      onSelectionChanged: (s) => ref.read(libroActivoProvider.notifier).elegir(s.single),
    );
  }
}
