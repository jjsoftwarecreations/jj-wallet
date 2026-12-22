import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/enrutador.dart';
import '../../app/proveedores.dart';
import '../../app/tema.dart';
import '../../compartido/hacker.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../datos/semillas.dart';
import '../../motores/analisis.dart';
import '../../motores/presupuesto.dart';
import '../../repositorios/repositorio_reportes.dart';
import '../analisis/filtros_analisis.dart';
import '../analisis/graficos_analisis.dart';
import '../pendientes/panel_pendientes.dart';
import '../presupuesto/pantalla_presupuesto.dart';
import '../registro/formulario_registro.dart';

/// Inicio (Hito 18): la primera pantalla al desbloquear. Simple y con letra grande: cuánto
/// tienes, cuánto gastaste este mes y cuánto te queda del presupuesto; botones grandes para lo de
/// todos los días, los últimos seis meses en dos gráficos (Hito 20) y lo que falta hacer. El
/// detalle está en «Análisis».
class PantallaInicio extends ConsumerWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hoy = Fecha.desdeDateTime(ref.watch(relojProvider)());
    final tema = Theme.of(context);
    final fecha = hoy.larga;
    // De una pieza, no una lista perezosa: son pocas tarjetas y así, al subir y bajar, las cifras
    // no se vuelven a descifrar ni los gráficos a crecer.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PromptKali(
                  ruta: 'inicio',
                  hijo: Text('Hola', style: tema.textTheme.headlineMedium),
                ),
                Text(
                  '${fecha[0].toUpperCase()}${fecha.substring(1)}',
                  style: tema.textTheme.titleMedium?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _Cifras(hoy.periodo),
          const _Botones(),
          const _Titulo('Lo que falta hacer'),
          const PanelPendientes(),
          // Lo urgente va primero; los gráficos, después.
          _Graficos(hoy),
          _LineaNegocio(hoy.periodo),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Text(
              'Consejo: pulsa Ctrl+N en cualquier pantalla para registrar varios movimientos '
              'seguidos.',
              style: tema.textTheme.bodyMedium?.copyWith(color: tema.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  const _Titulo(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
    child: Text(texto, style: Theme.of(context).textTheme.titleLarge),
  );
}

/// Las tres cifras del libro Personal: lo que tienes, lo gastado en el mes y lo que queda del
/// presupuesto (el mismo cálculo de las pantallas Cuentas, Resumen y Presupuesto).
class _Cifras extends ConsumerWidget {
  const _Cifras(this.periodo);

  final Periodo periodo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final esquema = Theme.of(context).colorScheme;
    final resumen = ref.watch(resumenDelMesProvider(periodo)).value;
    final cuentas = ref.watch(todasLasCuentasProvider).value;
    final saldos = ref.watch(saldosProvider).value;

    void irPersonal(String ruta) {
      ref.read(libroActivoProvider.notifier).elegir(IdsSemilla.libroPersonal);
      context.go(ruta);
    }

    final _CifraGrande tienes;
    if (cuentas == null || saldos == null) {
      tienes = const _CifraGrande(clave: Key('inicio_tienes'), titulo: 'Tienes', valor: '…');
    } else {
      final personales = [
        for (final c in cuentas)
          if (c.libroId == IdsSemilla.libroPersonal && c.activa && c.controlaSaldo) c,
      ];
      Dinero saldo(Cuenta c) => saldos[c.id] ?? Dinero.cero;
      final disponible = Dinero.suma([
        for (final c in personales)
          if (c.tipo != TipoCuenta.tarjetaCredito) saldo(c),
      ]);
      // En una tarjeta, el saldo negativo es deuda.
      final deuda = Dinero.suma([
        for (final c in personales)
          if (c.tipo == TipoCuenta.tarjetaCredito) Dinero.max(-saldo(c), Dinero.cero),
      ]);
      tienes = _CifraGrande(
        clave: const Key('inicio_tienes'),
        titulo: 'Tienes',
        valor: disponible.formatear(),
        colorValor: disponible.esNegativo ? esquema.error : null,
        detalle: [
          'En tus bancos, ahorros y efectivo.',
          if (deuda.esPositivo) 'Debes ${deuda.formatear()} en tarjetas.',
        ].join('\n'),
        accion: 'Ver cuentas',
        alAccion: () => irPersonal(Rutas.cuentas),
      );
    }

    final _CifraGrande gastaste;
    final _CifraGrande queda;
    if (resumen == null) {
      gastaste = const _CifraGrande(
        clave: Key('inicio_gastaste'),
        titulo: 'Gastaste este mes',
        valor: '…',
      );
      queda = const _CifraGrande(
        clave: Key('inicio_presupuesto'),
        titulo: 'Te queda del presupuesto',
        valor: '…',
      );
    } else {
      gastaste = _CifraGrande(
        clave: const Key('inicio_gastaste'),
        titulo: 'Gastaste este mes',
        valor: resumen.gastoTotal.formatear(),
        detalle: 'Todo lo gastado en ${periodo.nombre}.',
        accion: 'Ver movimientos',
        alAccion: () => irPersonal(Rutas.movimientos),
      );
      if (resumen.presupuestos.isEmpty) {
        queda = _CifraGrande(
          clave: const Key('inicio_presupuesto'),
          titulo: 'Te queda del presupuesto',
          valor: '—',
          detalle: 'Aún no tienes presupuesto para este mes.',
          accion: 'Poner presupuesto',
          alAccion: () => irPersonal(Rutas.presupuesto),
        );
      } else {
        final disponible = resumen.disponible;
        final semaforo = semaforoDe(
          gastado: resumen.gastadoConTope,
          presupuesto: resumen.presupuestado,
        );
        queda = _CifraGrande(
          clave: const Key('inicio_presupuesto'),
          titulo: disponible.esNegativo ? 'Te pasaste del presupuesto' : 'Te queda del presupuesto',
          valor: disponible.abs.formatear(),
          colorValor: colorSemaforo(semaforo, esquema),
          barra: resumen.presupuestado.esPositivo
              ? '${barraDeBloques(_porcentajeUsado(resumen))} usado'
              : null,
          detalle:
              'Gastaste ${resumen.gastadoConTope.formatear()} de '
              '${resumen.presupuestado.formatear()}.',
          accion: 'Ver presupuesto',
          alAccion: () => irPersonal(Rutas.presupuesto),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, restricciones) => restricciones.maxWidth >= 720
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tienes.alineada()),
                    Expanded(child: gastaste.alineada()),
                    Expanded(child: queda.alineada()),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [tienes, gastaste, queda],
              ),
      ),
    );
  }
}

/// Cuánto del presupuesto del mes ya se gastó, en porcentaje entero.
int _porcentajeUsado(ResumenMes resumen) =>
    (resumen.gastadoConTope.centavos * 100 / resumen.presupuestado.centavos).round();

class _CifraGrande extends StatelessWidget {
  const _CifraGrande({
    required this.clave,
    required this.titulo,
    required this.valor,
    this.detalle,
    this.barra,
    this.colorValor,
    this.accion,
    this.alAccion,
    this.alinear = false,
  });

  final Key clave;
  final String titulo;
  final String valor;
  final String? detalle;

  /// Barra de bloques de terminal bajo la cifra: `[▓▓▓▓▓▓▓▓▓░] 88% usado`.
  final String? barra;
  final Color? colorValor;
  final String? accion;
  final VoidCallback? alAccion;

  /// Lado a lado, el título ocupa siempre dos líneas: así las tres cifras quedan a la misma altura
  /// aunque un título sea más largo.
  final bool alinear;

  _CifraGrande alineada() => _CifraGrande(
    clave: clave,
    titulo: titulo,
    valor: valor,
    detalle: detalle,
    barra: barra,
    colorValor: colorValor,
    accion: accion,
    alAccion: alAccion,
    alinear: true,
  );

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estiloTitulo = tema.textTheme.titleLarge;
    final altoLinea =
        MediaQuery.textScalerOf(context).scale(estiloTitulo?.fontSize ?? 22) *
        (estiloTitulo?.height ?? 1.3);
    final textoTitulo = Text(titulo, style: estiloTitulo, maxLines: 2);
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        // Con las tarjetas lado a lado (misma altura), el botón queda abajo en las tres.
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (alinear) SizedBox(height: altoLinea * 2, child: textoTitulo) else textoTitulo,
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: CifraDescifrada(
                    valor,
                    claveTexto: clave,
                    style: tema.textTheme.displaySmall?.copyWith(
                      color: colorValor,
                      fontWeight: FontWeight.w800,
                      shadows: brillo(colorValor ?? TemaKali.azul),
                    ),
                  ),
                ),
                if (barra != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    barra!,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    softWrap: false,
                    style: tema.textTheme.bodyMedium?.copyWith(color: colorValor),
                  ),
                ],
                if (detalle != null) ...[
                  const SizedBox(height: 8),
                  Text(detalle!, style: tema.textTheme.bodyLarge),
                ],
              ],
            ),
            if (accion != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton(
                  onPressed: alAccion,
                  style: TextButton.styleFrom(textStyle: tema.textTheme.titleMedium),
                  child: Text(accion!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Los últimos seis meses del libro Personal en dos gráficos que se mueven (Hito 20): ingresos y
/// gastos por mes, y en qué se fue el dinero. El detalle, con filtros, está en «Análisis».
class _Graficos extends ConsumerWidget {
  const _Graficos(this.hoy);

  final Fecha hoy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtro = FiltroAnalisis(
      libros: LibrosAnalisis.personal,
      rango: RangoFechas(hoy.periodo.sumarMeses(-5).primerDia, hoy),
    );
    final tablero = ref.watch(tableroProvider(filtro)).value;
    if (tablero == null) {
      return const SizedBox.shrink();
    }
    final a = tablero.actual;
    final flujo = TarjetaGrafico(
      titulo: 'Ingresos y gastos',
      subtitulo: 'Tus últimos 6 meses',
      grafico: GraficoIngresosGastos(a, alto: 170),
    );
    final dona = TarjetaGrafico(
      titulo: '¿En qué se fue?',
      subtitulo: 'Gasto por categoría, 6 meses',
      grafico: DonaCompacta(
        porCategoria: a.porCategoria,
        colores: tablero.colores,
        nombres: {for (final c in tablero.categorias.values) c.id: c.nombre},
      ),
    );
    return Padding(
      key: const Key('inicio_graficos'),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, restricciones) => restricciones.maxWidth >= 720
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: flujo),
                  Expanded(flex: 2, child: dona),
                ],
              )
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [flujo, dona]),
      ),
    );
  }
}

/// Botones grandes para lo de todos los días.
class _Botones extends ConsumerWidget {
  const _Botones();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final estilo = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(240, 64)),
      textStyle: WidgetStatePropertyAll(tema.textTheme.titleMedium),
      iconSize: const WidgetStatePropertyAll(28),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          FilledButton.icon(
            key: const Key('inicio_registrar_gasto'),
            style: estilo,
            onPressed: () => abrirRegistroEnLote(context, ref),
            icon: const Icon(Icons.remove_circle_outline),
            label: const Text('Registrar un gasto'),
          ),
          FilledButton.icon(
            key: const Key('inicio_registrar_ingreso'),
            style: estilo,
            onPressed: () => abrirRegistroEnLote(context, ref, tipo: TipoMovimiento.ingreso),
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('Registrar un ingreso'),
          ),
          FilledButton.tonalIcon(
            style: estilo,
            onPressed: () => context.go(Rutas.checklist),
            icon: const Icon(Icons.checklist),
            label: const Text('Pagos del mes'),
          ),
          OutlinedButton.icon(
            key: const Key('inicio_ver_analisis'),
            style: estilo,
            onPressed: () => context.go(Rutas.analisis),
            icon: const Icon(Icons.insights),
            label: const Text('Ver análisis detallado'),
          ),
          OutlinedButton.icon(
            style: estilo,
            onPressed: () => context.go(Rutas.movimientos),
            icon: const Icon(Icons.receipt_long),
            label: const Text('Ver mis movimientos'),
          ),
        ],
      ),
    );
  }
}

/// Una línea con el resultado del mes de Casa Mirador y un acceso a su análisis.
class _LineaNegocio extends ConsumerWidget {
  const _LineaNegocio(this.periodo);

  final Periodo periodo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumen = ref.watch(resumenNegocioProvider(periodo)).value;
    if (resumen == null) {
      return const SizedBox.shrink();
    }
    final mes = resumen.mes;
    final resultado = mes.resultadoReal;
    return Card(
      key: const Key('inicio_negocio'),
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: ListTile(
        leading: const Icon(Icons.villa_outlined, size: 32),
        title: Text('Casa Mirador en ${periodo.nombre}'),
        subtitle: Text(
          'Ingresos ${mes.ingresos.formatear()} · Gastos ${mes.gastos.formatear()} · '
          '${resultado.esNegativo ? 'Pérdida' : 'Resultado'} ${resultado.abs.formatear()}',
        ),
        trailing: TextButton(
          onPressed: () {
            ref.read(filtroAnalisisProvider.notifier)
              ..libros(LibrosAnalisis.negocio)
              ..preset(PresetPeriodo.esteMes);
            context.go(Rutas.analisis);
          },
          child: const Text('Ver análisis'),
        ),
      ),
    );
  }
}
