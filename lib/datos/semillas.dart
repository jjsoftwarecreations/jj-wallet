import 'package:drift/drift.dart';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/tipos.dart';
import 'base/app_database.dart';

/// Id fijo para una fila semilla: un UUID v7 válido con marca de tiempo 0, así que ordena antes que
/// cualquier fila creada por la persona y es el mismo en todas las instalaciones.
String idSemilla(int numero) =>
    '00000000-0000-7000-8000-${numero.toRadixString(16).padLeft(12, '0')}';

/// Dispositivo que figura como origen de las semillas.
const dispositivoSemilla = 'semilla';

/// Ids de las semillas que el código necesita encontrar (por ejemplo, la categoría de intereses del
/// préstamo en el Hito 13). La persona puede renombrarlas; el id no cambia.
abstract final class IdsSemilla {
  static final libroPersonal = idSemilla(0x0101);
  static final libroNegocio = idSemilla(0x0102);
  static final personaTitular = idSemilla(0x0201);
  static final personaPareja = idSemilla(0x0202);
  static final cuentaEfectivo = idSemilla(0x0401);

  /// Categoría del sueldo mensual (Hito 8: «Registrar sueldo de (mes)»).
  static final categoriaSueldo = _idCategoria(_ingresosPersonal, 'Sueldo');
  static final categoriaInteresesTarjeta = _idCategoria(_gastosPersonal, 'Intereses de tarjeta');
  static final categoriaInteresesPrestamo = _idCategoria(
    _gastosNegocio,
    'Intereses y seguros del préstamo',
  );

  /// Filas que la app usa por su id: se pueden renombrar, pero no borrar ni archivar.
  static final protegidos = {
    libroPersonal,
    libroNegocio,
    personaTitular,
    personaPareja,
    cuentaEfectivo,
    categoriaSueldo,
    categoriaInteresesTarjeta,
    categoriaInteresesPrestamo,
  };
}

typedef _Cat = (String nombre, String icono);

const _gastosPersonal = <_Cat>[
  ('Gasolina', 'local_gas_station'),
  ('Transporte', 'directions_bus'),
  ('Restaurantes', 'restaurant'),
  ('Supermercado', 'shopping_cart'),
  ('Casa y hogar', 'home'),
  ('Servicios básicos', 'bolt'),
  ('Internet y teléfono', 'wifi'),
  ('Mascotas', 'pets'),
  ('Vehículo', 'directions_car'),
  ('Salud', 'medical_services'),
  ('Cuidado personal', 'spa'),
  ('Pareja', 'favorite'),
  ('Entretenimiento', 'movie'),
  ('Ropa', 'checkroom'),
  ('Educación', 'school'),
  ('Comisiones bancarias', 'account_balance'),
  ('Intereses de tarjeta', 'credit_card'),
  ('Otros', 'more_horiz'),
];

const _ingresosPersonal = <_Cat>[
  ('Sueldo', 'payments'),
  ('Bonos y compensaciones', 'card_giftcard'),
  ('Otros ingresos', 'add_circle_outline'),
];

const _gastosNegocio = <_Cat>[
  ('Servicios (luz, agua, internet)', 'bolt'),
  ('Limpieza y lavandería', 'cleaning_services'),
  ('Insumos y amenities', 'inventory_2'),
  ('Mantenimiento y reparaciones', 'build'),
  ('Mobiliario y equipamiento', 'chair'),
  ('Comisiones de plataforma', 'percent'),
  ('Impuestos y permisos', 'gavel'),
  ('Intereses y seguros del préstamo', 'account_balance'),
  ('Marketing', 'campaign'),
  ('Otros', 'more_horiz'),
];

const _ingresosNegocio = <_Cat>[
  ('Reservas en plataformas', 'hotel'),
  ('Reservas directas', 'event_available'),
  ('Otros ingresos', 'add_circle_outline'),
];

/// Grupos de categorías con el primer número de id de cada uno.
final _gruposCategorias = [
  (0x1001, IdsSemilla.libroPersonal, TipoCategoria.gasto, _gastosPersonal),
  (0x1101, IdsSemilla.libroPersonal, TipoCategoria.ingreso, _ingresosPersonal),
  (0x1201, IdsSemilla.libroNegocio, TipoCategoria.gasto, _gastosNegocio),
  (0x1301, IdsSemilla.libroNegocio, TipoCategoria.ingreso, _ingresosNegocio),
];

String _idCategoria(List<_Cat> grupo, String nombre) {
  final (inicio, _, _, _) = _gruposCategorias.firstWhere((g) => identical(g.$4, grupo));
  return idSemilla(inicio + grupo.indexWhere((c) => c.$1 == nombre));
}

/// Inserta los datos iniciales de la sección 6. Es idempotente: cada fila tiene un id fijo y se
/// inserta con `INSERT OR IGNORE`, así que ejecutarla otra vez no duplica nada, no deshace lo que
/// la persona haya editado y no revive lo que haya borrado.
Future<void> sembrar(AppDatabase db, {DateTime? ahora, Fecha? hoy}) async {
  final ms = (ahora ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
  final fechaHoy = hoy ?? Fecha.hoy();

  Map<String, Expression<Object>> comunes(String id) => {
    'id': Variable(id),
    'creado_en': Variable(ms),
    'actualizado_en': Variable(ms),
    'dispositivo_id': const Variable(dispositivoSemilla),
  };

  Future<void> insertar<T extends Table, D>(TableInfo<T, D> tabla, String id, Insertable<D> fila) =>
      db
          .into(tabla)
          .insert(
            RawValuesInsertable({...fila.toColumns(true), ...comunes(id)}),
            mode: InsertMode.insertOrIgnore,
          );

  await db.transaction(() async {
    await insertar(
      db.libros,
      IdsSemilla.libroPersonal,
      const LibrosCompanion(
        nombre: Value('Personal'),
        tipo: Value(TipoLibro.personal),
        color: Value(0xFF5B9BFF),
        orden: Value(0),
      ),
    );
    await insertar(
      db.libros,
      IdsSemilla.libroNegocio,
      const LibrosCompanion(
        nombre: Value('Casa Mirador'),
        tipo: Value(TipoLibro.negocio),
        color: Value(0xFFB5542D),
        orden: Value(1),
      ),
    );

    await insertar(
      db.personas,
      IdsSemilla.personaTitular,
      const PersonasCompanion(nombre: Value('Titular'), esTitular: Value(true)),
    );
    await insertar(
      db.personas,
      IdsSemilla.personaPareja,
      const PersonasCompanion(nombre: Value('Pareja'), esTitular: Value(false)),
    );

    final perfiles = [
      ('Luna', TipoPerfil.mascota, 'Perra'),
      ('Bolita', TipoPerfil.mascota, 'Gato'),
      ('Minivan Familiar', TipoPerfil.vehiculo, null),
    ];
    for (final (i, (nombre, tipo, notas)) in perfiles.indexed) {
      await insertar(
        db.perfiles,
        idSemilla(0x0301 + i),
        PerfilesCompanion(nombre: Value(nombre), tipo: Value(tipo), notas: Value(notas)),
      );
    }

    await insertar(
      db.cuentas,
      IdsSemilla.cuentaEfectivo,
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Efectivo'),
        tipo: const Value(TipoCuenta.efectivo),
        saldoInicial: const Value(Dinero.cero),
        fechaSaldoInicial: Value(fechaHoy),
        controlaSaldo: const Value(false),
      ),
    );

    for (final (inicio, libro, tipo, categorias) in _gruposCategorias) {
      for (final (i, (nombre, icono)) in categorias.indexed) {
        await insertar(
          db.categorias,
          idSemilla(inicio + i),
          CategoriasCompanion(
            libroId: Value(libro),
            nombre: Value(nombre),
            tipo: Value(tipo),
            icono: Value(icono),
            orden: Value(i),
          ),
        );
      }
    }
  });
}
