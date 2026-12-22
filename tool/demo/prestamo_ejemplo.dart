// Préstamo de ejemplo con las reglas de un banco real y montos inventados (Hito 19). Lo usan la
// demostración, el recorrido y el paso a paso de la plantilla: nunca llevan datos reales.
import 'dart:typed_data';

import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/datos/importar_tabla_banco.dart';
import 'package:jj_wallet/datos/plantilla_prestamo.dart';
import 'package:jj_wallet/motores/amortizacion_alemana.dart';

/// Una fila de la tabla del banco, con los seguros por separado como en la plantilla.
typedef FilaEjemplo = ({
  int numero,
  Fecha vencimiento,
  Dinero capital,
  Dinero interes,
  Dinero desgravamen,
  Dinero incendio,
  Dinero saldo,
});

extension TotalFila on FilaEjemplo {
  Dinero get total => capital + interes + desgravamen + incendio;
}

/// `saldo × ppm × días / (1.000.000 × 360)`, redondeado al centavo.
Dinero _porDias(Dinero saldo, int ppm, int dias) {
  const divisor = 1000000 * 360;
  return Dinero.centavos((saldo.centavos * ppm * dias + divisor ~/ 2) ~/ divisor);
}

/// El día 2 de [periodo] o, si cae en fin de semana, el lunes siguiente (así imprimen algunos
/// bancos).
Fecha _vencimientoEn(Periodo periodo) {
  final dos = periodo.dia(2);
  return switch (dos.diaDeSemana) {
    6 => dos.sumarDias(2),
    7 => dos.sumarDias(1),
    _ => dos,
  };
}

/// Tabla como la de un banco: vence el 2 de cada mes (o el lunes siguiente), la cuota 1 es de
/// gracia (sin capital ni interés; los días desde el desembolso se cobran en la 2), el capital se
/// reparte parejo en las demás y el interés es saldo × tasa × días reales / 360. Seguros
/// inventados: desgravamen de 0,8 % anual sobre el saldo e incendio de 60 centavos por día.
List<FilaEjemplo> tablaEstiloBanco({
  required Dinero monto,
  required int tasaPpm,
  required int cuotas,
  required Fecha desembolso,
}) {
  final filas = <FilaEjemplo>[];
  var saldo = monto;
  var desde = desembolso;
  for (var n = 1; n <= cuotas; n++) {
    final vence = _vencimientoEn(desembolso.periodo.sumarMeses(n));
    if (n == 1) {
      filas.add((
        numero: 1,
        vencimiento: vence,
        capital: Dinero.cero,
        interes: Dinero.cero,
        desgravamen: Dinero.cero,
        incendio: Dinero.cero,
        saldo: saldo,
      ));
      continue;
    }
    final dias = desde.diasHasta(vence);
    final despues = Dinero.centavos(
      (monto.centavos * (cuotas - n) * 2 + (cuotas - 1)) ~/ ((cuotas - 1) * 2),
    );
    filas.add((
      numero: n,
      vencimiento: vence,
      capital: saldo - despues,
      interes: _porDias(saldo, tasaPpm, dias),
      desgravamen: _porDias(saldo, 8000, dias),
      incendio: Dinero.centavos(60 * dias),
      saldo: despues,
    ));
    saldo = despues;
    desde = vence;
  }
  return filas;
}

/// Las cuotas de [filas] para el motor, como las guarda la app al importar.
List<Cuota> cuotasDe(List<FilaEjemplo> filas) => [
  for (final f in filas)
    Cuota(
      numero: f.numero,
      fechaVencimiento: f.vencimiento,
      capital: f.capital,
      interes: f.interes,
      seguros: f.desgravamen + f.incendio,
      saldoDespues: f.saldo,
    ),
];

num _unidades(Dinero d) => d.centavos / 100;

/// El monto como lo imprime el banco: `48,120.35`.
String _impreso(Dinero d) => d.formatear(conSimbolo: false);

/// La plantilla de JJ Wallet llena con [filas]. [comoDelBanco]: la tabla pegada desde el PDF del
/// banco, con montos y fechas como texto (`48,120.35`, `2026/04/02`), la fila de la cuota 0 y los
/// totales al final, para ver cómo la app lo limpia. [conErrores]: falta una cuota a la mitad y una
/// cuota total está mal sumada, para ver los avisos por fila.
Uint8List plantillaDeEjemplo({
  required List<FilaEjemplo> filas,
  required Map<CampoPrestamo, Object> datos,
  bool comoDelBanco = false,
  bool conErrores = false,
}) {
  final medio = filas.length ~/ 2;
  String comoTexto(Fecha f) => f.iso.replaceAll('-', '/');
  final cuotas = <List<Object?>>[
    if (comoDelBanco)
      [
        '0',
        comoTexto(datos[CampoPrestamo.desembolso]! as Fecha),
        '0.00',
        '0.00',
        '0.00',
        '0.00',
        '',
        '0.00',
        _impreso(filas.first.saldo),
      ],
    for (final (i, f) in filas.indexed)
      if (!(conErrores && i == medio))
        comoDelBanco
            ? [
                '${f.numero}',
                comoTexto(f.vencimiento),
                _impreso(f.capital),
                _impreso(f.interes),
                _impreso(f.desgravamen),
                _impreso(f.incendio),
                '',
                _impreso(conErrores && i == 3 ? f.total + const Dinero.centavos(1000) : f.total),
                _impreso(f.saldo),
              ]
            : [
                f.numero,
                f.vencimiento,
                _unidades(f.capital),
                _unidades(f.interes),
                _unidades(f.desgravamen),
                _unidades(f.incendio),
                null,
                _unidades(conErrores && i == 3 ? f.total + const Dinero.centavos(1000) : f.total),
                _unidades(f.saldo),
              ],
    if (comoDelBanco)
      [
        'TOTAL',
        '',
        _impreso(Dinero.suma(filas.map((f) => f.capital))),
        _impreso(Dinero.suma(filas.map((f) => f.interes))),
        _impreso(Dinero.suma(filas.map((f) => f.desgravamen))),
        _impreso(Dinero.suma(filas.map((f) => f.incendio))),
        '',
        _impreso(Dinero.suma(filas.map((f) => f.total))),
        '',
      ],
  ];
  return crearPlantillaPrestamo(datos: datos, cuotas: cuotas);
}

/// Importa [bytes] por el mismo camino que la app (leer, reconocer columnas, limpiar y revisar).
TablaImportada importarEjemplo(Uint8List bytes) {
  final archivo = leerArchivoPrestamo(bytes).valorOLanzar;
  return interpretarTabla(archivo.filas, adivinarMapeo(archivo.filas)).valorOLanzar;
}

/// Filas del préstamo de ejemplo para crearlo con la plantilla: desembolsado hace ocho meses, así
/// ya hay cuotas vencidas y la del mes actual (con fecha tope el 2) está por confirmar.
List<FilaEjemplo> filasDelEjemplo(Fecha hoy) => tablaEstiloBanco(
  monto: const Dinero.centavos(3600000),
  tasaPpm: 61500,
  cuotas: 180,
  desembolso: hoy.periodo.sumarMeses(-8).dia(20),
);

/// La hoja «Préstamo» del ejemplo: debitado de la cuenta Boreal el día 2.
Map<CampoPrestamo, Object> datosDelEjemplo(Fecha hoy) => {
  CampoPrestamo.nombre: 'Préstamo de ejemplo',
  CampoPrestamo.entidad: 'Boreal',
  CampoPrestamo.monto: 36000,
  CampoPrestamo.tasa: '6,15',
  CampoPrestamo.plazo: 180,
  CampoPrestamo.desembolso: hoy.periodo.sumarMeses(-8).dia(20),
  CampoPrestamo.diaDebito: 2,
  CampoPrestamo.cuentaDebito: 'Boreal',
};
