import 'dart:io';
import 'dart:typed_data';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../compartido/administracion_ui.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/resultado.dart';
import '../../datos/importar_tabla_banco.dart';
import '../../datos/plantilla_prestamo.dart';
import 'asistente_importacion.dart';

/// Un archivo elegido o soltado sobre la pantalla: su nombre y su contenido.
typedef ArchivoElegido = ({String nombre, Uint8List bytes});

/// Diálogo del sistema para elegir la tabla del préstamo (Excel o CSV); `null` si se cancela.
Future<ArchivoElegido?> elegirArchivoPrestamo() async {
  final archivo = await openFile(
    acceptedTypeGroups: const [
      XTypeGroup(label: 'Tabla del préstamo (Excel o CSV)', extensions: ['xlsx', 'csv', 'txt']),
    ],
  );
  return archivo == null ? null : (nombre: archivo.name, bytes: await archivo.readAsBytes());
}

/// Cómo se elige el archivo. Las pruebas lo reemplazan para no abrir el diálogo del sistema.
final lectorArchivoPrestamoProvider = Provider<Future<ArchivoElegido?> Function()>(
  (_) => elegirArchivoPrestamo,
);

/// Pide dónde guardar la plantilla y la escribe; devuelve la ruta, o `null` si se cancela.
Future<String?> guardarPlantilla(Uint8List bytes) async {
  final destino = await getSaveLocation(
    suggestedName: nombreArchivoPlantilla,
    acceptedTypeGroups: const [
      XTypeGroup(label: 'Libro de Excel', extensions: ['xlsx']),
    ],
  );
  if (destino == null) {
    return null;
  }
  final ruta = destino.path.toLowerCase().endsWith('.xlsx') ? destino.path : '${destino.path}.xlsx';
  await File(ruta).writeAsBytes(bytes, flush: true);
  return ruta;
}

/// Cómo se guarda la plantilla. Las pruebas lo reemplazan para no abrir el diálogo del sistema.
final guardarPlantillaProvider = Provider<Future<String?> Function(Uint8List bytes)>(
  (_) => guardarPlantilla,
);

/// «Descargar plantilla»: la guarda donde la persona elija y le dice qué hacer con ella.
Future<void> descargarPlantilla(BuildContext context, WidgetRef ref) async {
  final ruta = await ref.read(guardarPlantillaProvider)(crearPlantillaPrestamo());
  if (ruta != null && context.mounted) {
    avisar(
      context,
      'Plantilla guardada en $ruta. Llénala en Excel y arrástrala a la pantalla Préstamo.',
    );
  }
}

/// El archivo que la persona soltó sobre la pantalla Préstamo. Lo toma el formulario (préstamo
/// nuevo) o el detalle (reemplazar la tabla), el que esté a la vista.
final archivoSoltadoProvider = NotifierProvider<ArchivoSoltado, ArchivoElegido?>(
  ArchivoSoltado.new,
);

class ArchivoSoltado extends Notifier<ArchivoElegido?> {
  @override
  ArchivoElegido? build() => null;

  void soltar(ArchivoElegido archivo) => state = archivo;

  /// Lo entrega una sola vez.
  ArchivoElegido? tomar() {
    final archivo = state;
    state = null;
    return archivo;
  }
}

/// Lo que se importó de un archivo: sus datos y su tabla ya limpia y revisada.
typedef Importacion = ({ArchivoPrestamo archivo, TablaImportada tabla});

/// Lee el archivo y arma la tabla. Si las columnas se reconocen solas (la plantilla, o una tabla
/// del banco con encabezados), no pregunta nada; si no, abre el asistente para indicarlas. `null`
/// si el archivo no sirve (con un aviso) o si la persona cancela.
Future<Importacion?> importarArchivoPrestamo(
  BuildContext context,
  ArchivoElegido elegido, {
  bool revisarColumnas = false,
}) async {
  switch (leerArchivoPrestamo(elegido.bytes)) {
    case Fallo(:final error):
      avisar(context, '${elegido.nombre}: ${mensajeDeError(error)}');
      return null;
    case Exito(valor: final archivo):
      final mapeo = adivinarMapeo(archivo.filas);
      final directa = !revisarColumnas && mapeo.validar() == null
          ? interpretarTabla(archivo.filas, mapeo).valorONulo
          : null;
      final tabla =
          directa ??
          await abrirAsistenteImportacion(context, archivo.filas, textoCsv: archivo.textoCsv);
      if (tabla == null) {
        return null;
      }
      return (
        archivo: archivo,
        tabla: TablaImportada(tabla.cuotas, [...archivo.notas, ...tabla.avisos]),
      );
  }
}

/// Zona de la pantalla Préstamo donde se puede soltar el Excel o el CSV.
class ZonaSoltarArchivo extends ConsumerStatefulWidget {
  const ZonaSoltarArchivo({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ZonaSoltarArchivo> createState() => _ZonaSoltarArchivoState();
}

class _ZonaSoltarArchivoState extends ConsumerState<ZonaSoltarArchivo> {
  var _encima = false;

  Future<void> _soltado(DropDoneDetails detalles) async {
    setState(() => _encima = false);
    final archivo = detalles.files.firstOrNull;
    if (archivo == null) {
      return;
    }
    final bytes = await archivo.readAsBytes();
    ref.read(archivoSoltadoProvider.notifier).soltar((nombre: archivo.name, bytes: bytes));
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return DropTarget(
      onDragEntered: (_) => setState(() => _encima = true),
      onDragExited: (_) => setState(() => _encima = false),
      onDragDone: _soltado,
      child: Stack(
        children: [
          widget.child,
          if (_encima)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  key: const Key('zona_soltar'),
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: esquema.primaryContainer.withValues(alpha: 0.85),
                    border: Border.all(color: esquema.primary, width: 2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Suelta aquí el Excel o el CSV del préstamo',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: esquema.onPrimaryContainer),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
