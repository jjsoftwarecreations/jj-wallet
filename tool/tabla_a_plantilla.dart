// Convierte una tabla de amortización (CSV o Excel del banco, o una transcrita de un PDF) en la
// plantilla de JJ Wallet ya llena, lista para arrastrar a la pantalla Préstamo (Hito 19).
//
// Uso (desde la raíz del proyecto):
//   dart run tool/tabla_a_plantilla.dart <tabla.csv|xlsx> <salida.xlsx> [dato=valor ...]
//
// Datos opcionales de la hoja «Préstamo»: nombre, banco, monto, tasa, cuotas, desembolso, dia,
// cuenta, pagadas. Ejemplo:
//   dart run tool/tabla_a_plantilla.dart test/fixtures/tabla_del_banco.csv salida.xlsx
//     nombre="Préstamo de la casa" banco="Banco Boreal" monto=48000 tasa=6,5
//     cuotas=240 desembolso=20/02/2026 dia=2 cuenta=Boreal
//
// Los seguros se reparten por el nombre de su columna: desgravamen, incendio u otros.
import 'dart:io';
import 'dart:typed_data';

import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/texto.dart';
import 'package:jj_wallet/datos/importar_tabla_banco.dart';
import 'package:jj_wallet/datos/plantilla_prestamo.dart';

const _claves = {
  'nombre': CampoPrestamo.nombre,
  'banco': CampoPrestamo.entidad,
  'monto': CampoPrestamo.monto,
  'tasa': CampoPrestamo.tasa,
  'cuotas': CampoPrestamo.plazo,
  'desembolso': CampoPrestamo.desembolso,
  'dia': CampoPrestamo.diaDebito,
  'cuenta': CampoPrestamo.cuentaDebito,
  'pagadas': CampoPrestamo.yaPagadas,
};

void main(List<String> args) {
  if (args.length < 2) {
    stderr.writeln('Uso: dart run tool/tabla_a_plantilla.dart <tabla> <salida.xlsx> [dato=valor]');
    exit(64);
  }
  final archivo = leerArchivoPrestamo(Uint8List.fromList(File(args[0]).readAsBytesSync()))
      .valorOLanzar;
  final filas = archivo.filas;
  final mapeo = adivinarMapeo(filas);
  if (mapeo.validar() case final error?) {
    stderr.writeln('No se reconocen las columnas: ${error.mensaje}');
    exit(65);
  }
  final encabezado = filas.first;
  int? columna(CampoTabla campo) => mapeo.columnasDe(campo).firstOrNull;
  String celda(List<String> fila, int? c) => c == null || c >= fila.length ? '' : fila[c];
  num? monto(String texto) => texto.isEmpty ? null : leerMonto(texto).valorOLanzar.centavos / 100;

  final cuotas = <List<Object?>>[];
  for (final fila in filas.skip(1)) {
    final fecha = leerFecha(celda(fila, columna(CampoTabla.fecha)));
    if (fecha == null) {
      continue; // totales, filas en blanco
    }
    // Seguros por su nombre: desgravamen, incendio u otros cargos.
    var desgravamen = 0;
    var incendio = 0;
    var otros = 0;
    for (final c in mapeo.columnasDe(CampoTabla.seguros)) {
      final valor = leerMonto(celda(fila, c)).valorOLanzar.centavos;
      final nombre = normalizarBusqueda(encabezado[c]);
      if (nombre.contains('desg')) {
        desgravamen += valor;
      } else if (nombre.contains('inc')) {
        incendio += valor;
      } else {
        otros += valor;
      }
    }
    cuotas.add([
      int.tryParse(celda(fila, columna(CampoTabla.numero))) ?? cuotas.length + 1,
      fecha,
      monto(celda(fila, columna(CampoTabla.capital))),
      monto(celda(fila, columna(CampoTabla.interes))),
      desgravamen / 100,
      incendio / 100,
      otros == 0 ? null : otros / 100,
      monto(celda(fila, columna(CampoTabla.total))),
      monto(celda(fila, columna(CampoTabla.saldo))),
    ]);
  }

  final datos = <CampoPrestamo, Object>{};
  for (final arg in args.skip(2)) {
    final i = arg.indexOf('=');
    final campo = i < 0 ? null : _claves[arg.substring(0, i)];
    if (campo == null) {
      stderr.writeln('Dato desconocido: $arg (usa ${_claves.keys.join(', ')}).');
      exit(64);
    }
    final valor = arg.substring(i + 1);
    datos[campo] = switch (campo) {
      CampoPrestamo.desembolso => leerFecha(valor) ?? valor,
      CampoPrestamo.monto => Dinero.parsear(valor).valorOLanzar.centavos / 100,
      CampoPrestamo.plazo ||
      CampoPrestamo.diaDebito ||
      CampoPrestamo.yaPagadas => int.tryParse(valor) ?? valor,
      _ => valor,
    };
  }
  File(args[1]).writeAsBytesSync(crearPlantillaPrestamo(datos: datos, cuotas: cuotas));
  final primera = cuotas.firstOrNull?[1] as Fecha?;
  final ultima = cuotas.lastOrNull?[1] as Fecha?;
  stdout.writeln(
    'Plantilla con ${cuotas.length} filas (${primera?.corta} a ${ultima?.corta}) en ${args[1]}',
  );
}
