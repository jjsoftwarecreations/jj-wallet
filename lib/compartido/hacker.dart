import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../app/tema.dart';
import '../core/texto.dart';

/// Piezas del estilo hacker (Hito 20): cuadrícula de fondo, el prompt de Kali, cifras que se
/// descifran y lo que se mueve en los gráficos. Todo lo animado se apaga con [EfectosHacker].

/// ¿Están encendidos las animaciones y los efectos? Los apaga la persona en Ajustes o Windows con
/// «reducir movimiento». Sin un [EfectosHacker] encima (un widget suelto), apagados.
class EfectosHacker extends InheritedWidget {
  const EfectosHacker({required this.activos, required super.child, super.key});

  final bool activos;

  static bool de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EfectosHacker>()?.activos ?? false;

  @override
  bool updateShouldNotify(EfectosHacker anterior) => anterior.activos != activos;
}

/// Brillo de neón alrededor de un texto.
List<Shadow> brillo(Color color, {double radio = 14, double fuerza = 0.55}) => [
  Shadow(
    color: color.withValues(alpha: fuerza),
    blurRadius: radio,
  ),
];

/// Cuadrícula tenue detrás del contenido, como papel milimetrado de un monitor.
class FondoHacker extends StatelessWidget {
  const FondoHacker({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: const _Cuadricula(), child: child);
}

class _Cuadricula extends CustomPainter {
  const _Cuadricula();

  static const _paso = 32.0;

  @override
  void paint(Canvas canvas, Size size) {
    final trazo = Paint()
      ..color = TemaKali.azul.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += _paso) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), trazo);
    }
    for (var y = 0.0; y <= size.height; y += _paso) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), trazo);
    }
  }

  @override
  bool shouldRepaint(_Cuadricula anterior) => false;
}

/// El cursor de la terminal: un bloque cian que parpadea (fijo con los efectos apagados).
class CursorTerminal extends StatefulWidget {
  const CursorTerminal({this.alto = 18, super.key});

  final double alto;

  @override
  State<CursorTerminal> createState() => _CursorTerminalState();
}

class _CursorTerminalState extends State<CursorTerminal> with SingleTickerProviderStateMixin {
  late final _parpadeo = AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (EfectosHacker.de(context)) {
      if (!_parpadeo.isAnimating) {
        _parpadeo.repeat();
      }
    } else {
      _parpadeo
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _parpadeo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _parpadeo,
    builder: (context, _) => Opacity(
      opacity: _parpadeo.value < 0.5 ? 1 : 0,
      child: Container(
        width: widget.alto * 0.5,
        height: widget.alto,
        decoration: BoxDecoration(
          color: TemaKali.cian,
          boxShadow: [BoxShadow(color: TemaKali.cian.withValues(alpha: 0.6), blurRadius: 8)],
        ),
      ),
    ),
  );
}

/// Nombre de carpeta de una pantalla para el prompt: «Rol de pagos» → `rol_de_pagos`.
String rutaDePrompt(String titulo) => normalizarBusqueda(titulo).replaceAll(RegExp(r'\s+'), '_');

/// El prompt de Kali sobre una pantalla:
///
///     ┌──(jj㉿wallet)-[~/prestamo]
///     └─$ <hijo> █
class PromptKali extends StatelessWidget {
  const PromptKali({required this.ruta, required this.hijo, super.key});

  /// La «carpeta» de la pantalla, como la da [rutaDePrompt].
  final String ruta;

  /// Lo que va tras el `$`: el título de la pantalla o un comando.
  final Widget hijo;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final base = tema.textTheme.bodyMedium!;
    final azul = base.copyWith(color: TemaKali.azul);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Decorativo: el lector de pantalla lee solo el título.
        ExcludeSemantics(
          child: Text.rich(
            TextSpan(
              style: azul,
              children: [
                const TextSpan(text: '┌──('),
                TextSpan(
                  text: 'jj㉿wallet',
                  style: TextStyle(color: TemaKali.cian, shadows: brillo(TemaKali.cian, radio: 8)),
                ),
                const TextSpan(text: ')-['),
                TextSpan(
                  text: '~/$ruta',
                  style: TextStyle(color: tema.colorScheme.onSurface),
                ),
                const TextSpan(text: ']'),
              ],
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ExcludeSemantics(child: Text(r'└─$ ', style: azul)),
            Flexible(child: hijo),
            const SizedBox(width: 8),
            const ExcludeSemantics(child: CursorTerminal()),
          ],
        ),
      ],
    );
  }
}

/// Una cifra que se «descifra» al aparecer y cada vez que cambia: los dígitos bailan y se van
/// fijando de izquierda a derecha. Con los efectos apagados es un texto normal.
class CifraDescifrada extends StatefulWidget {
  const CifraDescifrada(this.texto, {this.claveTexto, this.style, super.key});

  final String texto;

  /// Llave del [Text] que muestra la cifra (las pruebas la leen por su llave).
  final Key? claveTexto;
  final TextStyle? style;

  @override
  State<CifraDescifrada> createState() => _CifraDescifradaState();
}

class _CifraDescifradaState extends State<CifraDescifrada> with SingleTickerProviderStateMixin {
  late final _avance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  final _azar = math.Random();
  var _activos = false;
  var _iniciada = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _activos = EfectosHacker.de(context);
    if (!_activos) {
      _avance.stop();
    } else if (!_iniciada) {
      _avance.forward(from: 0);
    }
    _iniciada = true;
  }

  @override
  void didUpdateWidget(CifraDescifrada anterior) {
    super.didUpdateWidget(anterior);
    if (_activos && anterior.texto != widget.texto) {
      _avance.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _avance.dispose();
    super.dispose();
  }

  String _mostrado() {
    final texto = widget.texto;
    if (!_avance.isAnimating) {
      return texto;
    }
    final listos = (_avance.value * texto.length).floor();
    final salida = StringBuffer();
    for (var i = 0; i < texto.length; i++) {
      final unidad = texto.codeUnitAt(i);
      final esDigito = unidad >= 0x30 && unidad <= 0x39;
      salida.write(i < listos || !esDigito ? texto[i] : '${_azar.nextInt(10)}');
    }
    return salida.toString();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _avance,
    builder: (context, _) => Text(_mostrado(), key: widget.claveTexto, style: widget.style),
  );
}

/// Construye [builder] con un avance de 0 a 1 al aparecer (los gráficos crecen desde cero). Con
/// los efectos apagados, directamente en 1.
class EntradaAnimada extends StatelessWidget {
  const EntradaAnimada({
    required this.builder,
    this.duracion = const Duration(milliseconds: 900),
    super.key,
  });

  final Widget Function(BuildContext context, double avance) builder;
  final Duration duracion;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: EfectosHacker.de(context) ? 0 : 1, end: 1),
    duration: duracion,
    curve: Curves.easeOutCubic,
    builder: (context, avance, _) => builder(context, avance),
  );
}

/// Duración de las transiciones de los gráficos al cambiar de filtro: nula con los efectos
/// apagados.
Duration duracionGrafico(BuildContext context) =>
    EfectosHacker.de(context) ? const Duration(milliseconds: 600) : Duration.zero;

/// Una línea cian que barre el gráfico de izquierda a derecha, como un escáner. Va en un `Stack`
/// sobre el gráfico; con los efectos apagados no dibuja nada.
class BarridoEscaner extends StatefulWidget {
  const BarridoEscaner({super.key});

  @override
  State<BarridoEscaner> createState() => _BarridoEscanerState();
}

class _BarridoEscanerState extends State<BarridoEscaner> with SingleTickerProviderStateMixin {
  late final _barrido = AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (EfectosHacker.de(context)) {
      if (!_barrido.isAnimating) {
        _barrido.repeat();
      }
    } else {
      _barrido.stop();
    }
  }

  @override
  void dispose() {
    _barrido.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EfectosHacker.de(context)
      ? IgnorePointer(
          child: ExcludeSemantics(
            child: CustomPaint(painter: _LineaEscaner(_barrido), size: Size.infinite),
          ),
        )
      : const SizedBox.shrink();
}

class _LineaEscaner extends CustomPainter {
  _LineaEscaner(this.avance) : super(repaint: avance);

  final Animation<double> avance;

  @override
  void paint(Canvas canvas, Size size) {
    final t = avance.value;
    // Aparece y se desvanece en los bordes.
    final fuerza = (math.min(t, 1 - t) * 12).clamp(0.0, 1.0);
    final x = t * size.width;
    final halo = Paint()
      ..color = TemaKali.cian.withValues(alpha: 0.35 * fuerza)
      ..strokeWidth = 10
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    final linea = Paint()
      ..color = TemaKali.cian.withValues(alpha: 0.9 * fuerza)
      ..strokeWidth = 1.5;
    canvas
      ..drawLine(Offset(x, 0), Offset(x, size.height), halo)
      ..drawLine(Offset(x, 0), Offset(x, size.height), linea);
  }

  @override
  bool shouldRepaint(_LineaEscaner anterior) => false;
}

/// Un punto cian con una onda que late: marca el dato más reciente. Quieto con los efectos
/// apagados.
class PuntoEnVivo extends StatefulWidget {
  const PuntoEnVivo({this.color = TemaKali.cian, super.key});

  final Color color;

  static const lado = 28.0;

  @override
  State<PuntoEnVivo> createState() => _PuntoEnVivoState();
}

class _PuntoEnVivoState extends State<PuntoEnVivo> with SingleTickerProviderStateMixin {
  late final _latido = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (EfectosHacker.de(context)) {
      if (!_latido.isAnimating) {
        _latido.repeat();
      }
    } else {
      _latido
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _latido.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: SizedBox.square(
        dimension: PuntoEnVivo.lado,
        child: AnimatedBuilder(
          animation: _latido,
          builder: (context, _) => CustomPaint(painter: _Latido(_latido.value, widget.color)),
        ),
      ),
    ),
  );
}

class _Latido extends CustomPainter {
  const _Latido(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = size.center(Offset.zero);
    if (t > 0) {
      canvas.drawCircle(
        centro,
        4 + t * (size.width / 2 - 4),
        Paint()..color = color.withValues(alpha: 0.5 * (1 - t)),
      );
    }
    canvas
      ..drawCircle(
        centro,
        6,
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawCircle(centro, 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Latido anterior) => anterior.t != t || anterior.color != color;
}

/// Un anillo de trazos que gira alrededor de [child] (la dona). Quieto con los efectos apagados.
class AnilloGiratorio extends StatefulWidget {
  const AnilloGiratorio({required this.child, super.key});

  final Widget child;

  @override
  State<AnilloGiratorio> createState() => _AnilloGiratorioState();
}

class _AnilloGiratorioState extends State<AnilloGiratorio> with SingleTickerProviderStateMixin {
  late final _giro = AnimationController(vsync: this, duration: const Duration(seconds: 12));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (EfectosHacker.de(context)) {
      if (!_giro.isAnimating) {
        _giro.repeat();
      }
    } else {
      _giro.stop();
    }
  }

  @override
  void dispose() {
    _giro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _AnilloDeTrazos(_giro),
    child: Padding(padding: const EdgeInsets.all(8), child: widget.child),
  );
}

class _AnilloDeTrazos extends CustomPainter {
  _AnilloDeTrazos(this.giro) : super(repaint: giro);

  final Animation<double> giro;

  static const _trazos = 48;

  @override
  void paint(Canvas canvas, Size size) {
    final trazo = Paint()
      ..color = TemaKali.cian.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final caja = Offset.zero & size;
    const paso = 2 * math.pi / _trazos;
    final inicio = giro.value * 2 * math.pi;
    for (var i = 0; i < _trazos; i++) {
      canvas.drawArc(caja.deflate(1), inicio + i * paso, paso * 0.55, false, trazo);
    }
  }

  @override
  bool shouldRepaint(_AnilloDeTrazos anterior) => false;
}

/// Una fila de textos que corre de derecha a izquierda sin fin, como la cinta de un teletipo. Con
/// los efectos apagados queda quieta (se ve lo que cabe).
class CintaCorrediza extends StatefulWidget {
  const CintaCorrediza({required this.hijos, this.separacion = 48, super.key});

  final List<Widget> hijos;
  final double separacion;

  /// Píxeles por segundo.
  static const velocidad = 40.0;

  @override
  State<CintaCorrediza> createState() => _CintaCorredizaState();
}

class _CintaCorredizaState extends State<CintaCorrediza> with SingleTickerProviderStateMixin {
  final _desplazamiento = ScrollController();
  late final Ticker _reloj = createTicker(_alAvanzar);

  void _alAvanzar(Duration transcurrido) {
    if (!_desplazamiento.hasClients) {
      return;
    }
    final posicion = _desplazamiento.position;
    // El contenido va dos veces: al llegar a la mitad se vuelve al inicio sin que se note.
    final mitad = (posicion.maxScrollExtent + posicion.viewportDimension) / 2;
    if (mitad > 0) {
      _desplazamiento.jumpTo(
        (transcurrido.inMicroseconds / 1e6 * CintaCorrediza.velocidad) % mitad,
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (EfectosHacker.de(context)) {
      if (!_reloj.isActive) {
        _reloj.start();
      }
    } else {
      _reloj.stop();
      if (_desplazamiento.hasClients) {
        _desplazamiento.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    _reloj.dispose();
    _desplazamiento.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vueltas = EfectosHacker.de(context) ? 2 : 1;
    return SingleChildScrollView(
      controller: _desplazamiento,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Row(
        children: [
          for (var v = 0; v < vueltas; v++)
            for (final hijo in widget.hijos)
              Padding(
                padding: EdgeInsets.only(right: widget.separacion),
                child: hijo,
              ),
        ],
      ),
    );
  }
}

/// Barra de bloques de una terminal: `[▓▓▓▓▓▓▓▓░░] 80%`.
String barraDeBloques(int porcentaje, {int largo = 10}) {
  final llenos = (porcentaje.clamp(0, 100) * largo / 100).round();
  return '[${'▓' * llenos}${'░' * (largo - llenos)}] $porcentaje%';
}
