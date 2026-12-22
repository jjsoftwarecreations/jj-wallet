// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LibrosTable extends Libros with TableInfo<$LibrosTable, Libro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibrosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoLibro, String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    check: () => soloCodigos(tipo, TipoLibro.values),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<TipoLibro>($LibrosTable.$convertertipo);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    nombre,
    tipo,
    color,
    orden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'libros';
  @override
  VerificationContext validateIntegrity(Insertable<Libro> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('orden')) {
      context.handle(_ordenMeta, orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Libro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Libro(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: $LibrosTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      ),
      color: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color'])!,
      orden: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}orden'])!,
    );
  }

  @override
  $LibrosTable createAlias(String alias) {
    return $LibrosTable(attachedDatabase, alias);
  }

  static TypeConverter<TipoLibro, String> $convertertipo = const ConvertidorCodigo(
    TipoLibro.values,
  );
}

class Libro extends DataClass implements Insertable<Libro> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String nombre;
  final TipoLibro tipo;

  /// Color ARGB para distinguir el libro en la interfaz.
  final int color;
  final int orden;
  const Libro({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.nombre,
    required this.tipo,
    required this.color,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['nombre'] = Variable<String>(nombre);
    {
      map['tipo'] = Variable<String>($LibrosTable.$convertertipo.toSql(tipo));
    }
    map['color'] = Variable<int>(color);
    map['orden'] = Variable<int>(orden);
    return map;
  }

  LibrosCompanion toCompanion(bool nullToAbsent) {
    return LibrosCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      nombre: Value(nombre),
      tipo: Value(tipo),
      color: Value(color),
      orden: Value(orden),
    );
  }

  factory Libro.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Libro(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<TipoLibro>(json['tipo']),
      color: serializer.fromJson<int>(json['color']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<TipoLibro>(tipo),
      'color': serializer.toJson<int>(color),
      'orden': serializer.toJson<int>(orden),
    };
  }

  Libro copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? nombre,
    TipoLibro? tipo,
    int? color,
    int? orden,
  }) => Libro(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    color: color ?? this.color,
    orden: orden ?? this.orden,
  );
  Libro copyWithCompanion(LibrosCompanion data) {
    return Libro(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      color: data.color.present ? data.color.value : this.color,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Libro(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('color: $color, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    nombre,
    tipo,
    color,
    orden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Libro &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.color == this.color &&
          other.orden == this.orden);
}

class LibrosCompanion extends UpdateCompanion<Libro> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> nombre;
  final Value<TipoLibro> tipo;
  final Value<int> color;
  final Value<int> orden;
  final Value<int> rowid;
  const LibrosCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.color = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibrosCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String nombre,
    required TipoLibro tipo,
    required int color,
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       nombre = Value(nombre),
       tipo = Value(tipo),
       color = Value(color);
  static Insertable<Libro> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<int>? color,
    Expression<int>? orden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (color != null) 'color': color,
      if (orden != null) 'orden': orden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibrosCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? nombre,
    Value<TipoLibro>? tipo,
    Value<int>? color,
    Value<int>? orden,
    Value<int>? rowid,
  }) {
    return LibrosCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      color: color ?? this.color,
      orden: orden ?? this.orden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>($LibrosTable.$convertertipo.toSql(tipo.value));
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibrosCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('color: $color, ')
          ..write('orden: $orden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonasTable extends Personas with TableInfo<$PersonasTable, Persona> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _esTitularMeta = const VerificationMeta('esTitular');
  @override
  late final GeneratedColumn<bool> esTitular = GeneratedColumn<bool>(
    'es_titular',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("es_titular" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    nombre,
    esTitular,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personas';
  @override
  VerificationContext validateIntegrity(Insertable<Persona> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('es_titular')) {
      context.handle(
        _esTitularMeta,
        esTitular.isAcceptableOrUnknown(data['es_titular']!, _esTitularMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Persona map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Persona(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      esTitular: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_titular'],
      )!,
    );
  }

  @override
  $PersonasTable createAlias(String alias) {
    return $PersonasTable(attachedDatabase, alias);
  }
}

class Persona extends DataClass implements Insertable<Persona> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String nombre;
  final bool esTitular;
  const Persona({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.nombre,
    required this.esTitular,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['nombre'] = Variable<String>(nombre);
    map['es_titular'] = Variable<bool>(esTitular);
    return map;
  }

  PersonasCompanion toCompanion(bool nullToAbsent) {
    return PersonasCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      nombre: Value(nombre),
      esTitular: Value(esTitular),
    );
  }

  factory Persona.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Persona(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      esTitular: serializer.fromJson<bool>(json['esTitular']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'nombre': serializer.toJson<String>(nombre),
      'esTitular': serializer.toJson<bool>(esTitular),
    };
  }

  Persona copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? nombre,
    bool? esTitular,
  }) => Persona(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    nombre: nombre ?? this.nombre,
    esTitular: esTitular ?? this.esTitular,
  );
  Persona copyWithCompanion(PersonasCompanion data) {
    return Persona(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      esTitular: data.esTitular.present ? data.esTitular.value : this.esTitular,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Persona(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('esTitular: $esTitular')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, creadoEn, actualizadoEn, eliminadoEn, dispositivoId, nombre, esTitular);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Persona &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.nombre == this.nombre &&
          other.esTitular == this.esTitular);
}

class PersonasCompanion extends UpdateCompanion<Persona> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> nombre;
  final Value<bool> esTitular;
  final Value<int> rowid;
  const PersonasCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.esTitular = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonasCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String nombre,
    this.esTitular = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       nombre = Value(nombre);
  static Insertable<Persona> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? nombre,
    Expression<bool>? esTitular,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (nombre != null) 'nombre': nombre,
      if (esTitular != null) 'es_titular': esTitular,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonasCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? nombre,
    Value<bool>? esTitular,
    Value<int>? rowid,
  }) {
    return PersonasCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      nombre: nombre ?? this.nombre,
      esTitular: esTitular ?? this.esTitular,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (esTitular.present) {
      map['es_titular'] = Variable<bool>(esTitular.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonasCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('esTitular: $esTitular, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CuentasTable extends Cuentas with TableInfo<$CuentasTable, Cuenta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CuentasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _libroIdMeta = const VerificationMeta('libroId');
  @override
  late final GeneratedColumn<String> libroId = GeneratedColumn<String>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES libros (id)'),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoCuenta, String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    check: () => soloCodigos(tipo, TipoCuenta.values),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<TipoCuenta>($CuentasTable.$convertertipo);
  static const VerificationMeta _institucionMeta = const VerificationMeta('institucion');
  @override
  late final GeneratedColumn<String> institucion = GeneratedColumn<String>(
    'institucion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> saldoInicial = GeneratedColumn<int>(
    'saldo_inicial',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  ).withConverter<Dinero>($CuentasTable.$convertersaldoInicial);
  @override
  late final GeneratedColumnWithTypeConverter<Fecha, String> fechaSaldoInicial =
      GeneratedColumn<String>(
        'fecha_saldo_inicial',
        aliasedName,
        false,
        check: () => formatoFecha(fechaSaldoInicial),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Fecha>($CuentasTable.$converterfechaSaldoInicial);
  static const VerificationMeta _controlaSaldoMeta = const VerificationMeta('controlaSaldo');
  @override
  late final GeneratedColumn<bool> controlaSaldo = GeneratedColumn<bool>(
    'controla_saldo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("controla_saldo" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _diaCorteMeta = const VerificationMeta('diaCorte');
  @override
  late final GeneratedColumn<int> diaCorte = GeneratedColumn<int>(
    'dia_corte',
    aliasedName,
    true,
    check: () => ComparableExpr(diaCorte).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diaPagoMeta = const VerificationMeta('diaPago');
  @override
  late final GeneratedColumn<int> diaPago = GeneratedColumn<int>(
    'dia_pago',
    aliasedName,
    true,
    check: () => ComparableExpr(diaPago).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activaMeta = const VerificationMeta('activa');
  @override
  late final GeneratedColumn<bool> activa = GeneratedColumn<bool>(
    'activa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("activa" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    nombre,
    tipo,
    institucion,
    saldoInicial,
    fechaSaldoInicial,
    controlaSaldo,
    diaCorte,
    diaPago,
    activa,
    orden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cuentas';
  @override
  VerificationContext validateIntegrity(Insertable<Cuenta> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('libro_id')) {
      context.handle(_libroIdMeta, libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta));
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('institucion')) {
      context.handle(
        _institucionMeta,
        institucion.isAcceptableOrUnknown(data['institucion']!, _institucionMeta),
      );
    }
    if (data.containsKey('controla_saldo')) {
      context.handle(
        _controlaSaldoMeta,
        controlaSaldo.isAcceptableOrUnknown(data['controla_saldo']!, _controlaSaldoMeta),
      );
    }
    if (data.containsKey('dia_corte')) {
      context.handle(
        _diaCorteMeta,
        diaCorte.isAcceptableOrUnknown(data['dia_corte']!, _diaCorteMeta),
      );
    }
    if (data.containsKey('dia_pago')) {
      context.handle(_diaPagoMeta, diaPago.isAcceptableOrUnknown(data['dia_pago']!, _diaPagoMeta));
    }
    if (data.containsKey('activa')) {
      context.handle(_activaMeta, activa.isAcceptableOrUnknown(data['activa']!, _activaMeta));
    }
    if (data.containsKey('orden')) {
      context.handle(_ordenMeta, orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cuenta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cuenta(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libro_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: $CuentasTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      ),
      institucion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institucion'],
      ),
      saldoInicial: $CuentasTable.$convertersaldoInicial.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}saldo_inicial'],
        )!,
      ),
      fechaSaldoInicial: $CuentasTable.$converterfechaSaldoInicial.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fecha_saldo_inicial'],
        )!,
      ),
      controlaSaldo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}controla_saldo'],
      )!,
      diaCorte: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_corte'],
      ),
      diaPago: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_pago'],
      ),
      activa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activa'],
      )!,
      orden: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}orden'])!,
    );
  }

  @override
  $CuentasTable createAlias(String alias) {
    return $CuentasTable(attachedDatabase, alias);
  }

  static TypeConverter<TipoCuenta, String> $convertertipo = const ConvertidorCodigo(
    TipoCuenta.values,
  );
  static TypeConverter<Dinero, int> $convertersaldoInicial = const ConvertidorDinero();
  static TypeConverter<Fecha, String> $converterfechaSaldoInicial = const ConvertidorFecha();
}

class Cuenta extends DataClass implements Insertable<Cuenta> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String libroId;
  final String nombre;
  final TipoCuenta tipo;
  final String? institucion;
  final Dinero saldoInicial;
  final Fecha fechaSaldoInicial;

  /// `false` en «Efectivo»: sus gastos se registran, pero no se muestra saldo (5.2).
  final bool controlaSaldo;
  final int? diaCorte;
  final int? diaPago;
  final bool activa;
  final int orden;
  const Cuenta({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.libroId,
    required this.nombre,
    required this.tipo,
    this.institucion,
    required this.saldoInicial,
    required this.fechaSaldoInicial,
    required this.controlaSaldo,
    this.diaCorte,
    this.diaPago,
    required this.activa,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['libro_id'] = Variable<String>(libroId);
    map['nombre'] = Variable<String>(nombre);
    {
      map['tipo'] = Variable<String>($CuentasTable.$convertertipo.toSql(tipo));
    }
    if (!nullToAbsent || institucion != null) {
      map['institucion'] = Variable<String>(institucion);
    }
    {
      map['saldo_inicial'] = Variable<int>(
        $CuentasTable.$convertersaldoInicial.toSql(saldoInicial),
      );
    }
    {
      map['fecha_saldo_inicial'] = Variable<String>(
        $CuentasTable.$converterfechaSaldoInicial.toSql(fechaSaldoInicial),
      );
    }
    map['controla_saldo'] = Variable<bool>(controlaSaldo);
    if (!nullToAbsent || diaCorte != null) {
      map['dia_corte'] = Variable<int>(diaCorte);
    }
    if (!nullToAbsent || diaPago != null) {
      map['dia_pago'] = Variable<int>(diaPago);
    }
    map['activa'] = Variable<bool>(activa);
    map['orden'] = Variable<int>(orden);
    return map;
  }

  CuentasCompanion toCompanion(bool nullToAbsent) {
    return CuentasCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      libroId: Value(libroId),
      nombre: Value(nombre),
      tipo: Value(tipo),
      institucion: institucion == null && nullToAbsent ? const Value.absent() : Value(institucion),
      saldoInicial: Value(saldoInicial),
      fechaSaldoInicial: Value(fechaSaldoInicial),
      controlaSaldo: Value(controlaSaldo),
      diaCorte: diaCorte == null && nullToAbsent ? const Value.absent() : Value(diaCorte),
      diaPago: diaPago == null && nullToAbsent ? const Value.absent() : Value(diaPago),
      activa: Value(activa),
      orden: Value(orden),
    );
  }

  factory Cuenta.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cuenta(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      libroId: serializer.fromJson<String>(json['libroId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<TipoCuenta>(json['tipo']),
      institucion: serializer.fromJson<String?>(json['institucion']),
      saldoInicial: serializer.fromJson<Dinero>(json['saldoInicial']),
      fechaSaldoInicial: serializer.fromJson<Fecha>(json['fechaSaldoInicial']),
      controlaSaldo: serializer.fromJson<bool>(json['controlaSaldo']),
      diaCorte: serializer.fromJson<int?>(json['diaCorte']),
      diaPago: serializer.fromJson<int?>(json['diaPago']),
      activa: serializer.fromJson<bool>(json['activa']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'libroId': serializer.toJson<String>(libroId),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<TipoCuenta>(tipo),
      'institucion': serializer.toJson<String?>(institucion),
      'saldoInicial': serializer.toJson<Dinero>(saldoInicial),
      'fechaSaldoInicial': serializer.toJson<Fecha>(fechaSaldoInicial),
      'controlaSaldo': serializer.toJson<bool>(controlaSaldo),
      'diaCorte': serializer.toJson<int?>(diaCorte),
      'diaPago': serializer.toJson<int?>(diaPago),
      'activa': serializer.toJson<bool>(activa),
      'orden': serializer.toJson<int>(orden),
    };
  }

  Cuenta copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? libroId,
    String? nombre,
    TipoCuenta? tipo,
    Value<String?> institucion = const Value.absent(),
    Dinero? saldoInicial,
    Fecha? fechaSaldoInicial,
    bool? controlaSaldo,
    Value<int?> diaCorte = const Value.absent(),
    Value<int?> diaPago = const Value.absent(),
    bool? activa,
    int? orden,
  }) => Cuenta(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    libroId: libroId ?? this.libroId,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    institucion: institucion.present ? institucion.value : this.institucion,
    saldoInicial: saldoInicial ?? this.saldoInicial,
    fechaSaldoInicial: fechaSaldoInicial ?? this.fechaSaldoInicial,
    controlaSaldo: controlaSaldo ?? this.controlaSaldo,
    diaCorte: diaCorte.present ? diaCorte.value : this.diaCorte,
    diaPago: diaPago.present ? diaPago.value : this.diaPago,
    activa: activa ?? this.activa,
    orden: orden ?? this.orden,
  );
  Cuenta copyWithCompanion(CuentasCompanion data) {
    return Cuenta(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      institucion: data.institucion.present ? data.institucion.value : this.institucion,
      saldoInicial: data.saldoInicial.present ? data.saldoInicial.value : this.saldoInicial,
      fechaSaldoInicial: data.fechaSaldoInicial.present
          ? data.fechaSaldoInicial.value
          : this.fechaSaldoInicial,
      controlaSaldo: data.controlaSaldo.present ? data.controlaSaldo.value : this.controlaSaldo,
      diaCorte: data.diaCorte.present ? data.diaCorte.value : this.diaCorte,
      diaPago: data.diaPago.present ? data.diaPago.value : this.diaPago,
      activa: data.activa.present ? data.activa.value : this.activa,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cuenta(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('institucion: $institucion, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('fechaSaldoInicial: $fechaSaldoInicial, ')
          ..write('controlaSaldo: $controlaSaldo, ')
          ..write('diaCorte: $diaCorte, ')
          ..write('diaPago: $diaPago, ')
          ..write('activa: $activa, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    nombre,
    tipo,
    institucion,
    saldoInicial,
    fechaSaldoInicial,
    controlaSaldo,
    diaCorte,
    diaPago,
    activa,
    orden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cuenta &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.libroId == this.libroId &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.institucion == this.institucion &&
          other.saldoInicial == this.saldoInicial &&
          other.fechaSaldoInicial == this.fechaSaldoInicial &&
          other.controlaSaldo == this.controlaSaldo &&
          other.diaCorte == this.diaCorte &&
          other.diaPago == this.diaPago &&
          other.activa == this.activa &&
          other.orden == this.orden);
}

class CuentasCompanion extends UpdateCompanion<Cuenta> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> libroId;
  final Value<String> nombre;
  final Value<TipoCuenta> tipo;
  final Value<String?> institucion;
  final Value<Dinero> saldoInicial;
  final Value<Fecha> fechaSaldoInicial;
  final Value<bool> controlaSaldo;
  final Value<int?> diaCorte;
  final Value<int?> diaPago;
  final Value<bool> activa;
  final Value<int> orden;
  final Value<int> rowid;
  const CuentasCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.libroId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.institucion = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    this.fechaSaldoInicial = const Value.absent(),
    this.controlaSaldo = const Value.absent(),
    this.diaCorte = const Value.absent(),
    this.diaPago = const Value.absent(),
    this.activa = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CuentasCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String libroId,
    required String nombre,
    required TipoCuenta tipo,
    this.institucion = const Value.absent(),
    this.saldoInicial = const Value.absent(),
    required Fecha fechaSaldoInicial,
    this.controlaSaldo = const Value.absent(),
    this.diaCorte = const Value.absent(),
    this.diaPago = const Value.absent(),
    this.activa = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       libroId = Value(libroId),
       nombre = Value(nombre),
       tipo = Value(tipo),
       fechaSaldoInicial = Value(fechaSaldoInicial);
  static Insertable<Cuenta> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? libroId,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<String>? institucion,
    Expression<int>? saldoInicial,
    Expression<String>? fechaSaldoInicial,
    Expression<bool>? controlaSaldo,
    Expression<int>? diaCorte,
    Expression<int>? diaPago,
    Expression<bool>? activa,
    Expression<int>? orden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (libroId != null) 'libro_id': libroId,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (institucion != null) 'institucion': institucion,
      if (saldoInicial != null) 'saldo_inicial': saldoInicial,
      if (fechaSaldoInicial != null) 'fecha_saldo_inicial': fechaSaldoInicial,
      if (controlaSaldo != null) 'controla_saldo': controlaSaldo,
      if (diaCorte != null) 'dia_corte': diaCorte,
      if (diaPago != null) 'dia_pago': diaPago,
      if (activa != null) 'activa': activa,
      if (orden != null) 'orden': orden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CuentasCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? libroId,
    Value<String>? nombre,
    Value<TipoCuenta>? tipo,
    Value<String?>? institucion,
    Value<Dinero>? saldoInicial,
    Value<Fecha>? fechaSaldoInicial,
    Value<bool>? controlaSaldo,
    Value<int?>? diaCorte,
    Value<int?>? diaPago,
    Value<bool>? activa,
    Value<int>? orden,
    Value<int>? rowid,
  }) {
    return CuentasCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      libroId: libroId ?? this.libroId,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      institucion: institucion ?? this.institucion,
      saldoInicial: saldoInicial ?? this.saldoInicial,
      fechaSaldoInicial: fechaSaldoInicial ?? this.fechaSaldoInicial,
      controlaSaldo: controlaSaldo ?? this.controlaSaldo,
      diaCorte: diaCorte ?? this.diaCorte,
      diaPago: diaPago ?? this.diaPago,
      activa: activa ?? this.activa,
      orden: orden ?? this.orden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (libroId.present) {
      map['libro_id'] = Variable<String>(libroId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>($CuentasTable.$convertertipo.toSql(tipo.value));
    }
    if (institucion.present) {
      map['institucion'] = Variable<String>(institucion.value);
    }
    if (saldoInicial.present) {
      map['saldo_inicial'] = Variable<int>(
        $CuentasTable.$convertersaldoInicial.toSql(saldoInicial.value),
      );
    }
    if (fechaSaldoInicial.present) {
      map['fecha_saldo_inicial'] = Variable<String>(
        $CuentasTable.$converterfechaSaldoInicial.toSql(fechaSaldoInicial.value),
      );
    }
    if (controlaSaldo.present) {
      map['controla_saldo'] = Variable<bool>(controlaSaldo.value);
    }
    if (diaCorte.present) {
      map['dia_corte'] = Variable<int>(diaCorte.value);
    }
    if (diaPago.present) {
      map['dia_pago'] = Variable<int>(diaPago.value);
    }
    if (activa.present) {
      map['activa'] = Variable<bool>(activa.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CuentasCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('institucion: $institucion, ')
          ..write('saldoInicial: $saldoInicial, ')
          ..write('fechaSaldoInicial: $fechaSaldoInicial, ')
          ..write('controlaSaldo: $controlaSaldo, ')
          ..write('diaCorte: $diaCorte, ')
          ..write('diaPago: $diaPago, ')
          ..write('activa: $activa, ')
          ..write('orden: $orden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _libroIdMeta = const VerificationMeta('libroId');
  @override
  late final GeneratedColumn<String> libroId = GeneratedColumn<String>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES libros (id)'),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoCategoria, String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    check: () => soloCodigos(tipo, TipoCategoria.values),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<TipoCategoria>($CategoriasTable.$convertertipo);
  static const VerificationMeta _iconoMeta = const VerificationMeta('icono');
  @override
  late final GeneratedColumn<String> icono = GeneratedColumn<String>(
    'icono',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activaMeta = const VerificationMeta('activa');
  @override
  late final GeneratedColumn<bool> activa = GeneratedColumn<bool>(
    'activa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("activa" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    nombre,
    tipo,
    icono,
    color,
    activa,
    orden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categorias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('libro_id')) {
      context.handle(_libroIdMeta, libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta));
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('icono')) {
      context.handle(_iconoMeta, icono.isAcceptableOrUnknown(data['icono']!, _iconoMeta));
    }
    if (data.containsKey('color')) {
      context.handle(_colorMeta, color.isAcceptableOrUnknown(data['color']!, _colorMeta));
    }
    if (data.containsKey('activa')) {
      context.handle(_activaMeta, activa.isAcceptableOrUnknown(data['activa']!, _activaMeta));
    }
    if (data.containsKey('orden')) {
      context.handle(_ordenMeta, orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libro_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: $CategoriasTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      ),
      icono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icono'],
      ),
      color: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}color']),
      activa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activa'],
      )!,
      orden: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}orden'])!,
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }

  static TypeConverter<TipoCategoria, String> $convertertipo = const ConvertidorCodigo(
    TipoCategoria.values,
  );
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String libroId;
  final String nombre;
  final TipoCategoria tipo;

  /// Nombre de un ícono de Material (por ejemplo, `local_gas_station`).
  final String? icono;
  final int? color;
  final bool activa;
  final int orden;
  const Categoria({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.libroId,
    required this.nombre,
    required this.tipo,
    this.icono,
    this.color,
    required this.activa,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['libro_id'] = Variable<String>(libroId);
    map['nombre'] = Variable<String>(nombre);
    {
      map['tipo'] = Variable<String>($CategoriasTable.$convertertipo.toSql(tipo));
    }
    if (!nullToAbsent || icono != null) {
      map['icono'] = Variable<String>(icono);
    }
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<int>(color);
    }
    map['activa'] = Variable<bool>(activa);
    map['orden'] = Variable<int>(orden);
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      libroId: Value(libroId),
      nombre: Value(nombre),
      tipo: Value(tipo),
      icono: icono == null && nullToAbsent ? const Value.absent() : Value(icono),
      color: color == null && nullToAbsent ? const Value.absent() : Value(color),
      activa: Value(activa),
      orden: Value(orden),
    );
  }

  factory Categoria.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      libroId: serializer.fromJson<String>(json['libroId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<TipoCategoria>(json['tipo']),
      icono: serializer.fromJson<String?>(json['icono']),
      color: serializer.fromJson<int?>(json['color']),
      activa: serializer.fromJson<bool>(json['activa']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'libroId': serializer.toJson<String>(libroId),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<TipoCategoria>(tipo),
      'icono': serializer.toJson<String?>(icono),
      'color': serializer.toJson<int?>(color),
      'activa': serializer.toJson<bool>(activa),
      'orden': serializer.toJson<int>(orden),
    };
  }

  Categoria copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? libroId,
    String? nombre,
    TipoCategoria? tipo,
    Value<String?> icono = const Value.absent(),
    Value<int?> color = const Value.absent(),
    bool? activa,
    int? orden,
  }) => Categoria(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    libroId: libroId ?? this.libroId,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    icono: icono.present ? icono.value : this.icono,
    color: color.present ? color.value : this.color,
    activa: activa ?? this.activa,
    orden: orden ?? this.orden,
  );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      icono: data.icono.present ? data.icono.value : this.icono,
      color: data.color.present ? data.color.value : this.color,
      activa: data.activa.present ? data.activa.value : this.activa,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('icono: $icono, ')
          ..write('color: $color, ')
          ..write('activa: $activa, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    nombre,
    tipo,
    icono,
    color,
    activa,
    orden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.libroId == this.libroId &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.icono == this.icono &&
          other.color == this.color &&
          other.activa == this.activa &&
          other.orden == this.orden);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> libroId;
  final Value<String> nombre;
  final Value<TipoCategoria> tipo;
  final Value<String?> icono;
  final Value<int?> color;
  final Value<bool> activa;
  final Value<int> orden;
  final Value<int> rowid;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.libroId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.icono = const Value.absent(),
    this.color = const Value.absent(),
    this.activa = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriasCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String libroId,
    required String nombre,
    required TipoCategoria tipo,
    this.icono = const Value.absent(),
    this.color = const Value.absent(),
    this.activa = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       libroId = Value(libroId),
       nombre = Value(nombre),
       tipo = Value(tipo);
  static Insertable<Categoria> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? libroId,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<String>? icono,
    Expression<int>? color,
    Expression<bool>? activa,
    Expression<int>? orden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (libroId != null) 'libro_id': libroId,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (icono != null) 'icono': icono,
      if (color != null) 'color': color,
      if (activa != null) 'activa': activa,
      if (orden != null) 'orden': orden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriasCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? libroId,
    Value<String>? nombre,
    Value<TipoCategoria>? tipo,
    Value<String?>? icono,
    Value<int?>? color,
    Value<bool>? activa,
    Value<int>? orden,
    Value<int>? rowid,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      libroId: libroId ?? this.libroId,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      icono: icono ?? this.icono,
      color: color ?? this.color,
      activa: activa ?? this.activa,
      orden: orden ?? this.orden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (libroId.present) {
      map['libro_id'] = Variable<String>(libroId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>($CategoriasTable.$convertertipo.toSql(tipo.value));
    }
    if (icono.present) {
      map['icono'] = Variable<String>(icono.value);
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (activa.present) {
      map['activa'] = Variable<bool>(activa.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('icono: $icono, ')
          ..write('color: $color, ')
          ..write('activa: $activa, ')
          ..write('orden: $orden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PerfilesTable extends Perfiles with TableInfo<$PerfilesTable, Perfil> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoPerfil, String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    check: () => soloCodigos(tipo, TipoPerfil.values),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<TipoPerfil>($PerfilesTable.$convertertipo);
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("activo" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    nombre,
    tipo,
    notas,
    activo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perfiles';
  @override
  VerificationContext validateIntegrity(Insertable<Perfil> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('notas')) {
      context.handle(_notasMeta, notas.isAcceptableOrUnknown(data['notas']!, _notasMeta));
    }
    if (data.containsKey('activo')) {
      context.handle(_activoMeta, activo.isAcceptableOrUnknown(data['activo']!, _activoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Perfil map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Perfil(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: $PerfilesTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
    );
  }

  @override
  $PerfilesTable createAlias(String alias) {
    return $PerfilesTable(attachedDatabase, alias);
  }

  static TypeConverter<TipoPerfil, String> $convertertipo = const ConvertidorCodigo(
    TipoPerfil.values,
  );
}

class Perfil extends DataClass implements Insertable<Perfil> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String nombre;
  final TipoPerfil tipo;
  final String? notas;
  final bool activo;
  const Perfil({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.nombre,
    required this.tipo,
    this.notas,
    required this.activo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['nombre'] = Variable<String>(nombre);
    {
      map['tipo'] = Variable<String>($PerfilesTable.$convertertipo.toSql(tipo));
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    map['activo'] = Variable<bool>(activo);
    return map;
  }

  PerfilesCompanion toCompanion(bool nullToAbsent) {
    return PerfilesCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      nombre: Value(nombre),
      tipo: Value(tipo),
      notas: notas == null && nullToAbsent ? const Value.absent() : Value(notas),
      activo: Value(activo),
    );
  }

  factory Perfil.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Perfil(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<TipoPerfil>(json['tipo']),
      notas: serializer.fromJson<String?>(json['notas']),
      activo: serializer.fromJson<bool>(json['activo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<TipoPerfil>(tipo),
      'notas': serializer.toJson<String?>(notas),
      'activo': serializer.toJson<bool>(activo),
    };
  }

  Perfil copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? nombre,
    TipoPerfil? tipo,
    Value<String?> notas = const Value.absent(),
    bool? activo,
  }) => Perfil(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    notas: notas.present ? notas.value : this.notas,
    activo: activo ?? this.activo,
  );
  Perfil copyWithCompanion(PerfilesCompanion data) {
    return Perfil(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      notas: data.notas.present ? data.notas.value : this.notas,
      activo: data.activo.present ? data.activo.value : this.activo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Perfil(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('notas: $notas, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    nombre,
    tipo,
    notas,
    activo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Perfil &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.notas == this.notas &&
          other.activo == this.activo);
}

class PerfilesCompanion extends UpdateCompanion<Perfil> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> nombre;
  final Value<TipoPerfil> tipo;
  final Value<String?> notas;
  final Value<bool> activo;
  final Value<int> rowid;
  const PerfilesCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.notas = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PerfilesCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String nombre,
    required TipoPerfil tipo,
    this.notas = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       nombre = Value(nombre),
       tipo = Value(tipo);
  static Insertable<Perfil> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<String>? notas,
    Expression<bool>? activo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (notas != null) 'notas': notas,
      if (activo != null) 'activo': activo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PerfilesCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? nombre,
    Value<TipoPerfil>? tipo,
    Value<String?>? notas,
    Value<bool>? activo,
    Value<int>? rowid,
  }) {
    return PerfilesCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      notas: notas ?? this.notas,
      activo: activo ?? this.activo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>($PerfilesTable.$convertertipo.toSql(tipo.value));
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfilesCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('notas: $notas, ')
          ..write('activo: $activo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrestamosTable extends Prestamos with TableInfo<$PrestamosTable, Prestamo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrestamosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _libroIdMeta = const VerificationMeta('libroId');
  @override
  late final GeneratedColumn<String> libroId = GeneratedColumn<String>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES libros (id)'),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entidadMeta = const VerificationMeta('entidad');
  @override
  late final GeneratedColumn<String> entidad = GeneratedColumn<String>(
    'entidad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    check: () => ComparableExpr(monto).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($PrestamosTable.$convertermonto);
  @override
  late final GeneratedColumnWithTypeConverter<Tasa, int> tasaAnualPpm = GeneratedColumn<int>(
    'tasa_anual_ppm',
    aliasedName,
    false,
    check: () => ComparableExpr(tasaAnualPpm).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Tasa>($PrestamosTable.$convertertasaAnualPpm);
  static const VerificationMeta _plazoMesesMeta = const VerificationMeta('plazoMeses');
  @override
  late final GeneratedColumn<int> plazoMeses = GeneratedColumn<int>(
    'plazo_meses',
    aliasedName,
    false,
    check: () => ComparableExpr(plazoMeses).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Fecha, String> fechaDesembolso =
      GeneratedColumn<String>(
        'fecha_desembolso',
        aliasedName,
        false,
        check: () => formatoFecha(fechaDesembolso),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Fecha>($PrestamosTable.$converterfechaDesembolso);
  @override
  late final GeneratedColumnWithTypeConverter<Fecha, String> fechaPrimeraCuota =
      GeneratedColumn<String>(
        'fecha_primera_cuota',
        aliasedName,
        false,
        check: () => formatoFecha(fechaPrimeraCuota),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Fecha>($PrestamosTable.$converterfechaPrimeraCuota);
  @override
  late final GeneratedColumnWithTypeConverter<ConvencionInteres, String> convencion =
      GeneratedColumn<String>(
        'convencion',
        aliasedName,
        false,
        check: () => soloCodigos(convencion, ConvencionInteres.values),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ConvencionInteres>($PrestamosTable.$converterconvencion);
  @override
  late final GeneratedColumnWithTypeConverter<FuenteTabla, String> fuenteTabla =
      GeneratedColumn<String>(
        'fuente_tabla',
        aliasedName,
        false,
        check: () => soloCodigos(fuenteTabla, FuenteTabla.values),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FuenteTabla>($PrestamosTable.$converterfuenteTabla);
  static const VerificationMeta _cuentaPagoIdMeta = const VerificationMeta('cuentaPagoId');
  @override
  late final GeneratedColumn<String> cuentaPagoId = GeneratedColumn<String>(
    'cuenta_pago_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuentas (id)'),
  );
  static const VerificationMeta _cuentaDebitoIdMeta = const VerificationMeta('cuentaDebitoId');
  @override
  late final GeneratedColumn<String> cuentaDebitoId = GeneratedColumn<String>(
    'cuenta_debito_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuentas (id)'),
  );
  static const VerificationMeta _diaDebitoMeta = const VerificationMeta('diaDebito');
  @override
  late final GeneratedColumn<int> diaDebito = GeneratedColumn<int>(
    'dia_debito',
    aliasedName,
    true,
    check: () => ComparableExpr(diaDebito).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    nombre,
    entidad,
    monto,
    tasaAnualPpm,
    plazoMeses,
    fechaDesembolso,
    fechaPrimeraCuota,
    convencion,
    fuenteTabla,
    cuentaPagoId,
    cuentaDebitoId,
    diaDebito,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prestamos';
  @override
  VerificationContext validateIntegrity(Insertable<Prestamo> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('libro_id')) {
      context.handle(_libroIdMeta, libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta));
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('entidad')) {
      context.handle(_entidadMeta, entidad.isAcceptableOrUnknown(data['entidad']!, _entidadMeta));
    } else if (isInserting) {
      context.missing(_entidadMeta);
    }
    if (data.containsKey('plazo_meses')) {
      context.handle(
        _plazoMesesMeta,
        plazoMeses.isAcceptableOrUnknown(data['plazo_meses']!, _plazoMesesMeta),
      );
    } else if (isInserting) {
      context.missing(_plazoMesesMeta);
    }
    if (data.containsKey('cuenta_pago_id')) {
      context.handle(
        _cuentaPagoIdMeta,
        cuentaPagoId.isAcceptableOrUnknown(data['cuenta_pago_id']!, _cuentaPagoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cuentaPagoIdMeta);
    }
    if (data.containsKey('cuenta_debito_id')) {
      context.handle(
        _cuentaDebitoIdMeta,
        cuentaDebitoId.isAcceptableOrUnknown(data['cuenta_debito_id']!, _cuentaDebitoIdMeta),
      );
    }
    if (data.containsKey('dia_debito')) {
      context.handle(
        _diaDebitoMeta,
        diaDebito.isAcceptableOrUnknown(data['dia_debito']!, _diaDebitoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Prestamo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Prestamo(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libro_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      entidad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entidad'],
      )!,
      monto: $PrestamosTable.$convertermonto.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}monto'])!,
      ),
      tasaAnualPpm: $PrestamosTable.$convertertasaAnualPpm.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}tasa_anual_ppm'],
        )!,
      ),
      plazoMeses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plazo_meses'],
      )!,
      fechaDesembolso: $PrestamosTable.$converterfechaDesembolso.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fecha_desembolso'],
        )!,
      ),
      fechaPrimeraCuota: $PrestamosTable.$converterfechaPrimeraCuota.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fecha_primera_cuota'],
        )!,
      ),
      convencion: $PrestamosTable.$converterconvencion.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}convencion'],
        )!,
      ),
      fuenteTabla: $PrestamosTable.$converterfuenteTabla.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fuente_tabla'],
        )!,
      ),
      cuentaPagoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_pago_id'],
      )!,
      cuentaDebitoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_debito_id'],
      ),
      diaDebito: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_debito'],
      ),
    );
  }

  @override
  $PrestamosTable createAlias(String alias) {
    return $PrestamosTable(attachedDatabase, alias);
  }

  static TypeConverter<Dinero, int> $convertermonto = const ConvertidorDinero();
  static TypeConverter<Tasa, int> $convertertasaAnualPpm = const ConvertidorTasa();
  static TypeConverter<Fecha, String> $converterfechaDesembolso = const ConvertidorFecha();
  static TypeConverter<Fecha, String> $converterfechaPrimeraCuota = const ConvertidorFecha();
  static TypeConverter<ConvencionInteres, String> $converterconvencion = const ConvertidorCodigo(
    ConvencionInteres.values,
  );
  static TypeConverter<FuenteTabla, String> $converterfuenteTabla = const ConvertidorCodigo(
    FuenteTabla.values,
  );
}

class Prestamo extends DataClass implements Insertable<Prestamo> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String libroId;
  final String nombre;
  final String entidad;
  final Dinero monto;
  final Tasa tasaAnualPpm;
  final int plazoMeses;
  final Fecha fechaDesembolso;
  final Fecha fechaPrimeraCuota;
  final ConvencionInteres convencion;
  final FuenteTabla fuenteTabla;
  final String cuentaPagoId;

  /// Cuenta personal de la que el banco debita la cuota (Hito 19, esquema v2). Con ella, pagar una
  /// cuota registra también el aporte del titular a [cuentaPagoId]. `null`: sale de [cuentaPagoId].
  final String? cuentaDebitoId;

  /// Fecha tope: día del mes en que se debita la cuota (Hito 19, esquema v2). `null`: el día de
  /// vencimiento de cada cuota en la tabla.
  final int? diaDebito;
  const Prestamo({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.libroId,
    required this.nombre,
    required this.entidad,
    required this.monto,
    required this.tasaAnualPpm,
    required this.plazoMeses,
    required this.fechaDesembolso,
    required this.fechaPrimeraCuota,
    required this.convencion,
    required this.fuenteTabla,
    required this.cuentaPagoId,
    this.cuentaDebitoId,
    this.diaDebito,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['libro_id'] = Variable<String>(libroId);
    map['nombre'] = Variable<String>(nombre);
    map['entidad'] = Variable<String>(entidad);
    {
      map['monto'] = Variable<int>($PrestamosTable.$convertermonto.toSql(monto));
    }
    {
      map['tasa_anual_ppm'] = Variable<int>(
        $PrestamosTable.$convertertasaAnualPpm.toSql(tasaAnualPpm),
      );
    }
    map['plazo_meses'] = Variable<int>(plazoMeses);
    {
      map['fecha_desembolso'] = Variable<String>(
        $PrestamosTable.$converterfechaDesembolso.toSql(fechaDesembolso),
      );
    }
    {
      map['fecha_primera_cuota'] = Variable<String>(
        $PrestamosTable.$converterfechaPrimeraCuota.toSql(fechaPrimeraCuota),
      );
    }
    {
      map['convencion'] = Variable<String>($PrestamosTable.$converterconvencion.toSql(convencion));
    }
    {
      map['fuente_tabla'] = Variable<String>(
        $PrestamosTable.$converterfuenteTabla.toSql(fuenteTabla),
      );
    }
    map['cuenta_pago_id'] = Variable<String>(cuentaPagoId);
    if (!nullToAbsent || cuentaDebitoId != null) {
      map['cuenta_debito_id'] = Variable<String>(cuentaDebitoId);
    }
    if (!nullToAbsent || diaDebito != null) {
      map['dia_debito'] = Variable<int>(diaDebito);
    }
    return map;
  }

  PrestamosCompanion toCompanion(bool nullToAbsent) {
    return PrestamosCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      libroId: Value(libroId),
      nombre: Value(nombre),
      entidad: Value(entidad),
      monto: Value(monto),
      tasaAnualPpm: Value(tasaAnualPpm),
      plazoMeses: Value(plazoMeses),
      fechaDesembolso: Value(fechaDesembolso),
      fechaPrimeraCuota: Value(fechaPrimeraCuota),
      convencion: Value(convencion),
      fuenteTabla: Value(fuenteTabla),
      cuentaPagoId: Value(cuentaPagoId),
      cuentaDebitoId: cuentaDebitoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaDebitoId),
      diaDebito: diaDebito == null && nullToAbsent ? const Value.absent() : Value(diaDebito),
    );
  }

  factory Prestamo.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Prestamo(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      libroId: serializer.fromJson<String>(json['libroId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      entidad: serializer.fromJson<String>(json['entidad']),
      monto: serializer.fromJson<Dinero>(json['monto']),
      tasaAnualPpm: serializer.fromJson<Tasa>(json['tasaAnualPpm']),
      plazoMeses: serializer.fromJson<int>(json['plazoMeses']),
      fechaDesembolso: serializer.fromJson<Fecha>(json['fechaDesembolso']),
      fechaPrimeraCuota: serializer.fromJson<Fecha>(json['fechaPrimeraCuota']),
      convencion: serializer.fromJson<ConvencionInteres>(json['convencion']),
      fuenteTabla: serializer.fromJson<FuenteTabla>(json['fuenteTabla']),
      cuentaPagoId: serializer.fromJson<String>(json['cuentaPagoId']),
      cuentaDebitoId: serializer.fromJson<String?>(json['cuentaDebitoId']),
      diaDebito: serializer.fromJson<int?>(json['diaDebito']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'libroId': serializer.toJson<String>(libroId),
      'nombre': serializer.toJson<String>(nombre),
      'entidad': serializer.toJson<String>(entidad),
      'monto': serializer.toJson<Dinero>(monto),
      'tasaAnualPpm': serializer.toJson<Tasa>(tasaAnualPpm),
      'plazoMeses': serializer.toJson<int>(plazoMeses),
      'fechaDesembolso': serializer.toJson<Fecha>(fechaDesembolso),
      'fechaPrimeraCuota': serializer.toJson<Fecha>(fechaPrimeraCuota),
      'convencion': serializer.toJson<ConvencionInteres>(convencion),
      'fuenteTabla': serializer.toJson<FuenteTabla>(fuenteTabla),
      'cuentaPagoId': serializer.toJson<String>(cuentaPagoId),
      'cuentaDebitoId': serializer.toJson<String?>(cuentaDebitoId),
      'diaDebito': serializer.toJson<int?>(diaDebito),
    };
  }

  Prestamo copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? libroId,
    String? nombre,
    String? entidad,
    Dinero? monto,
    Tasa? tasaAnualPpm,
    int? plazoMeses,
    Fecha? fechaDesembolso,
    Fecha? fechaPrimeraCuota,
    ConvencionInteres? convencion,
    FuenteTabla? fuenteTabla,
    String? cuentaPagoId,
    Value<String?> cuentaDebitoId = const Value.absent(),
    Value<int?> diaDebito = const Value.absent(),
  }) => Prestamo(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    libroId: libroId ?? this.libroId,
    nombre: nombre ?? this.nombre,
    entidad: entidad ?? this.entidad,
    monto: monto ?? this.monto,
    tasaAnualPpm: tasaAnualPpm ?? this.tasaAnualPpm,
    plazoMeses: plazoMeses ?? this.plazoMeses,
    fechaDesembolso: fechaDesembolso ?? this.fechaDesembolso,
    fechaPrimeraCuota: fechaPrimeraCuota ?? this.fechaPrimeraCuota,
    convencion: convencion ?? this.convencion,
    fuenteTabla: fuenteTabla ?? this.fuenteTabla,
    cuentaPagoId: cuentaPagoId ?? this.cuentaPagoId,
    cuentaDebitoId: cuentaDebitoId.present ? cuentaDebitoId.value : this.cuentaDebitoId,
    diaDebito: diaDebito.present ? diaDebito.value : this.diaDebito,
  );
  Prestamo copyWithCompanion(PrestamosCompanion data) {
    return Prestamo(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      entidad: data.entidad.present ? data.entidad.value : this.entidad,
      monto: data.monto.present ? data.monto.value : this.monto,
      tasaAnualPpm: data.tasaAnualPpm.present ? data.tasaAnualPpm.value : this.tasaAnualPpm,
      plazoMeses: data.plazoMeses.present ? data.plazoMeses.value : this.plazoMeses,
      fechaDesembolso: data.fechaDesembolso.present
          ? data.fechaDesembolso.value
          : this.fechaDesembolso,
      fechaPrimeraCuota: data.fechaPrimeraCuota.present
          ? data.fechaPrimeraCuota.value
          : this.fechaPrimeraCuota,
      convencion: data.convencion.present ? data.convencion.value : this.convencion,
      fuenteTabla: data.fuenteTabla.present ? data.fuenteTabla.value : this.fuenteTabla,
      cuentaPagoId: data.cuentaPagoId.present ? data.cuentaPagoId.value : this.cuentaPagoId,
      cuentaDebitoId: data.cuentaDebitoId.present ? data.cuentaDebitoId.value : this.cuentaDebitoId,
      diaDebito: data.diaDebito.present ? data.diaDebito.value : this.diaDebito,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Prestamo(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('nombre: $nombre, ')
          ..write('entidad: $entidad, ')
          ..write('monto: $monto, ')
          ..write('tasaAnualPpm: $tasaAnualPpm, ')
          ..write('plazoMeses: $plazoMeses, ')
          ..write('fechaDesembolso: $fechaDesembolso, ')
          ..write('fechaPrimeraCuota: $fechaPrimeraCuota, ')
          ..write('convencion: $convencion, ')
          ..write('fuenteTabla: $fuenteTabla, ')
          ..write('cuentaPagoId: $cuentaPagoId, ')
          ..write('cuentaDebitoId: $cuentaDebitoId, ')
          ..write('diaDebito: $diaDebito')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    nombre,
    entidad,
    monto,
    tasaAnualPpm,
    plazoMeses,
    fechaDesembolso,
    fechaPrimeraCuota,
    convencion,
    fuenteTabla,
    cuentaPagoId,
    cuentaDebitoId,
    diaDebito,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Prestamo &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.libroId == this.libroId &&
          other.nombre == this.nombre &&
          other.entidad == this.entidad &&
          other.monto == this.monto &&
          other.tasaAnualPpm == this.tasaAnualPpm &&
          other.plazoMeses == this.plazoMeses &&
          other.fechaDesembolso == this.fechaDesembolso &&
          other.fechaPrimeraCuota == this.fechaPrimeraCuota &&
          other.convencion == this.convencion &&
          other.fuenteTabla == this.fuenteTabla &&
          other.cuentaPagoId == this.cuentaPagoId &&
          other.cuentaDebitoId == this.cuentaDebitoId &&
          other.diaDebito == this.diaDebito);
}

class PrestamosCompanion extends UpdateCompanion<Prestamo> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> libroId;
  final Value<String> nombre;
  final Value<String> entidad;
  final Value<Dinero> monto;
  final Value<Tasa> tasaAnualPpm;
  final Value<int> plazoMeses;
  final Value<Fecha> fechaDesembolso;
  final Value<Fecha> fechaPrimeraCuota;
  final Value<ConvencionInteres> convencion;
  final Value<FuenteTabla> fuenteTabla;
  final Value<String> cuentaPagoId;
  final Value<String?> cuentaDebitoId;
  final Value<int?> diaDebito;
  final Value<int> rowid;
  const PrestamosCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.libroId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.entidad = const Value.absent(),
    this.monto = const Value.absent(),
    this.tasaAnualPpm = const Value.absent(),
    this.plazoMeses = const Value.absent(),
    this.fechaDesembolso = const Value.absent(),
    this.fechaPrimeraCuota = const Value.absent(),
    this.convencion = const Value.absent(),
    this.fuenteTabla = const Value.absent(),
    this.cuentaPagoId = const Value.absent(),
    this.cuentaDebitoId = const Value.absent(),
    this.diaDebito = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrestamosCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String libroId,
    required String nombre,
    required String entidad,
    required Dinero monto,
    required Tasa tasaAnualPpm,
    required int plazoMeses,
    required Fecha fechaDesembolso,
    required Fecha fechaPrimeraCuota,
    required ConvencionInteres convencion,
    required FuenteTabla fuenteTabla,
    required String cuentaPagoId,
    this.cuentaDebitoId = const Value.absent(),
    this.diaDebito = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       libroId = Value(libroId),
       nombre = Value(nombre),
       entidad = Value(entidad),
       monto = Value(monto),
       tasaAnualPpm = Value(tasaAnualPpm),
       plazoMeses = Value(plazoMeses),
       fechaDesembolso = Value(fechaDesembolso),
       fechaPrimeraCuota = Value(fechaPrimeraCuota),
       convencion = Value(convencion),
       fuenteTabla = Value(fuenteTabla),
       cuentaPagoId = Value(cuentaPagoId);
  static Insertable<Prestamo> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? libroId,
    Expression<String>? nombre,
    Expression<String>? entidad,
    Expression<int>? monto,
    Expression<int>? tasaAnualPpm,
    Expression<int>? plazoMeses,
    Expression<String>? fechaDesembolso,
    Expression<String>? fechaPrimeraCuota,
    Expression<String>? convencion,
    Expression<String>? fuenteTabla,
    Expression<String>? cuentaPagoId,
    Expression<String>? cuentaDebitoId,
    Expression<int>? diaDebito,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (libroId != null) 'libro_id': libroId,
      if (nombre != null) 'nombre': nombre,
      if (entidad != null) 'entidad': entidad,
      if (monto != null) 'monto': monto,
      if (tasaAnualPpm != null) 'tasa_anual_ppm': tasaAnualPpm,
      if (plazoMeses != null) 'plazo_meses': plazoMeses,
      if (fechaDesembolso != null) 'fecha_desembolso': fechaDesembolso,
      if (fechaPrimeraCuota != null) 'fecha_primera_cuota': fechaPrimeraCuota,
      if (convencion != null) 'convencion': convencion,
      if (fuenteTabla != null) 'fuente_tabla': fuenteTabla,
      if (cuentaPagoId != null) 'cuenta_pago_id': cuentaPagoId,
      if (cuentaDebitoId != null) 'cuenta_debito_id': cuentaDebitoId,
      if (diaDebito != null) 'dia_debito': diaDebito,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrestamosCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? libroId,
    Value<String>? nombre,
    Value<String>? entidad,
    Value<Dinero>? monto,
    Value<Tasa>? tasaAnualPpm,
    Value<int>? plazoMeses,
    Value<Fecha>? fechaDesembolso,
    Value<Fecha>? fechaPrimeraCuota,
    Value<ConvencionInteres>? convencion,
    Value<FuenteTabla>? fuenteTabla,
    Value<String>? cuentaPagoId,
    Value<String?>? cuentaDebitoId,
    Value<int?>? diaDebito,
    Value<int>? rowid,
  }) {
    return PrestamosCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      libroId: libroId ?? this.libroId,
      nombre: nombre ?? this.nombre,
      entidad: entidad ?? this.entidad,
      monto: monto ?? this.monto,
      tasaAnualPpm: tasaAnualPpm ?? this.tasaAnualPpm,
      plazoMeses: plazoMeses ?? this.plazoMeses,
      fechaDesembolso: fechaDesembolso ?? this.fechaDesembolso,
      fechaPrimeraCuota: fechaPrimeraCuota ?? this.fechaPrimeraCuota,
      convencion: convencion ?? this.convencion,
      fuenteTabla: fuenteTabla ?? this.fuenteTabla,
      cuentaPagoId: cuentaPagoId ?? this.cuentaPagoId,
      cuentaDebitoId: cuentaDebitoId ?? this.cuentaDebitoId,
      diaDebito: diaDebito ?? this.diaDebito,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (libroId.present) {
      map['libro_id'] = Variable<String>(libroId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (entidad.present) {
      map['entidad'] = Variable<String>(entidad.value);
    }
    if (monto.present) {
      map['monto'] = Variable<int>($PrestamosTable.$convertermonto.toSql(monto.value));
    }
    if (tasaAnualPpm.present) {
      map['tasa_anual_ppm'] = Variable<int>(
        $PrestamosTable.$convertertasaAnualPpm.toSql(tasaAnualPpm.value),
      );
    }
    if (plazoMeses.present) {
      map['plazo_meses'] = Variable<int>(plazoMeses.value);
    }
    if (fechaDesembolso.present) {
      map['fecha_desembolso'] = Variable<String>(
        $PrestamosTable.$converterfechaDesembolso.toSql(fechaDesembolso.value),
      );
    }
    if (fechaPrimeraCuota.present) {
      map['fecha_primera_cuota'] = Variable<String>(
        $PrestamosTable.$converterfechaPrimeraCuota.toSql(fechaPrimeraCuota.value),
      );
    }
    if (convencion.present) {
      map['convencion'] = Variable<String>(
        $PrestamosTable.$converterconvencion.toSql(convencion.value),
      );
    }
    if (fuenteTabla.present) {
      map['fuente_tabla'] = Variable<String>(
        $PrestamosTable.$converterfuenteTabla.toSql(fuenteTabla.value),
      );
    }
    if (cuentaPagoId.present) {
      map['cuenta_pago_id'] = Variable<String>(cuentaPagoId.value);
    }
    if (cuentaDebitoId.present) {
      map['cuenta_debito_id'] = Variable<String>(cuentaDebitoId.value);
    }
    if (diaDebito.present) {
      map['dia_debito'] = Variable<int>(diaDebito.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrestamosCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('nombre: $nombre, ')
          ..write('entidad: $entidad, ')
          ..write('monto: $monto, ')
          ..write('tasaAnualPpm: $tasaAnualPpm, ')
          ..write('plazoMeses: $plazoMeses, ')
          ..write('fechaDesembolso: $fechaDesembolso, ')
          ..write('fechaPrimeraCuota: $fechaPrimeraCuota, ')
          ..write('convencion: $convencion, ')
          ..write('fuenteTabla: $fuenteTabla, ')
          ..write('cuentaPagoId: $cuentaPagoId, ')
          ..write('cuentaDebitoId: $cuentaDebitoId, ')
          ..write('diaDebito: $diaDebito, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CuotasPrestamoTable extends CuotasPrestamo
    with TableInfo<$CuotasPrestamoTable, CuotaPrestamo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CuotasPrestamoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prestamoIdMeta = const VerificationMeta('prestamoId');
  @override
  late final GeneratedColumn<String> prestamoId = GeneratedColumn<String>(
    'prestamo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES prestamos (id)'),
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<int> numero = GeneratedColumn<int>(
    'numero',
    aliasedName,
    false,
    check: () => ComparableExpr(numero).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Fecha, String> fechaVencimiento =
      GeneratedColumn<String>(
        'fecha_vencimiento',
        aliasedName,
        false,
        check: () => formatoFecha(fechaVencimiento),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Fecha>($CuotasPrestamoTable.$converterfechaVencimiento);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> capital = GeneratedColumn<int>(
    'capital',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($CuotasPrestamoTable.$convertercapital);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> interes = GeneratedColumn<int>(
    'interes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($CuotasPrestamoTable.$converterinteres);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> seguros = GeneratedColumn<int>(
    'seguros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  ).withConverter<Dinero>($CuotasPrestamoTable.$converterseguros);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($CuotasPrestamoTable.$convertertotal);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> saldoDespues = GeneratedColumn<int>(
    'saldo_despues',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($CuotasPrestamoTable.$convertersaldoDespues);
  @override
  late final GeneratedColumnWithTypeConverter<EstadoCuota, String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    check: () => soloCodigos(estado, EstadoCuota.values),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<EstadoCuota>($CuotasPrestamoTable.$converterestado);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    prestamoId,
    numero,
    fechaVencimiento,
    capital,
    interes,
    seguros,
    total,
    saldoDespues,
    estado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cuotas_prestamo';
  @override
  VerificationContext validateIntegrity(
    Insertable<CuotaPrestamo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('prestamo_id')) {
      context.handle(
        _prestamoIdMeta,
        prestamoId.isAcceptableOrUnknown(data['prestamo_id']!, _prestamoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_prestamoIdMeta);
    }
    if (data.containsKey('numero')) {
      context.handle(_numeroMeta, numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta));
    } else if (isInserting) {
      context.missing(_numeroMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CuotaPrestamo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CuotaPrestamo(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      prestamoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prestamo_id'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}numero'],
      )!,
      fechaVencimiento: $CuotasPrestamoTable.$converterfechaVencimiento.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fecha_vencimiento'],
        )!,
      ),
      capital: $CuotasPrestamoTable.$convertercapital.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}capital'])!,
      ),
      interes: $CuotasPrestamoTable.$converterinteres.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}interes'])!,
      ),
      seguros: $CuotasPrestamoTable.$converterseguros.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seguros'])!,
      ),
      total: $CuotasPrestamoTable.$convertertotal.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}total'])!,
      ),
      saldoDespues: $CuotasPrestamoTable.$convertersaldoDespues.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}saldo_despues'],
        )!,
      ),
      estado: $CuotasPrestamoTable.$converterestado.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}estado'])!,
      ),
    );
  }

  @override
  $CuotasPrestamoTable createAlias(String alias) {
    return $CuotasPrestamoTable(attachedDatabase, alias);
  }

  static TypeConverter<Fecha, String> $converterfechaVencimiento = const ConvertidorFecha();
  static TypeConverter<Dinero, int> $convertercapital = const ConvertidorDinero();
  static TypeConverter<Dinero, int> $converterinteres = const ConvertidorDinero();
  static TypeConverter<Dinero, int> $converterseguros = const ConvertidorDinero();
  static TypeConverter<Dinero, int> $convertertotal = const ConvertidorDinero();
  static TypeConverter<Dinero, int> $convertersaldoDespues = const ConvertidorDinero();
  static TypeConverter<EstadoCuota, String> $converterestado = const ConvertidorCodigo(
    EstadoCuota.values,
  );
}

class CuotaPrestamo extends DataClass implements Insertable<CuotaPrestamo> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String prestamoId;
  final int numero;
  final Fecha fechaVencimiento;
  final Dinero capital;
  final Dinero interes;
  final Dinero seguros;
  final Dinero total;
  final Dinero saldoDespues;
  final EstadoCuota estado;
  const CuotaPrestamo({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.prestamoId,
    required this.numero,
    required this.fechaVencimiento,
    required this.capital,
    required this.interes,
    required this.seguros,
    required this.total,
    required this.saldoDespues,
    required this.estado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['prestamo_id'] = Variable<String>(prestamoId);
    map['numero'] = Variable<int>(numero);
    {
      map['fecha_vencimiento'] = Variable<String>(
        $CuotasPrestamoTable.$converterfechaVencimiento.toSql(fechaVencimiento),
      );
    }
    {
      map['capital'] = Variable<int>($CuotasPrestamoTable.$convertercapital.toSql(capital));
    }
    {
      map['interes'] = Variable<int>($CuotasPrestamoTable.$converterinteres.toSql(interes));
    }
    {
      map['seguros'] = Variable<int>($CuotasPrestamoTable.$converterseguros.toSql(seguros));
    }
    {
      map['total'] = Variable<int>($CuotasPrestamoTable.$convertertotal.toSql(total));
    }
    {
      map['saldo_despues'] = Variable<int>(
        $CuotasPrestamoTable.$convertersaldoDespues.toSql(saldoDespues),
      );
    }
    {
      map['estado'] = Variable<String>($CuotasPrestamoTable.$converterestado.toSql(estado));
    }
    return map;
  }

  CuotasPrestamoCompanion toCompanion(bool nullToAbsent) {
    return CuotasPrestamoCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      prestamoId: Value(prestamoId),
      numero: Value(numero),
      fechaVencimiento: Value(fechaVencimiento),
      capital: Value(capital),
      interes: Value(interes),
      seguros: Value(seguros),
      total: Value(total),
      saldoDespues: Value(saldoDespues),
      estado: Value(estado),
    );
  }

  factory CuotaPrestamo.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CuotaPrestamo(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      prestamoId: serializer.fromJson<String>(json['prestamoId']),
      numero: serializer.fromJson<int>(json['numero']),
      fechaVencimiento: serializer.fromJson<Fecha>(json['fechaVencimiento']),
      capital: serializer.fromJson<Dinero>(json['capital']),
      interes: serializer.fromJson<Dinero>(json['interes']),
      seguros: serializer.fromJson<Dinero>(json['seguros']),
      total: serializer.fromJson<Dinero>(json['total']),
      saldoDespues: serializer.fromJson<Dinero>(json['saldoDespues']),
      estado: serializer.fromJson<EstadoCuota>(json['estado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'prestamoId': serializer.toJson<String>(prestamoId),
      'numero': serializer.toJson<int>(numero),
      'fechaVencimiento': serializer.toJson<Fecha>(fechaVencimiento),
      'capital': serializer.toJson<Dinero>(capital),
      'interes': serializer.toJson<Dinero>(interes),
      'seguros': serializer.toJson<Dinero>(seguros),
      'total': serializer.toJson<Dinero>(total),
      'saldoDespues': serializer.toJson<Dinero>(saldoDespues),
      'estado': serializer.toJson<EstadoCuota>(estado),
    };
  }

  CuotaPrestamo copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? prestamoId,
    int? numero,
    Fecha? fechaVencimiento,
    Dinero? capital,
    Dinero? interes,
    Dinero? seguros,
    Dinero? total,
    Dinero? saldoDespues,
    EstadoCuota? estado,
  }) => CuotaPrestamo(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    prestamoId: prestamoId ?? this.prestamoId,
    numero: numero ?? this.numero,
    fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
    capital: capital ?? this.capital,
    interes: interes ?? this.interes,
    seguros: seguros ?? this.seguros,
    total: total ?? this.total,
    saldoDespues: saldoDespues ?? this.saldoDespues,
    estado: estado ?? this.estado,
  );
  CuotaPrestamo copyWithCompanion(CuotasPrestamoCompanion data) {
    return CuotaPrestamo(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      prestamoId: data.prestamoId.present ? data.prestamoId.value : this.prestamoId,
      numero: data.numero.present ? data.numero.value : this.numero,
      fechaVencimiento: data.fechaVencimiento.present
          ? data.fechaVencimiento.value
          : this.fechaVencimiento,
      capital: data.capital.present ? data.capital.value : this.capital,
      interes: data.interes.present ? data.interes.value : this.interes,
      seguros: data.seguros.present ? data.seguros.value : this.seguros,
      total: data.total.present ? data.total.value : this.total,
      saldoDespues: data.saldoDespues.present ? data.saldoDespues.value : this.saldoDespues,
      estado: data.estado.present ? data.estado.value : this.estado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CuotaPrestamo(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('prestamoId: $prestamoId, ')
          ..write('numero: $numero, ')
          ..write('fechaVencimiento: $fechaVencimiento, ')
          ..write('capital: $capital, ')
          ..write('interes: $interes, ')
          ..write('seguros: $seguros, ')
          ..write('total: $total, ')
          ..write('saldoDespues: $saldoDespues, ')
          ..write('estado: $estado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    prestamoId,
    numero,
    fechaVencimiento,
    capital,
    interes,
    seguros,
    total,
    saldoDespues,
    estado,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CuotaPrestamo &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.prestamoId == this.prestamoId &&
          other.numero == this.numero &&
          other.fechaVencimiento == this.fechaVencimiento &&
          other.capital == this.capital &&
          other.interes == this.interes &&
          other.seguros == this.seguros &&
          other.total == this.total &&
          other.saldoDespues == this.saldoDespues &&
          other.estado == this.estado);
}

class CuotasPrestamoCompanion extends UpdateCompanion<CuotaPrestamo> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> prestamoId;
  final Value<int> numero;
  final Value<Fecha> fechaVencimiento;
  final Value<Dinero> capital;
  final Value<Dinero> interes;
  final Value<Dinero> seguros;
  final Value<Dinero> total;
  final Value<Dinero> saldoDespues;
  final Value<EstadoCuota> estado;
  final Value<int> rowid;
  const CuotasPrestamoCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.prestamoId = const Value.absent(),
    this.numero = const Value.absent(),
    this.fechaVencimiento = const Value.absent(),
    this.capital = const Value.absent(),
    this.interes = const Value.absent(),
    this.seguros = const Value.absent(),
    this.total = const Value.absent(),
    this.saldoDespues = const Value.absent(),
    this.estado = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CuotasPrestamoCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String prestamoId,
    required int numero,
    required Fecha fechaVencimiento,
    required Dinero capital,
    required Dinero interes,
    this.seguros = const Value.absent(),
    required Dinero total,
    required Dinero saldoDespues,
    required EstadoCuota estado,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       prestamoId = Value(prestamoId),
       numero = Value(numero),
       fechaVencimiento = Value(fechaVencimiento),
       capital = Value(capital),
       interes = Value(interes),
       total = Value(total),
       saldoDespues = Value(saldoDespues),
       estado = Value(estado);
  static Insertable<CuotaPrestamo> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? prestamoId,
    Expression<int>? numero,
    Expression<String>? fechaVencimiento,
    Expression<int>? capital,
    Expression<int>? interes,
    Expression<int>? seguros,
    Expression<int>? total,
    Expression<int>? saldoDespues,
    Expression<String>? estado,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (prestamoId != null) 'prestamo_id': prestamoId,
      if (numero != null) 'numero': numero,
      if (fechaVencimiento != null) 'fecha_vencimiento': fechaVencimiento,
      if (capital != null) 'capital': capital,
      if (interes != null) 'interes': interes,
      if (seguros != null) 'seguros': seguros,
      if (total != null) 'total': total,
      if (saldoDespues != null) 'saldo_despues': saldoDespues,
      if (estado != null) 'estado': estado,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CuotasPrestamoCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? prestamoId,
    Value<int>? numero,
    Value<Fecha>? fechaVencimiento,
    Value<Dinero>? capital,
    Value<Dinero>? interes,
    Value<Dinero>? seguros,
    Value<Dinero>? total,
    Value<Dinero>? saldoDespues,
    Value<EstadoCuota>? estado,
    Value<int>? rowid,
  }) {
    return CuotasPrestamoCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      prestamoId: prestamoId ?? this.prestamoId,
      numero: numero ?? this.numero,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      capital: capital ?? this.capital,
      interes: interes ?? this.interes,
      seguros: seguros ?? this.seguros,
      total: total ?? this.total,
      saldoDespues: saldoDespues ?? this.saldoDespues,
      estado: estado ?? this.estado,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (prestamoId.present) {
      map['prestamo_id'] = Variable<String>(prestamoId.value);
    }
    if (numero.present) {
      map['numero'] = Variable<int>(numero.value);
    }
    if (fechaVencimiento.present) {
      map['fecha_vencimiento'] = Variable<String>(
        $CuotasPrestamoTable.$converterfechaVencimiento.toSql(fechaVencimiento.value),
      );
    }
    if (capital.present) {
      map['capital'] = Variable<int>($CuotasPrestamoTable.$convertercapital.toSql(capital.value));
    }
    if (interes.present) {
      map['interes'] = Variable<int>($CuotasPrestamoTable.$converterinteres.toSql(interes.value));
    }
    if (seguros.present) {
      map['seguros'] = Variable<int>($CuotasPrestamoTable.$converterseguros.toSql(seguros.value));
    }
    if (total.present) {
      map['total'] = Variable<int>($CuotasPrestamoTable.$convertertotal.toSql(total.value));
    }
    if (saldoDespues.present) {
      map['saldo_despues'] = Variable<int>(
        $CuotasPrestamoTable.$convertersaldoDespues.toSql(saldoDespues.value),
      );
    }
    if (estado.present) {
      map['estado'] = Variable<String>($CuotasPrestamoTable.$converterestado.toSql(estado.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CuotasPrestamoCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('prestamoId: $prestamoId, ')
          ..write('numero: $numero, ')
          ..write('fechaVencimiento: $fechaVencimiento, ')
          ..write('capital: $capital, ')
          ..write('interes: $interes, ')
          ..write('seguros: $seguros, ')
          ..write('total: $total, ')
          ..write('saldoDespues: $saldoDespues, ')
          ..write('estado: $estado, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetasAhorroTable extends MetasAhorro with TableInfo<$MetasAhorroTable, MetaAhorro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetasAhorroTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta('cuentaId');
  @override
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuentas (id)'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Dinero?, int> objetivo = GeneratedColumn<int>(
    'objetivo',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  ).withConverter<Dinero?>($MetasAhorroTable.$converterobjetivon);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> aporteMensual = GeneratedColumn<int>(
    'aporte_mensual',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  ).withConverter<Dinero>($MetasAhorroTable.$converteraporteMensual);
  static const VerificationMeta _activaMeta = const VerificationMeta('activa');
  @override
  late final GeneratedColumn<bool> activa = GeneratedColumn<bool>(
    'activa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("activa" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    nombre,
    cuentaId,
    objetivo,
    aporteMensual,
    activa,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metas_ahorro';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetaAhorro> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cuentaIdMeta);
    }
    if (data.containsKey('activa')) {
      context.handle(_activaMeta, activa.isAcceptableOrUnknown(data['activa']!, _activaMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MetaAhorro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetaAhorro(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      )!,
      objetivo: $MetasAhorroTable.$converterobjetivon.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}objetivo']),
      ),
      aporteMensual: $MetasAhorroTable.$converteraporteMensual.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}aporte_mensual'],
        )!,
      ),
      activa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activa'],
      )!,
    );
  }

  @override
  $MetasAhorroTable createAlias(String alias) {
    return $MetasAhorroTable(attachedDatabase, alias);
  }

  static TypeConverter<Dinero, int> $converterobjetivo = const ConvertidorDinero();
  static TypeConverter<Dinero?, int?> $converterobjetivon = NullAwareTypeConverter.wrap(
    $converterobjetivo,
  );
  static TypeConverter<Dinero, int> $converteraporteMensual = const ConvertidorDinero();
}

class MetaAhorro extends DataClass implements Insertable<MetaAhorro> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String nombre;
  final String cuentaId;
  final Dinero? objetivo;
  final Dinero aporteMensual;
  final bool activa;
  const MetaAhorro({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.nombre,
    required this.cuentaId,
    this.objetivo,
    required this.aporteMensual,
    required this.activa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['nombre'] = Variable<String>(nombre);
    map['cuenta_id'] = Variable<String>(cuentaId);
    if (!nullToAbsent || objetivo != null) {
      map['objetivo'] = Variable<int>($MetasAhorroTable.$converterobjetivon.toSql(objetivo));
    }
    {
      map['aporte_mensual'] = Variable<int>(
        $MetasAhorroTable.$converteraporteMensual.toSql(aporteMensual),
      );
    }
    map['activa'] = Variable<bool>(activa);
    return map;
  }

  MetasAhorroCompanion toCompanion(bool nullToAbsent) {
    return MetasAhorroCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      nombre: Value(nombre),
      cuentaId: Value(cuentaId),
      objetivo: objetivo == null && nullToAbsent ? const Value.absent() : Value(objetivo),
      aporteMensual: Value(aporteMensual),
      activa: Value(activa),
    );
  }

  factory MetaAhorro.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetaAhorro(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      cuentaId: serializer.fromJson<String>(json['cuentaId']),
      objetivo: serializer.fromJson<Dinero?>(json['objetivo']),
      aporteMensual: serializer.fromJson<Dinero>(json['aporteMensual']),
      activa: serializer.fromJson<bool>(json['activa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'nombre': serializer.toJson<String>(nombre),
      'cuentaId': serializer.toJson<String>(cuentaId),
      'objetivo': serializer.toJson<Dinero?>(objetivo),
      'aporteMensual': serializer.toJson<Dinero>(aporteMensual),
      'activa': serializer.toJson<bool>(activa),
    };
  }

  MetaAhorro copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? nombre,
    String? cuentaId,
    Value<Dinero?> objetivo = const Value.absent(),
    Dinero? aporteMensual,
    bool? activa,
  }) => MetaAhorro(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    nombre: nombre ?? this.nombre,
    cuentaId: cuentaId ?? this.cuentaId,
    objetivo: objetivo.present ? objetivo.value : this.objetivo,
    aporteMensual: aporteMensual ?? this.aporteMensual,
    activa: activa ?? this.activa,
  );
  MetaAhorro copyWithCompanion(MetasAhorroCompanion data) {
    return MetaAhorro(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
      objetivo: data.objetivo.present ? data.objetivo.value : this.objetivo,
      aporteMensual: data.aporteMensual.present ? data.aporteMensual.value : this.aporteMensual,
      activa: data.activa.present ? data.activa.value : this.activa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetaAhorro(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('objetivo: $objetivo, ')
          ..write('aporteMensual: $aporteMensual, ')
          ..write('activa: $activa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    nombre,
    cuentaId,
    objetivo,
    aporteMensual,
    activa,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetaAhorro &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.nombre == this.nombre &&
          other.cuentaId == this.cuentaId &&
          other.objetivo == this.objetivo &&
          other.aporteMensual == this.aporteMensual &&
          other.activa == this.activa);
}

class MetasAhorroCompanion extends UpdateCompanion<MetaAhorro> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> nombre;
  final Value<String> cuentaId;
  final Value<Dinero?> objetivo;
  final Value<Dinero> aporteMensual;
  final Value<bool> activa;
  final Value<int> rowid;
  const MetasAhorroCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.objetivo = const Value.absent(),
    this.aporteMensual = const Value.absent(),
    this.activa = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetasAhorroCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String nombre,
    required String cuentaId,
    this.objetivo = const Value.absent(),
    this.aporteMensual = const Value.absent(),
    this.activa = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       nombre = Value(nombre),
       cuentaId = Value(cuentaId);
  static Insertable<MetaAhorro> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? nombre,
    Expression<String>? cuentaId,
    Expression<int>? objetivo,
    Expression<int>? aporteMensual,
    Expression<bool>? activa,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (nombre != null) 'nombre': nombre,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (objetivo != null) 'objetivo': objetivo,
      if (aporteMensual != null) 'aporte_mensual': aporteMensual,
      if (activa != null) 'activa': activa,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetasAhorroCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? nombre,
    Value<String>? cuentaId,
    Value<Dinero?>? objetivo,
    Value<Dinero>? aporteMensual,
    Value<bool>? activa,
    Value<int>? rowid,
  }) {
    return MetasAhorroCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      nombre: nombre ?? this.nombre,
      cuentaId: cuentaId ?? this.cuentaId,
      objetivo: objetivo ?? this.objetivo,
      aporteMensual: aporteMensual ?? this.aporteMensual,
      activa: activa ?? this.activa,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<String>(cuentaId.value);
    }
    if (objetivo.present) {
      map['objetivo'] = Variable<int>($MetasAhorroTable.$converterobjetivon.toSql(objetivo.value));
    }
    if (aporteMensual.present) {
      map['aporte_mensual'] = Variable<int>(
        $MetasAhorroTable.$converteraporteMensual.toSql(aporteMensual.value),
      );
    }
    if (activa.present) {
      map['activa'] = Variable<bool>(activa.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetasAhorroCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('objetivo: $objetivo, ')
          ..write('aporteMensual: $aporteMensual, ')
          ..write('activa: $activa, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PagosRecurrentesTable extends PagosRecurrentes
    with TableInfo<$PagosRecurrentesTable, PagoRecurrente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PagosRecurrentesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _libroIdMeta = const VerificationMeta('libroId');
  @override
  late final GeneratedColumn<String> libroId = GeneratedColumn<String>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES libros (id)'),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($PagosRecurrentesTable.$convertermonto);
  static const VerificationMeta _cuentaOrigenIdMeta = const VerificationMeta('cuentaOrigenId');
  @override
  late final GeneratedColumn<String> cuentaOrigenId = GeneratedColumn<String>(
    'cuenta_origen_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuentas (id)'),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta('categoriaId');
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES categorias (id)'),
  );
  static const VerificationMeta _cuentaDestinoIdMeta = const VerificationMeta('cuentaDestinoId');
  @override
  late final GeneratedColumn<String> cuentaDestinoId = GeneratedColumn<String>(
    'cuenta_destino_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuentas (id)'),
  );
  static const VerificationMeta _metaAhorroIdMeta = const VerificationMeta('metaAhorroId');
  @override
  late final GeneratedColumn<String> metaAhorroId = GeneratedColumn<String>(
    'meta_ahorro_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES metas_ahorro (id)'),
  );
  static const VerificationMeta _diaSugeridoMeta = const VerificationMeta('diaSugerido');
  @override
  late final GeneratedColumn<int> diaSugerido = GeneratedColumn<int>(
    'dia_sugerido',
    aliasedName,
    true,
    check: () => ComparableExpr(diaSugerido).isBetweenValues(1, 31),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("activo" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    nombre,
    monto,
    cuentaOrigenId,
    categoriaId,
    cuentaDestinoId,
    metaAhorroId,
    diaSugerido,
    activo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pagos_recurrentes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PagoRecurrente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('libro_id')) {
      context.handle(_libroIdMeta, libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta));
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('cuenta_origen_id')) {
      context.handle(
        _cuentaOrigenIdMeta,
        cuentaOrigenId.isAcceptableOrUnknown(data['cuenta_origen_id']!, _cuentaOrigenIdMeta),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(data['categoria_id']!, _categoriaIdMeta),
      );
    }
    if (data.containsKey('cuenta_destino_id')) {
      context.handle(
        _cuentaDestinoIdMeta,
        cuentaDestinoId.isAcceptableOrUnknown(data['cuenta_destino_id']!, _cuentaDestinoIdMeta),
      );
    }
    if (data.containsKey('meta_ahorro_id')) {
      context.handle(
        _metaAhorroIdMeta,
        metaAhorroId.isAcceptableOrUnknown(data['meta_ahorro_id']!, _metaAhorroIdMeta),
      );
    }
    if (data.containsKey('dia_sugerido')) {
      context.handle(
        _diaSugeridoMeta,
        diaSugerido.isAcceptableOrUnknown(data['dia_sugerido']!, _diaSugeridoMeta),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(_activoMeta, activo.isAcceptableOrUnknown(data['activo']!, _activoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PagoRecurrente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PagoRecurrente(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libro_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      monto: $PagosRecurrentesTable.$convertermonto.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}monto'])!,
      ),
      cuentaOrigenId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_origen_id'],
      ),
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      ),
      cuentaDestinoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_destino_id'],
      ),
      metaAhorroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta_ahorro_id'],
      ),
      diaSugerido: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dia_sugerido'],
      ),
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
    );
  }

  @override
  $PagosRecurrentesTable createAlias(String alias) {
    return $PagosRecurrentesTable(attachedDatabase, alias);
  }

  static TypeConverter<Dinero, int> $convertermonto = const ConvertidorDinero();
}

class PagoRecurrente extends DataClass implements Insertable<PagoRecurrente> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String libroId;
  final String nombre;
  final Dinero monto;
  final String? cuentaOrigenId;
  final String? categoriaId;
  final String? cuentaDestinoId;
  final String? metaAhorroId;
  final int? diaSugerido;
  final bool activo;
  const PagoRecurrente({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.libroId,
    required this.nombre,
    required this.monto,
    this.cuentaOrigenId,
    this.categoriaId,
    this.cuentaDestinoId,
    this.metaAhorroId,
    this.diaSugerido,
    required this.activo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['libro_id'] = Variable<String>(libroId);
    map['nombre'] = Variable<String>(nombre);
    {
      map['monto'] = Variable<int>($PagosRecurrentesTable.$convertermonto.toSql(monto));
    }
    if (!nullToAbsent || cuentaOrigenId != null) {
      map['cuenta_origen_id'] = Variable<String>(cuentaOrigenId);
    }
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<String>(categoriaId);
    }
    if (!nullToAbsent || cuentaDestinoId != null) {
      map['cuenta_destino_id'] = Variable<String>(cuentaDestinoId);
    }
    if (!nullToAbsent || metaAhorroId != null) {
      map['meta_ahorro_id'] = Variable<String>(metaAhorroId);
    }
    if (!nullToAbsent || diaSugerido != null) {
      map['dia_sugerido'] = Variable<int>(diaSugerido);
    }
    map['activo'] = Variable<bool>(activo);
    return map;
  }

  PagosRecurrentesCompanion toCompanion(bool nullToAbsent) {
    return PagosRecurrentesCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      libroId: Value(libroId),
      nombre: Value(nombre),
      monto: Value(monto),
      cuentaOrigenId: cuentaOrigenId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaOrigenId),
      categoriaId: categoriaId == null && nullToAbsent ? const Value.absent() : Value(categoriaId),
      cuentaDestinoId: cuentaDestinoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaDestinoId),
      metaAhorroId: metaAhorroId == null && nullToAbsent
          ? const Value.absent()
          : Value(metaAhorroId),
      diaSugerido: diaSugerido == null && nullToAbsent ? const Value.absent() : Value(diaSugerido),
      activo: Value(activo),
    );
  }

  factory PagoRecurrente.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PagoRecurrente(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      libroId: serializer.fromJson<String>(json['libroId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      monto: serializer.fromJson<Dinero>(json['monto']),
      cuentaOrigenId: serializer.fromJson<String?>(json['cuentaOrigenId']),
      categoriaId: serializer.fromJson<String?>(json['categoriaId']),
      cuentaDestinoId: serializer.fromJson<String?>(json['cuentaDestinoId']),
      metaAhorroId: serializer.fromJson<String?>(json['metaAhorroId']),
      diaSugerido: serializer.fromJson<int?>(json['diaSugerido']),
      activo: serializer.fromJson<bool>(json['activo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'libroId': serializer.toJson<String>(libroId),
      'nombre': serializer.toJson<String>(nombre),
      'monto': serializer.toJson<Dinero>(monto),
      'cuentaOrigenId': serializer.toJson<String?>(cuentaOrigenId),
      'categoriaId': serializer.toJson<String?>(categoriaId),
      'cuentaDestinoId': serializer.toJson<String?>(cuentaDestinoId),
      'metaAhorroId': serializer.toJson<String?>(metaAhorroId),
      'diaSugerido': serializer.toJson<int?>(diaSugerido),
      'activo': serializer.toJson<bool>(activo),
    };
  }

  PagoRecurrente copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? libroId,
    String? nombre,
    Dinero? monto,
    Value<String?> cuentaOrigenId = const Value.absent(),
    Value<String?> categoriaId = const Value.absent(),
    Value<String?> cuentaDestinoId = const Value.absent(),
    Value<String?> metaAhorroId = const Value.absent(),
    Value<int?> diaSugerido = const Value.absent(),
    bool? activo,
  }) => PagoRecurrente(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    libroId: libroId ?? this.libroId,
    nombre: nombre ?? this.nombre,
    monto: monto ?? this.monto,
    cuentaOrigenId: cuentaOrigenId.present ? cuentaOrigenId.value : this.cuentaOrigenId,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    cuentaDestinoId: cuentaDestinoId.present ? cuentaDestinoId.value : this.cuentaDestinoId,
    metaAhorroId: metaAhorroId.present ? metaAhorroId.value : this.metaAhorroId,
    diaSugerido: diaSugerido.present ? diaSugerido.value : this.diaSugerido,
    activo: activo ?? this.activo,
  );
  PagoRecurrente copyWithCompanion(PagosRecurrentesCompanion data) {
    return PagoRecurrente(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      monto: data.monto.present ? data.monto.value : this.monto,
      cuentaOrigenId: data.cuentaOrigenId.present ? data.cuentaOrigenId.value : this.cuentaOrigenId,
      categoriaId: data.categoriaId.present ? data.categoriaId.value : this.categoriaId,
      cuentaDestinoId: data.cuentaDestinoId.present
          ? data.cuentaDestinoId.value
          : this.cuentaDestinoId,
      metaAhorroId: data.metaAhorroId.present ? data.metaAhorroId.value : this.metaAhorroId,
      diaSugerido: data.diaSugerido.present ? data.diaSugerido.value : this.diaSugerido,
      activo: data.activo.present ? data.activo.value : this.activo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PagoRecurrente(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('nombre: $nombre, ')
          ..write('monto: $monto, ')
          ..write('cuentaOrigenId: $cuentaOrigenId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('cuentaDestinoId: $cuentaDestinoId, ')
          ..write('metaAhorroId: $metaAhorroId, ')
          ..write('diaSugerido: $diaSugerido, ')
          ..write('activo: $activo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    nombre,
    monto,
    cuentaOrigenId,
    categoriaId,
    cuentaDestinoId,
    metaAhorroId,
    diaSugerido,
    activo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PagoRecurrente &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.libroId == this.libroId &&
          other.nombre == this.nombre &&
          other.monto == this.monto &&
          other.cuentaOrigenId == this.cuentaOrigenId &&
          other.categoriaId == this.categoriaId &&
          other.cuentaDestinoId == this.cuentaDestinoId &&
          other.metaAhorroId == this.metaAhorroId &&
          other.diaSugerido == this.diaSugerido &&
          other.activo == this.activo);
}

class PagosRecurrentesCompanion extends UpdateCompanion<PagoRecurrente> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> libroId;
  final Value<String> nombre;
  final Value<Dinero> monto;
  final Value<String?> cuentaOrigenId;
  final Value<String?> categoriaId;
  final Value<String?> cuentaDestinoId;
  final Value<String?> metaAhorroId;
  final Value<int?> diaSugerido;
  final Value<bool> activo;
  final Value<int> rowid;
  const PagosRecurrentesCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.libroId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.monto = const Value.absent(),
    this.cuentaOrigenId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.cuentaDestinoId = const Value.absent(),
    this.metaAhorroId = const Value.absent(),
    this.diaSugerido = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PagosRecurrentesCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String libroId,
    required String nombre,
    required Dinero monto,
    this.cuentaOrigenId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.cuentaDestinoId = const Value.absent(),
    this.metaAhorroId = const Value.absent(),
    this.diaSugerido = const Value.absent(),
    this.activo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       libroId = Value(libroId),
       nombre = Value(nombre),
       monto = Value(monto);
  static Insertable<PagoRecurrente> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? libroId,
    Expression<String>? nombre,
    Expression<int>? monto,
    Expression<String>? cuentaOrigenId,
    Expression<String>? categoriaId,
    Expression<String>? cuentaDestinoId,
    Expression<String>? metaAhorroId,
    Expression<int>? diaSugerido,
    Expression<bool>? activo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (libroId != null) 'libro_id': libroId,
      if (nombre != null) 'nombre': nombre,
      if (monto != null) 'monto': monto,
      if (cuentaOrigenId != null) 'cuenta_origen_id': cuentaOrigenId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (cuentaDestinoId != null) 'cuenta_destino_id': cuentaDestinoId,
      if (metaAhorroId != null) 'meta_ahorro_id': metaAhorroId,
      if (diaSugerido != null) 'dia_sugerido': diaSugerido,
      if (activo != null) 'activo': activo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PagosRecurrentesCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? libroId,
    Value<String>? nombre,
    Value<Dinero>? monto,
    Value<String?>? cuentaOrigenId,
    Value<String?>? categoriaId,
    Value<String?>? cuentaDestinoId,
    Value<String?>? metaAhorroId,
    Value<int?>? diaSugerido,
    Value<bool>? activo,
    Value<int>? rowid,
  }) {
    return PagosRecurrentesCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      libroId: libroId ?? this.libroId,
      nombre: nombre ?? this.nombre,
      monto: monto ?? this.monto,
      cuentaOrigenId: cuentaOrigenId ?? this.cuentaOrigenId,
      categoriaId: categoriaId ?? this.categoriaId,
      cuentaDestinoId: cuentaDestinoId ?? this.cuentaDestinoId,
      metaAhorroId: metaAhorroId ?? this.metaAhorroId,
      diaSugerido: diaSugerido ?? this.diaSugerido,
      activo: activo ?? this.activo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (libroId.present) {
      map['libro_id'] = Variable<String>(libroId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (monto.present) {
      map['monto'] = Variable<int>($PagosRecurrentesTable.$convertermonto.toSql(monto.value));
    }
    if (cuentaOrigenId.present) {
      map['cuenta_origen_id'] = Variable<String>(cuentaOrigenId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (cuentaDestinoId.present) {
      map['cuenta_destino_id'] = Variable<String>(cuentaDestinoId.value);
    }
    if (metaAhorroId.present) {
      map['meta_ahorro_id'] = Variable<String>(metaAhorroId.value);
    }
    if (diaSugerido.present) {
      map['dia_sugerido'] = Variable<int>(diaSugerido.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PagosRecurrentesCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('nombre: $nombre, ')
          ..write('monto: $monto, ')
          ..write('cuentaOrigenId: $cuentaOrigenId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('cuentaDestinoId: $cuentaDestinoId, ')
          ..write('metaAhorroId: $metaAhorroId, ')
          ..write('diaSugerido: $diaSugerido, ')
          ..write('activo: $activo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OcurrenciasChecklistTable extends OcurrenciasChecklist
    with TableInfo<$OcurrenciasChecklistTable, OcurrenciaChecklist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OcurrenciasChecklistTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pagoRecurrenteIdMeta = const VerificationMeta('pagoRecurrenteId');
  @override
  late final GeneratedColumn<String> pagoRecurrenteId = GeneratedColumn<String>(
    'pago_recurrente_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES pagos_recurrentes (id)'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Periodo, String> periodo = GeneratedColumn<String>(
    'periodo',
    aliasedName,
    false,
    check: () => formatoPeriodo(periodo),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Periodo>($OcurrenciasChecklistTable.$converterperiodo);
  @override
  late final GeneratedColumnWithTypeConverter<EstadoOcurrencia, String> estado =
      GeneratedColumn<String>(
        'estado',
        aliasedName,
        false,
        check: () => soloCodigos(estado, EstadoOcurrencia.values),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EstadoOcurrencia>($OcurrenciasChecklistTable.$converterestado);
  static const VerificationMeta _movimientoIdMeta = const VerificationMeta('movimientoId');
  @override
  late final GeneratedColumn<String> movimientoId = GeneratedColumn<String>(
    'movimiento_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES movimientos (id)'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    pagoRecurrenteId,
    periodo,
    estado,
    movimientoId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ocurrencias_checklist';
  @override
  VerificationContext validateIntegrity(
    Insertable<OcurrenciaChecklist> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('pago_recurrente_id')) {
      context.handle(
        _pagoRecurrenteIdMeta,
        pagoRecurrenteId.isAcceptableOrUnknown(data['pago_recurrente_id']!, _pagoRecurrenteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pagoRecurrenteIdMeta);
    }
    if (data.containsKey('movimiento_id')) {
      context.handle(
        _movimientoIdMeta,
        movimientoId.isAcceptableOrUnknown(data['movimiento_id']!, _movimientoIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OcurrenciaChecklist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OcurrenciaChecklist(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      pagoRecurrenteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pago_recurrente_id'],
      )!,
      periodo: $OcurrenciasChecklistTable.$converterperiodo.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}periodo'])!,
      ),
      estado: $OcurrenciasChecklistTable.$converterestado.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}estado'])!,
      ),
      movimientoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movimiento_id'],
      ),
    );
  }

  @override
  $OcurrenciasChecklistTable createAlias(String alias) {
    return $OcurrenciasChecklistTable(attachedDatabase, alias);
  }

  static TypeConverter<Periodo, String> $converterperiodo = const ConvertidorPeriodo();
  static TypeConverter<EstadoOcurrencia, String> $converterestado = const ConvertidorCodigo(
    EstadoOcurrencia.values,
  );
}

class OcurrenciaChecklist extends DataClass implements Insertable<OcurrenciaChecklist> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String pagoRecurrenteId;
  final Periodo periodo;
  final EstadoOcurrencia estado;
  final String? movimientoId;
  const OcurrenciaChecklist({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.pagoRecurrenteId,
    required this.periodo,
    required this.estado,
    this.movimientoId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['pago_recurrente_id'] = Variable<String>(pagoRecurrenteId);
    {
      map['periodo'] = Variable<String>(
        $OcurrenciasChecklistTable.$converterperiodo.toSql(periodo),
      );
    }
    {
      map['estado'] = Variable<String>($OcurrenciasChecklistTable.$converterestado.toSql(estado));
    }
    if (!nullToAbsent || movimientoId != null) {
      map['movimiento_id'] = Variable<String>(movimientoId);
    }
    return map;
  }

  OcurrenciasChecklistCompanion toCompanion(bool nullToAbsent) {
    return OcurrenciasChecklistCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      pagoRecurrenteId: Value(pagoRecurrenteId),
      periodo: Value(periodo),
      estado: Value(estado),
      movimientoId: movimientoId == null && nullToAbsent
          ? const Value.absent()
          : Value(movimientoId),
    );
  }

  factory OcurrenciaChecklist.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OcurrenciaChecklist(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      pagoRecurrenteId: serializer.fromJson<String>(json['pagoRecurrenteId']),
      periodo: serializer.fromJson<Periodo>(json['periodo']),
      estado: serializer.fromJson<EstadoOcurrencia>(json['estado']),
      movimientoId: serializer.fromJson<String?>(json['movimientoId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'pagoRecurrenteId': serializer.toJson<String>(pagoRecurrenteId),
      'periodo': serializer.toJson<Periodo>(periodo),
      'estado': serializer.toJson<EstadoOcurrencia>(estado),
      'movimientoId': serializer.toJson<String?>(movimientoId),
    };
  }

  OcurrenciaChecklist copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? pagoRecurrenteId,
    Periodo? periodo,
    EstadoOcurrencia? estado,
    Value<String?> movimientoId = const Value.absent(),
  }) => OcurrenciaChecklist(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    pagoRecurrenteId: pagoRecurrenteId ?? this.pagoRecurrenteId,
    periodo: periodo ?? this.periodo,
    estado: estado ?? this.estado,
    movimientoId: movimientoId.present ? movimientoId.value : this.movimientoId,
  );
  OcurrenciaChecklist copyWithCompanion(OcurrenciasChecklistCompanion data) {
    return OcurrenciaChecklist(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      pagoRecurrenteId: data.pagoRecurrenteId.present
          ? data.pagoRecurrenteId.value
          : this.pagoRecurrenteId,
      periodo: data.periodo.present ? data.periodo.value : this.periodo,
      estado: data.estado.present ? data.estado.value : this.estado,
      movimientoId: data.movimientoId.present ? data.movimientoId.value : this.movimientoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OcurrenciaChecklist(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('pagoRecurrenteId: $pagoRecurrenteId, ')
          ..write('periodo: $periodo, ')
          ..write('estado: $estado, ')
          ..write('movimientoId: $movimientoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    pagoRecurrenteId,
    periodo,
    estado,
    movimientoId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OcurrenciaChecklist &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.pagoRecurrenteId == this.pagoRecurrenteId &&
          other.periodo == this.periodo &&
          other.estado == this.estado &&
          other.movimientoId == this.movimientoId);
}

class OcurrenciasChecklistCompanion extends UpdateCompanion<OcurrenciaChecklist> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> pagoRecurrenteId;
  final Value<Periodo> periodo;
  final Value<EstadoOcurrencia> estado;
  final Value<String?> movimientoId;
  final Value<int> rowid;
  const OcurrenciasChecklistCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.pagoRecurrenteId = const Value.absent(),
    this.periodo = const Value.absent(),
    this.estado = const Value.absent(),
    this.movimientoId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OcurrenciasChecklistCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String pagoRecurrenteId,
    required Periodo periodo,
    required EstadoOcurrencia estado,
    this.movimientoId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       pagoRecurrenteId = Value(pagoRecurrenteId),
       periodo = Value(periodo),
       estado = Value(estado);
  static Insertable<OcurrenciaChecklist> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? pagoRecurrenteId,
    Expression<String>? periodo,
    Expression<String>? estado,
    Expression<String>? movimientoId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (pagoRecurrenteId != null) 'pago_recurrente_id': pagoRecurrenteId,
      if (periodo != null) 'periodo': periodo,
      if (estado != null) 'estado': estado,
      if (movimientoId != null) 'movimiento_id': movimientoId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OcurrenciasChecklistCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? pagoRecurrenteId,
    Value<Periodo>? periodo,
    Value<EstadoOcurrencia>? estado,
    Value<String?>? movimientoId,
    Value<int>? rowid,
  }) {
    return OcurrenciasChecklistCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      pagoRecurrenteId: pagoRecurrenteId ?? this.pagoRecurrenteId,
      periodo: periodo ?? this.periodo,
      estado: estado ?? this.estado,
      movimientoId: movimientoId ?? this.movimientoId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (pagoRecurrenteId.present) {
      map['pago_recurrente_id'] = Variable<String>(pagoRecurrenteId.value);
    }
    if (periodo.present) {
      map['periodo'] = Variable<String>(
        $OcurrenciasChecklistTable.$converterperiodo.toSql(periodo.value),
      );
    }
    if (estado.present) {
      map['estado'] = Variable<String>(
        $OcurrenciasChecklistTable.$converterestado.toSql(estado.value),
      );
    }
    if (movimientoId.present) {
      map['movimiento_id'] = Variable<String>(movimientoId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OcurrenciasChecklistCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('pagoRecurrenteId: $pagoRecurrenteId, ')
          ..write('periodo: $periodo, ')
          ..write('estado: $estado, ')
          ..write('movimientoId: $movimientoId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ComprasDiferidasTable extends ComprasDiferidas
    with TableInfo<$ComprasDiferidasTable, CompraDiferida> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ComprasDiferidasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movimientoIdMeta = const VerificationMeta('movimientoId');
  @override
  late final GeneratedColumn<String> movimientoId = GeneratedColumn<String>(
    'movimiento_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES movimientos (id)'),
  );
  static const VerificationMeta _cuentaTarjetaIdMeta = const VerificationMeta('cuentaTarjetaId');
  @override
  late final GeneratedColumn<String> cuentaTarjetaId = GeneratedColumn<String>(
    'cuenta_tarjeta_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuentas (id)'),
  );
  static const VerificationMeta _numeroCuotasMeta = const VerificationMeta('numeroCuotas');
  @override
  late final GeneratedColumn<int> numeroCuotas = GeneratedColumn<int>(
    'numero_cuotas',
    aliasedName,
    false,
    check: () => ComparableExpr(numeroCuotas).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Tasa, int> tasaAnualPpm = GeneratedColumn<int>(
    'tasa_anual_ppm',
    aliasedName,
    false,
    check: () => ComparableExpr(tasaAnualPpm).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  ).withConverter<Tasa>($ComprasDiferidasTable.$convertertasaAnualPpm);
  @override
  late final GeneratedColumnWithTypeConverter<Periodo, String> primerCiclo =
      GeneratedColumn<String>(
        'primer_ciclo',
        aliasedName,
        false,
        check: () => formatoPeriodo(primerCiclo),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Periodo>($ComprasDiferidasTable.$converterprimerCiclo);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    movimientoId,
    cuentaTarjetaId,
    numeroCuotas,
    tasaAnualPpm,
    primerCiclo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'compras_diferidas';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompraDiferida> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('movimiento_id')) {
      context.handle(
        _movimientoIdMeta,
        movimientoId.isAcceptableOrUnknown(data['movimiento_id']!, _movimientoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_movimientoIdMeta);
    }
    if (data.containsKey('cuenta_tarjeta_id')) {
      context.handle(
        _cuentaTarjetaIdMeta,
        cuentaTarjetaId.isAcceptableOrUnknown(data['cuenta_tarjeta_id']!, _cuentaTarjetaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cuentaTarjetaIdMeta);
    }
    if (data.containsKey('numero_cuotas')) {
      context.handle(
        _numeroCuotasMeta,
        numeroCuotas.isAcceptableOrUnknown(data['numero_cuotas']!, _numeroCuotasMeta),
      );
    } else if (isInserting) {
      context.missing(_numeroCuotasMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CompraDiferida map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompraDiferida(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      movimientoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movimiento_id'],
      )!,
      cuentaTarjetaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_tarjeta_id'],
      )!,
      numeroCuotas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}numero_cuotas'],
      )!,
      tasaAnualPpm: $ComprasDiferidasTable.$convertertasaAnualPpm.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}tasa_anual_ppm'],
        )!,
      ),
      primerCiclo: $ComprasDiferidasTable.$converterprimerCiclo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}primer_ciclo'],
        )!,
      ),
    );
  }

  @override
  $ComprasDiferidasTable createAlias(String alias) {
    return $ComprasDiferidasTable(attachedDatabase, alias);
  }

  static TypeConverter<Tasa, int> $convertertasaAnualPpm = const ConvertidorTasa();
  static TypeConverter<Periodo, String> $converterprimerCiclo = const ConvertidorPeriodo();
}

class CompraDiferida extends DataClass implements Insertable<CompraDiferida> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String movimientoId;
  final String cuentaTarjetaId;
  final int numeroCuotas;
  final Tasa tasaAnualPpm;

  /// Ciclo de la tarjeta (mes de su fecha de corte) en que cae la primera cuota.
  final Periodo primerCiclo;
  const CompraDiferida({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.movimientoId,
    required this.cuentaTarjetaId,
    required this.numeroCuotas,
    required this.tasaAnualPpm,
    required this.primerCiclo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['movimiento_id'] = Variable<String>(movimientoId);
    map['cuenta_tarjeta_id'] = Variable<String>(cuentaTarjetaId);
    map['numero_cuotas'] = Variable<int>(numeroCuotas);
    {
      map['tasa_anual_ppm'] = Variable<int>(
        $ComprasDiferidasTable.$convertertasaAnualPpm.toSql(tasaAnualPpm),
      );
    }
    {
      map['primer_ciclo'] = Variable<String>(
        $ComprasDiferidasTable.$converterprimerCiclo.toSql(primerCiclo),
      );
    }
    return map;
  }

  ComprasDiferidasCompanion toCompanion(bool nullToAbsent) {
    return ComprasDiferidasCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      movimientoId: Value(movimientoId),
      cuentaTarjetaId: Value(cuentaTarjetaId),
      numeroCuotas: Value(numeroCuotas),
      tasaAnualPpm: Value(tasaAnualPpm),
      primerCiclo: Value(primerCiclo),
    );
  }

  factory CompraDiferida.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompraDiferida(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      movimientoId: serializer.fromJson<String>(json['movimientoId']),
      cuentaTarjetaId: serializer.fromJson<String>(json['cuentaTarjetaId']),
      numeroCuotas: serializer.fromJson<int>(json['numeroCuotas']),
      tasaAnualPpm: serializer.fromJson<Tasa>(json['tasaAnualPpm']),
      primerCiclo: serializer.fromJson<Periodo>(json['primerCiclo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'movimientoId': serializer.toJson<String>(movimientoId),
      'cuentaTarjetaId': serializer.toJson<String>(cuentaTarjetaId),
      'numeroCuotas': serializer.toJson<int>(numeroCuotas),
      'tasaAnualPpm': serializer.toJson<Tasa>(tasaAnualPpm),
      'primerCiclo': serializer.toJson<Periodo>(primerCiclo),
    };
  }

  CompraDiferida copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? movimientoId,
    String? cuentaTarjetaId,
    int? numeroCuotas,
    Tasa? tasaAnualPpm,
    Periodo? primerCiclo,
  }) => CompraDiferida(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    movimientoId: movimientoId ?? this.movimientoId,
    cuentaTarjetaId: cuentaTarjetaId ?? this.cuentaTarjetaId,
    numeroCuotas: numeroCuotas ?? this.numeroCuotas,
    tasaAnualPpm: tasaAnualPpm ?? this.tasaAnualPpm,
    primerCiclo: primerCiclo ?? this.primerCiclo,
  );
  CompraDiferida copyWithCompanion(ComprasDiferidasCompanion data) {
    return CompraDiferida(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      movimientoId: data.movimientoId.present ? data.movimientoId.value : this.movimientoId,
      cuentaTarjetaId: data.cuentaTarjetaId.present
          ? data.cuentaTarjetaId.value
          : this.cuentaTarjetaId,
      numeroCuotas: data.numeroCuotas.present ? data.numeroCuotas.value : this.numeroCuotas,
      tasaAnualPpm: data.tasaAnualPpm.present ? data.tasaAnualPpm.value : this.tasaAnualPpm,
      primerCiclo: data.primerCiclo.present ? data.primerCiclo.value : this.primerCiclo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompraDiferida(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('movimientoId: $movimientoId, ')
          ..write('cuentaTarjetaId: $cuentaTarjetaId, ')
          ..write('numeroCuotas: $numeroCuotas, ')
          ..write('tasaAnualPpm: $tasaAnualPpm, ')
          ..write('primerCiclo: $primerCiclo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    movimientoId,
    cuentaTarjetaId,
    numeroCuotas,
    tasaAnualPpm,
    primerCiclo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompraDiferida &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.movimientoId == this.movimientoId &&
          other.cuentaTarjetaId == this.cuentaTarjetaId &&
          other.numeroCuotas == this.numeroCuotas &&
          other.tasaAnualPpm == this.tasaAnualPpm &&
          other.primerCiclo == this.primerCiclo);
}

class ComprasDiferidasCompanion extends UpdateCompanion<CompraDiferida> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> movimientoId;
  final Value<String> cuentaTarjetaId;
  final Value<int> numeroCuotas;
  final Value<Tasa> tasaAnualPpm;
  final Value<Periodo> primerCiclo;
  final Value<int> rowid;
  const ComprasDiferidasCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.movimientoId = const Value.absent(),
    this.cuentaTarjetaId = const Value.absent(),
    this.numeroCuotas = const Value.absent(),
    this.tasaAnualPpm = const Value.absent(),
    this.primerCiclo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ComprasDiferidasCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String movimientoId,
    required String cuentaTarjetaId,
    required int numeroCuotas,
    this.tasaAnualPpm = const Value.absent(),
    required Periodo primerCiclo,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       movimientoId = Value(movimientoId),
       cuentaTarjetaId = Value(cuentaTarjetaId),
       numeroCuotas = Value(numeroCuotas),
       primerCiclo = Value(primerCiclo);
  static Insertable<CompraDiferida> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? movimientoId,
    Expression<String>? cuentaTarjetaId,
    Expression<int>? numeroCuotas,
    Expression<int>? tasaAnualPpm,
    Expression<String>? primerCiclo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (movimientoId != null) 'movimiento_id': movimientoId,
      if (cuentaTarjetaId != null) 'cuenta_tarjeta_id': cuentaTarjetaId,
      if (numeroCuotas != null) 'numero_cuotas': numeroCuotas,
      if (tasaAnualPpm != null) 'tasa_anual_ppm': tasaAnualPpm,
      if (primerCiclo != null) 'primer_ciclo': primerCiclo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ComprasDiferidasCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? movimientoId,
    Value<String>? cuentaTarjetaId,
    Value<int>? numeroCuotas,
    Value<Tasa>? tasaAnualPpm,
    Value<Periodo>? primerCiclo,
    Value<int>? rowid,
  }) {
    return ComprasDiferidasCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      movimientoId: movimientoId ?? this.movimientoId,
      cuentaTarjetaId: cuentaTarjetaId ?? this.cuentaTarjetaId,
      numeroCuotas: numeroCuotas ?? this.numeroCuotas,
      tasaAnualPpm: tasaAnualPpm ?? this.tasaAnualPpm,
      primerCiclo: primerCiclo ?? this.primerCiclo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (movimientoId.present) {
      map['movimiento_id'] = Variable<String>(movimientoId.value);
    }
    if (cuentaTarjetaId.present) {
      map['cuenta_tarjeta_id'] = Variable<String>(cuentaTarjetaId.value);
    }
    if (numeroCuotas.present) {
      map['numero_cuotas'] = Variable<int>(numeroCuotas.value);
    }
    if (tasaAnualPpm.present) {
      map['tasa_anual_ppm'] = Variable<int>(
        $ComprasDiferidasTable.$convertertasaAnualPpm.toSql(tasaAnualPpm.value),
      );
    }
    if (primerCiclo.present) {
      map['primer_ciclo'] = Variable<String>(
        $ComprasDiferidasTable.$converterprimerCiclo.toSql(primerCiclo.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ComprasDiferidasCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('movimientoId: $movimientoId, ')
          ..write('cuentaTarjetaId: $cuentaTarjetaId, ')
          ..write('numeroCuotas: $numeroCuotas, ')
          ..write('tasaAnualPpm: $tasaAnualPpm, ')
          ..write('primerCiclo: $primerCiclo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MovimientosTable extends Movimientos with TableInfo<$MovimientosTable, Movimiento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovimientosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _libroIdMeta = const VerificationMeta('libroId');
  @override
  late final GeneratedColumn<String> libroId = GeneratedColumn<String>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES libros (id)'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoMovimiento, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        check: () => soloCodigos(tipo, TipoMovimiento.values),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoMovimiento>($MovimientosTable.$convertertipo);
  @override
  late final GeneratedColumnWithTypeConverter<Fecha, String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    check: () => formatoFecha(fecha),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Fecha>($MovimientosTable.$converterfecha);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    check: () =>
        ComparableExpr(monto).isBiggerThanValue(0) | tipo.equals(TipoMovimiento.ajuste.codigo),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($MovimientosTable.$convertermonto);
  static const VerificationMeta _cuentaOrigenIdMeta = const VerificationMeta('cuentaOrigenId');
  @override
  late final GeneratedColumn<String> cuentaOrigenId = GeneratedColumn<String>(
    'cuenta_origen_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuentas (id)'),
  );
  static const VerificationMeta _cuentaDestinoIdMeta = const VerificationMeta('cuentaDestinoId');
  @override
  late final GeneratedColumn<String> cuentaDestinoId = GeneratedColumn<String>(
    'cuenta_destino_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuentas (id)'),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta('categoriaId');
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES categorias (id)'),
  );
  static const VerificationMeta _perfilIdMeta = const VerificationMeta('perfilId');
  @override
  late final GeneratedColumn<String> perfilId = GeneratedColumn<String>(
    'perfil_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES perfiles (id)'),
  );
  static const VerificationMeta _personaIdMeta = const VerificationMeta('personaId');
  @override
  late final GeneratedColumn<String> personaId = GeneratedColumn<String>(
    'persona_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES personas (id)'),
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cuotaPrestamoIdMeta = const VerificationMeta('cuotaPrestamoId');
  @override
  late final GeneratedColumn<String> cuotaPrestamoId = GeneratedColumn<String>(
    'cuota_prestamo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuotas_prestamo (id)'),
  );
  static const VerificationMeta _compraDiferidaIdMeta = const VerificationMeta('compraDiferidaId');
  @override
  late final GeneratedColumn<String> compraDiferidaId = GeneratedColumn<String>(
    'compra_diferida_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES compras_diferidas (id)'),
  );
  static const VerificationMeta _ocurrenciaChecklistIdMeta = const VerificationMeta(
    'ocurrenciaChecklistId',
  );
  @override
  late final GeneratedColumn<String> ocurrenciaChecklistId = GeneratedColumn<String>(
    'ocurrencia_checklist_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES ocurrencias_checklist (id)'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    tipo,
    fecha,
    monto,
    cuentaOrigenId,
    cuentaDestinoId,
    categoriaId,
    perfilId,
    personaId,
    nota,
    cuotaPrestamoId,
    compraDiferidaId,
    ocurrenciaChecklistId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movimientos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Movimiento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('libro_id')) {
      context.handle(_libroIdMeta, libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta));
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('cuenta_origen_id')) {
      context.handle(
        _cuentaOrigenIdMeta,
        cuentaOrigenId.isAcceptableOrUnknown(data['cuenta_origen_id']!, _cuentaOrigenIdMeta),
      );
    }
    if (data.containsKey('cuenta_destino_id')) {
      context.handle(
        _cuentaDestinoIdMeta,
        cuentaDestinoId.isAcceptableOrUnknown(data['cuenta_destino_id']!, _cuentaDestinoIdMeta),
      );
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(data['categoria_id']!, _categoriaIdMeta),
      );
    }
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    }
    if (data.containsKey('persona_id')) {
      context.handle(
        _personaIdMeta,
        personaId.isAcceptableOrUnknown(data['persona_id']!, _personaIdMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(_notaMeta, nota.isAcceptableOrUnknown(data['nota']!, _notaMeta));
    }
    if (data.containsKey('cuota_prestamo_id')) {
      context.handle(
        _cuotaPrestamoIdMeta,
        cuotaPrestamoId.isAcceptableOrUnknown(data['cuota_prestamo_id']!, _cuotaPrestamoIdMeta),
      );
    }
    if (data.containsKey('compra_diferida_id')) {
      context.handle(
        _compraDiferidaIdMeta,
        compraDiferidaId.isAcceptableOrUnknown(data['compra_diferida_id']!, _compraDiferidaIdMeta),
      );
    }
    if (data.containsKey('ocurrencia_checklist_id')) {
      context.handle(
        _ocurrenciaChecklistIdMeta,
        ocurrenciaChecklistId.isAcceptableOrUnknown(
          data['ocurrencia_checklist_id']!,
          _ocurrenciaChecklistIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Movimiento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Movimiento(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libro_id'],
      )!,
      tipo: $MovimientosTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      ),
      fecha: $MovimientosTable.$converterfecha.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}fecha'])!,
      ),
      monto: $MovimientosTable.$convertermonto.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}monto'])!,
      ),
      cuentaOrigenId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_origen_id'],
      ),
      cuentaDestinoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_destino_id'],
      ),
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      ),
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_id'],
      ),
      personaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}persona_id'],
      ),
      nota: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}nota']),
      cuotaPrestamoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuota_prestamo_id'],
      ),
      compraDiferidaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}compra_diferida_id'],
      ),
      ocurrenciaChecklistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ocurrencia_checklist_id'],
      ),
    );
  }

  @override
  $MovimientosTable createAlias(String alias) {
    return $MovimientosTable(attachedDatabase, alias);
  }

  static TypeConverter<TipoMovimiento, String> $convertertipo = const ConvertidorCodigo(
    TipoMovimiento.values,
  );
  static TypeConverter<Fecha, String> $converterfecha = const ConvertidorFecha();
  static TypeConverter<Dinero, int> $convertermonto = const ConvertidorDinero();
}

class Movimiento extends DataClass implements Insertable<Movimiento> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String libroId;
  final TipoMovimiento tipo;
  final Fecha fecha;

  /// Siempre positivo; el tipo decide la dirección. Solo un `ajuste` puede ser negativo (baja el
  /// saldo de la cuenta).
  final Dinero monto;
  final String? cuentaOrigenId;
  final String? cuentaDestinoId;
  final String? categoriaId;
  final String? perfilId;
  final String? personaId;
  final String? nota;
  final String? cuotaPrestamoId;
  final String? compraDiferidaId;
  final String? ocurrenciaChecklistId;
  const Movimiento({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.libroId,
    required this.tipo,
    required this.fecha,
    required this.monto,
    this.cuentaOrigenId,
    this.cuentaDestinoId,
    this.categoriaId,
    this.perfilId,
    this.personaId,
    this.nota,
    this.cuotaPrestamoId,
    this.compraDiferidaId,
    this.ocurrenciaChecklistId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['libro_id'] = Variable<String>(libroId);
    {
      map['tipo'] = Variable<String>($MovimientosTable.$convertertipo.toSql(tipo));
    }
    {
      map['fecha'] = Variable<String>($MovimientosTable.$converterfecha.toSql(fecha));
    }
    {
      map['monto'] = Variable<int>($MovimientosTable.$convertermonto.toSql(monto));
    }
    if (!nullToAbsent || cuentaOrigenId != null) {
      map['cuenta_origen_id'] = Variable<String>(cuentaOrigenId);
    }
    if (!nullToAbsent || cuentaDestinoId != null) {
      map['cuenta_destino_id'] = Variable<String>(cuentaDestinoId);
    }
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<String>(categoriaId);
    }
    if (!nullToAbsent || perfilId != null) {
      map['perfil_id'] = Variable<String>(perfilId);
    }
    if (!nullToAbsent || personaId != null) {
      map['persona_id'] = Variable<String>(personaId);
    }
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    if (!nullToAbsent || cuotaPrestamoId != null) {
      map['cuota_prestamo_id'] = Variable<String>(cuotaPrestamoId);
    }
    if (!nullToAbsent || compraDiferidaId != null) {
      map['compra_diferida_id'] = Variable<String>(compraDiferidaId);
    }
    if (!nullToAbsent || ocurrenciaChecklistId != null) {
      map['ocurrencia_checklist_id'] = Variable<String>(ocurrenciaChecklistId);
    }
    return map;
  }

  MovimientosCompanion toCompanion(bool nullToAbsent) {
    return MovimientosCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      libroId: Value(libroId),
      tipo: Value(tipo),
      fecha: Value(fecha),
      monto: Value(monto),
      cuentaOrigenId: cuentaOrigenId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaOrigenId),
      cuentaDestinoId: cuentaDestinoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuentaDestinoId),
      categoriaId: categoriaId == null && nullToAbsent ? const Value.absent() : Value(categoriaId),
      perfilId: perfilId == null && nullToAbsent ? const Value.absent() : Value(perfilId),
      personaId: personaId == null && nullToAbsent ? const Value.absent() : Value(personaId),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
      cuotaPrestamoId: cuotaPrestamoId == null && nullToAbsent
          ? const Value.absent()
          : Value(cuotaPrestamoId),
      compraDiferidaId: compraDiferidaId == null && nullToAbsent
          ? const Value.absent()
          : Value(compraDiferidaId),
      ocurrenciaChecklistId: ocurrenciaChecklistId == null && nullToAbsent
          ? const Value.absent()
          : Value(ocurrenciaChecklistId),
    );
  }

  factory Movimiento.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Movimiento(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      libroId: serializer.fromJson<String>(json['libroId']),
      tipo: serializer.fromJson<TipoMovimiento>(json['tipo']),
      fecha: serializer.fromJson<Fecha>(json['fecha']),
      monto: serializer.fromJson<Dinero>(json['monto']),
      cuentaOrigenId: serializer.fromJson<String?>(json['cuentaOrigenId']),
      cuentaDestinoId: serializer.fromJson<String?>(json['cuentaDestinoId']),
      categoriaId: serializer.fromJson<String?>(json['categoriaId']),
      perfilId: serializer.fromJson<String?>(json['perfilId']),
      personaId: serializer.fromJson<String?>(json['personaId']),
      nota: serializer.fromJson<String?>(json['nota']),
      cuotaPrestamoId: serializer.fromJson<String?>(json['cuotaPrestamoId']),
      compraDiferidaId: serializer.fromJson<String?>(json['compraDiferidaId']),
      ocurrenciaChecklistId: serializer.fromJson<String?>(json['ocurrenciaChecklistId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'libroId': serializer.toJson<String>(libroId),
      'tipo': serializer.toJson<TipoMovimiento>(tipo),
      'fecha': serializer.toJson<Fecha>(fecha),
      'monto': serializer.toJson<Dinero>(monto),
      'cuentaOrigenId': serializer.toJson<String?>(cuentaOrigenId),
      'cuentaDestinoId': serializer.toJson<String?>(cuentaDestinoId),
      'categoriaId': serializer.toJson<String?>(categoriaId),
      'perfilId': serializer.toJson<String?>(perfilId),
      'personaId': serializer.toJson<String?>(personaId),
      'nota': serializer.toJson<String?>(nota),
      'cuotaPrestamoId': serializer.toJson<String?>(cuotaPrestamoId),
      'compraDiferidaId': serializer.toJson<String?>(compraDiferidaId),
      'ocurrenciaChecklistId': serializer.toJson<String?>(ocurrenciaChecklistId),
    };
  }

  Movimiento copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? libroId,
    TipoMovimiento? tipo,
    Fecha? fecha,
    Dinero? monto,
    Value<String?> cuentaOrigenId = const Value.absent(),
    Value<String?> cuentaDestinoId = const Value.absent(),
    Value<String?> categoriaId = const Value.absent(),
    Value<String?> perfilId = const Value.absent(),
    Value<String?> personaId = const Value.absent(),
    Value<String?> nota = const Value.absent(),
    Value<String?> cuotaPrestamoId = const Value.absent(),
    Value<String?> compraDiferidaId = const Value.absent(),
    Value<String?> ocurrenciaChecklistId = const Value.absent(),
  }) => Movimiento(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    libroId: libroId ?? this.libroId,
    tipo: tipo ?? this.tipo,
    fecha: fecha ?? this.fecha,
    monto: monto ?? this.monto,
    cuentaOrigenId: cuentaOrigenId.present ? cuentaOrigenId.value : this.cuentaOrigenId,
    cuentaDestinoId: cuentaDestinoId.present ? cuentaDestinoId.value : this.cuentaDestinoId,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    perfilId: perfilId.present ? perfilId.value : this.perfilId,
    personaId: personaId.present ? personaId.value : this.personaId,
    nota: nota.present ? nota.value : this.nota,
    cuotaPrestamoId: cuotaPrestamoId.present ? cuotaPrestamoId.value : this.cuotaPrestamoId,
    compraDiferidaId: compraDiferidaId.present ? compraDiferidaId.value : this.compraDiferidaId,
    ocurrenciaChecklistId: ocurrenciaChecklistId.present
        ? ocurrenciaChecklistId.value
        : this.ocurrenciaChecklistId,
  );
  Movimiento copyWithCompanion(MovimientosCompanion data) {
    return Movimiento(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      monto: data.monto.present ? data.monto.value : this.monto,
      cuentaOrigenId: data.cuentaOrigenId.present ? data.cuentaOrigenId.value : this.cuentaOrigenId,
      cuentaDestinoId: data.cuentaDestinoId.present
          ? data.cuentaDestinoId.value
          : this.cuentaDestinoId,
      categoriaId: data.categoriaId.present ? data.categoriaId.value : this.categoriaId,
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      personaId: data.personaId.present ? data.personaId.value : this.personaId,
      nota: data.nota.present ? data.nota.value : this.nota,
      cuotaPrestamoId: data.cuotaPrestamoId.present
          ? data.cuotaPrestamoId.value
          : this.cuotaPrestamoId,
      compraDiferidaId: data.compraDiferidaId.present
          ? data.compraDiferidaId.value
          : this.compraDiferidaId,
      ocurrenciaChecklistId: data.ocurrenciaChecklistId.present
          ? data.ocurrenciaChecklistId.value
          : this.ocurrenciaChecklistId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Movimiento(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('tipo: $tipo, ')
          ..write('fecha: $fecha, ')
          ..write('monto: $monto, ')
          ..write('cuentaOrigenId: $cuentaOrigenId, ')
          ..write('cuentaDestinoId: $cuentaDestinoId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('perfilId: $perfilId, ')
          ..write('personaId: $personaId, ')
          ..write('nota: $nota, ')
          ..write('cuotaPrestamoId: $cuotaPrestamoId, ')
          ..write('compraDiferidaId: $compraDiferidaId, ')
          ..write('ocurrenciaChecklistId: $ocurrenciaChecklistId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    libroId,
    tipo,
    fecha,
    monto,
    cuentaOrigenId,
    cuentaDestinoId,
    categoriaId,
    perfilId,
    personaId,
    nota,
    cuotaPrestamoId,
    compraDiferidaId,
    ocurrenciaChecklistId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Movimiento &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.libroId == this.libroId &&
          other.tipo == this.tipo &&
          other.fecha == this.fecha &&
          other.monto == this.monto &&
          other.cuentaOrigenId == this.cuentaOrigenId &&
          other.cuentaDestinoId == this.cuentaDestinoId &&
          other.categoriaId == this.categoriaId &&
          other.perfilId == this.perfilId &&
          other.personaId == this.personaId &&
          other.nota == this.nota &&
          other.cuotaPrestamoId == this.cuotaPrestamoId &&
          other.compraDiferidaId == this.compraDiferidaId &&
          other.ocurrenciaChecklistId == this.ocurrenciaChecklistId);
}

class MovimientosCompanion extends UpdateCompanion<Movimiento> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> libroId;
  final Value<TipoMovimiento> tipo;
  final Value<Fecha> fecha;
  final Value<Dinero> monto;
  final Value<String?> cuentaOrigenId;
  final Value<String?> cuentaDestinoId;
  final Value<String?> categoriaId;
  final Value<String?> perfilId;
  final Value<String?> personaId;
  final Value<String?> nota;
  final Value<String?> cuotaPrestamoId;
  final Value<String?> compraDiferidaId;
  final Value<String?> ocurrenciaChecklistId;
  final Value<int> rowid;
  const MovimientosCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.libroId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.fecha = const Value.absent(),
    this.monto = const Value.absent(),
    this.cuentaOrigenId = const Value.absent(),
    this.cuentaDestinoId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.personaId = const Value.absent(),
    this.nota = const Value.absent(),
    this.cuotaPrestamoId = const Value.absent(),
    this.compraDiferidaId = const Value.absent(),
    this.ocurrenciaChecklistId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MovimientosCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String libroId,
    required TipoMovimiento tipo,
    required Fecha fecha,
    required Dinero monto,
    this.cuentaOrigenId = const Value.absent(),
    this.cuentaDestinoId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.personaId = const Value.absent(),
    this.nota = const Value.absent(),
    this.cuotaPrestamoId = const Value.absent(),
    this.compraDiferidaId = const Value.absent(),
    this.ocurrenciaChecklistId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       libroId = Value(libroId),
       tipo = Value(tipo),
       fecha = Value(fecha),
       monto = Value(monto);
  static Insertable<Movimiento> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? libroId,
    Expression<String>? tipo,
    Expression<String>? fecha,
    Expression<int>? monto,
    Expression<String>? cuentaOrigenId,
    Expression<String>? cuentaDestinoId,
    Expression<String>? categoriaId,
    Expression<String>? perfilId,
    Expression<String>? personaId,
    Expression<String>? nota,
    Expression<String>? cuotaPrestamoId,
    Expression<String>? compraDiferidaId,
    Expression<String>? ocurrenciaChecklistId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (libroId != null) 'libro_id': libroId,
      if (tipo != null) 'tipo': tipo,
      if (fecha != null) 'fecha': fecha,
      if (monto != null) 'monto': monto,
      if (cuentaOrigenId != null) 'cuenta_origen_id': cuentaOrigenId,
      if (cuentaDestinoId != null) 'cuenta_destino_id': cuentaDestinoId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (perfilId != null) 'perfil_id': perfilId,
      if (personaId != null) 'persona_id': personaId,
      if (nota != null) 'nota': nota,
      if (cuotaPrestamoId != null) 'cuota_prestamo_id': cuotaPrestamoId,
      if (compraDiferidaId != null) 'compra_diferida_id': compraDiferidaId,
      if (ocurrenciaChecklistId != null) 'ocurrencia_checklist_id': ocurrenciaChecklistId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MovimientosCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? libroId,
    Value<TipoMovimiento>? tipo,
    Value<Fecha>? fecha,
    Value<Dinero>? monto,
    Value<String?>? cuentaOrigenId,
    Value<String?>? cuentaDestinoId,
    Value<String?>? categoriaId,
    Value<String?>? perfilId,
    Value<String?>? personaId,
    Value<String?>? nota,
    Value<String?>? cuotaPrestamoId,
    Value<String?>? compraDiferidaId,
    Value<String?>? ocurrenciaChecklistId,
    Value<int>? rowid,
  }) {
    return MovimientosCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      libroId: libroId ?? this.libroId,
      tipo: tipo ?? this.tipo,
      fecha: fecha ?? this.fecha,
      monto: monto ?? this.monto,
      cuentaOrigenId: cuentaOrigenId ?? this.cuentaOrigenId,
      cuentaDestinoId: cuentaDestinoId ?? this.cuentaDestinoId,
      categoriaId: categoriaId ?? this.categoriaId,
      perfilId: perfilId ?? this.perfilId,
      personaId: personaId ?? this.personaId,
      nota: nota ?? this.nota,
      cuotaPrestamoId: cuotaPrestamoId ?? this.cuotaPrestamoId,
      compraDiferidaId: compraDiferidaId ?? this.compraDiferidaId,
      ocurrenciaChecklistId: ocurrenciaChecklistId ?? this.ocurrenciaChecklistId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (libroId.present) {
      map['libro_id'] = Variable<String>(libroId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>($MovimientosTable.$convertertipo.toSql(tipo.value));
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>($MovimientosTable.$converterfecha.toSql(fecha.value));
    }
    if (monto.present) {
      map['monto'] = Variable<int>($MovimientosTable.$convertermonto.toSql(monto.value));
    }
    if (cuentaOrigenId.present) {
      map['cuenta_origen_id'] = Variable<String>(cuentaOrigenId.value);
    }
    if (cuentaDestinoId.present) {
      map['cuenta_destino_id'] = Variable<String>(cuentaDestinoId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (perfilId.present) {
      map['perfil_id'] = Variable<String>(perfilId.value);
    }
    if (personaId.present) {
      map['persona_id'] = Variable<String>(personaId.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    if (cuotaPrestamoId.present) {
      map['cuota_prestamo_id'] = Variable<String>(cuotaPrestamoId.value);
    }
    if (compraDiferidaId.present) {
      map['compra_diferida_id'] = Variable<String>(compraDiferidaId.value);
    }
    if (ocurrenciaChecklistId.present) {
      map['ocurrencia_checklist_id'] = Variable<String>(ocurrenciaChecklistId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovimientosCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('libroId: $libroId, ')
          ..write('tipo: $tipo, ')
          ..write('fecha: $fecha, ')
          ..write('monto: $monto, ')
          ..write('cuentaOrigenId: $cuentaOrigenId, ')
          ..write('cuentaDestinoId: $cuentaDestinoId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('perfilId: $perfilId, ')
          ..write('personaId: $personaId, ')
          ..write('nota: $nota, ')
          ..write('cuotaPrestamoId: $cuotaPrestamoId, ')
          ..write('compraDiferidaId: $compraDiferidaId, ')
          ..write('ocurrenciaChecklistId: $ocurrenciaChecklistId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AtajosTable extends Atajos with TableInfo<$AtajosTable, Atajo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AtajosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Dinero?, int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  ).withConverter<Dinero?>($AtajosTable.$convertermonton);
  static const VerificationMeta _libroIdMeta = const VerificationMeta('libroId');
  @override
  late final GeneratedColumn<String> libroId = GeneratedColumn<String>(
    'libro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES libros (id)'),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta('categoriaId');
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES categorias (id)'),
  );
  static const VerificationMeta _cuentaIdMeta = const VerificationMeta('cuentaId');
  @override
  late final GeneratedColumn<String> cuentaId = GeneratedColumn<String>(
    'cuenta_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES cuentas (id)'),
  );
  static const VerificationMeta _perfilIdMeta = const VerificationMeta('perfilId');
  @override
  late final GeneratedColumn<String> perfilId = GeneratedColumn<String>(
    'perfil_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES perfiles (id)'),
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    nombre,
    monto,
    libroId,
    categoriaId,
    cuentaId,
    perfilId,
    orden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'atajos';
  @override
  VerificationContext validateIntegrity(Insertable<Atajo> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('libro_id')) {
      context.handle(_libroIdMeta, libroId.isAcceptableOrUnknown(data['libro_id']!, _libroIdMeta));
    } else if (isInserting) {
      context.missing(_libroIdMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(data['categoria_id']!, _categoriaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('cuenta_id')) {
      context.handle(
        _cuentaIdMeta,
        cuentaId.isAcceptableOrUnknown(data['cuenta_id']!, _cuentaIdMeta),
      );
    }
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    }
    if (data.containsKey('orden')) {
      context.handle(_ordenMeta, orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Atajo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Atajo(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      monto: $AtajosTable.$convertermonton.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}monto']),
      ),
      libroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}libro_id'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      )!,
      cuentaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuenta_id'],
      ),
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_id'],
      ),
      orden: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}orden'])!,
    );
  }

  @override
  $AtajosTable createAlias(String alias) {
    return $AtajosTable(attachedDatabase, alias);
  }

  static TypeConverter<Dinero, int> $convertermonto = const ConvertidorDinero();
  static TypeConverter<Dinero?, int?> $convertermonton = NullAwareTypeConverter.wrap(
    $convertermonto,
  );
}

class Atajo extends DataClass implements Insertable<Atajo> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String nombre;

  /// Monto sugerido; `null` si el atajo solo llena categoría y cuenta.
  final Dinero? monto;
  final String libroId;
  final String categoriaId;
  final String? cuentaId;
  final String? perfilId;
  final int orden;
  const Atajo({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.nombre,
    this.monto,
    required this.libroId,
    required this.categoriaId,
    this.cuentaId,
    this.perfilId,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || monto != null) {
      map['monto'] = Variable<int>($AtajosTable.$convertermonton.toSql(monto));
    }
    map['libro_id'] = Variable<String>(libroId);
    map['categoria_id'] = Variable<String>(categoriaId);
    if (!nullToAbsent || cuentaId != null) {
      map['cuenta_id'] = Variable<String>(cuentaId);
    }
    if (!nullToAbsent || perfilId != null) {
      map['perfil_id'] = Variable<String>(perfilId);
    }
    map['orden'] = Variable<int>(orden);
    return map;
  }

  AtajosCompanion toCompanion(bool nullToAbsent) {
    return AtajosCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      nombre: Value(nombre),
      monto: monto == null && nullToAbsent ? const Value.absent() : Value(monto),
      libroId: Value(libroId),
      categoriaId: Value(categoriaId),
      cuentaId: cuentaId == null && nullToAbsent ? const Value.absent() : Value(cuentaId),
      perfilId: perfilId == null && nullToAbsent ? const Value.absent() : Value(perfilId),
      orden: Value(orden),
    );
  }

  factory Atajo.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Atajo(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      monto: serializer.fromJson<Dinero?>(json['monto']),
      libroId: serializer.fromJson<String>(json['libroId']),
      categoriaId: serializer.fromJson<String>(json['categoriaId']),
      cuentaId: serializer.fromJson<String?>(json['cuentaId']),
      perfilId: serializer.fromJson<String?>(json['perfilId']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'nombre': serializer.toJson<String>(nombre),
      'monto': serializer.toJson<Dinero?>(monto),
      'libroId': serializer.toJson<String>(libroId),
      'categoriaId': serializer.toJson<String>(categoriaId),
      'cuentaId': serializer.toJson<String?>(cuentaId),
      'perfilId': serializer.toJson<String?>(perfilId),
      'orden': serializer.toJson<int>(orden),
    };
  }

  Atajo copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? nombre,
    Value<Dinero?> monto = const Value.absent(),
    String? libroId,
    String? categoriaId,
    Value<String?> cuentaId = const Value.absent(),
    Value<String?> perfilId = const Value.absent(),
    int? orden,
  }) => Atajo(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    nombre: nombre ?? this.nombre,
    monto: monto.present ? monto.value : this.monto,
    libroId: libroId ?? this.libroId,
    categoriaId: categoriaId ?? this.categoriaId,
    cuentaId: cuentaId.present ? cuentaId.value : this.cuentaId,
    perfilId: perfilId.present ? perfilId.value : this.perfilId,
    orden: orden ?? this.orden,
  );
  Atajo copyWithCompanion(AtajosCompanion data) {
    return Atajo(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      monto: data.monto.present ? data.monto.value : this.monto,
      libroId: data.libroId.present ? data.libroId.value : this.libroId,
      categoriaId: data.categoriaId.present ? data.categoriaId.value : this.categoriaId,
      cuentaId: data.cuentaId.present ? data.cuentaId.value : this.cuentaId,
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Atajo(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('monto: $monto, ')
          ..write('libroId: $libroId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('perfilId: $perfilId, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    nombre,
    monto,
    libroId,
    categoriaId,
    cuentaId,
    perfilId,
    orden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Atajo &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.nombre == this.nombre &&
          other.monto == this.monto &&
          other.libroId == this.libroId &&
          other.categoriaId == this.categoriaId &&
          other.cuentaId == this.cuentaId &&
          other.perfilId == this.perfilId &&
          other.orden == this.orden);
}

class AtajosCompanion extends UpdateCompanion<Atajo> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> nombre;
  final Value<Dinero?> monto;
  final Value<String> libroId;
  final Value<String> categoriaId;
  final Value<String?> cuentaId;
  final Value<String?> perfilId;
  final Value<int> orden;
  final Value<int> rowid;
  const AtajosCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.monto = const Value.absent(),
    this.libroId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.cuentaId = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AtajosCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String nombre,
    this.monto = const Value.absent(),
    required String libroId,
    required String categoriaId,
    this.cuentaId = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       nombre = Value(nombre),
       libroId = Value(libroId),
       categoriaId = Value(categoriaId);
  static Insertable<Atajo> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? nombre,
    Expression<int>? monto,
    Expression<String>? libroId,
    Expression<String>? categoriaId,
    Expression<String>? cuentaId,
    Expression<String>? perfilId,
    Expression<int>? orden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (nombre != null) 'nombre': nombre,
      if (monto != null) 'monto': monto,
      if (libroId != null) 'libro_id': libroId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (cuentaId != null) 'cuenta_id': cuentaId,
      if (perfilId != null) 'perfil_id': perfilId,
      if (orden != null) 'orden': orden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AtajosCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? nombre,
    Value<Dinero?>? monto,
    Value<String>? libroId,
    Value<String>? categoriaId,
    Value<String?>? cuentaId,
    Value<String?>? perfilId,
    Value<int>? orden,
    Value<int>? rowid,
  }) {
    return AtajosCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      nombre: nombre ?? this.nombre,
      monto: monto ?? this.monto,
      libroId: libroId ?? this.libroId,
      categoriaId: categoriaId ?? this.categoriaId,
      cuentaId: cuentaId ?? this.cuentaId,
      perfilId: perfilId ?? this.perfilId,
      orden: orden ?? this.orden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (monto.present) {
      map['monto'] = Variable<int>($AtajosTable.$convertermonton.toSql(monto.value));
    }
    if (libroId.present) {
      map['libro_id'] = Variable<String>(libroId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (cuentaId.present) {
      map['cuenta_id'] = Variable<String>(cuentaId.value);
    }
    if (perfilId.present) {
      map['perfil_id'] = Variable<String>(perfilId.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AtajosCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('nombre: $nombre, ')
          ..write('monto: $monto, ')
          ..write('libroId: $libroId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('cuentaId: $cuentaId, ')
          ..write('perfilId: $perfilId, ')
          ..write('orden: $orden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RolesAnualesTable extends RolesAnuales with TableInfo<$RolesAnualesTable, RolAnual> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RolesAnualesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anioMeta = const VerificationMeta('anio');
  @override
  late final GeneratedColumn<int> anio = GeneratedColumn<int>(
    'anio',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> haber = GeneratedColumn<int>(
    'haber',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($RolesAnualesTable.$converterhaber);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> sbu = GeneratedColumn<int>(
    'sbu',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($RolesAnualesTable.$convertersbu);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    anio,
    haber,
    sbu,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'roles_anuales';
  @override
  VerificationContext validateIntegrity(Insertable<RolAnual> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('anio')) {
      context.handle(_anioMeta, anio.isAcceptableOrUnknown(data['anio']!, _anioMeta));
    } else if (isInserting) {
      context.missing(_anioMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RolAnual map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RolAnual(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      anio: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}anio'])!,
      haber: $RolesAnualesTable.$converterhaber.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}haber'])!,
      ),
      sbu: $RolesAnualesTable.$convertersbu.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}sbu'])!,
      ),
    );
  }

  @override
  $RolesAnualesTable createAlias(String alias) {
    return $RolesAnualesTable(attachedDatabase, alias);
  }

  static TypeConverter<Dinero, int> $converterhaber = const ConvertidorDinero();
  static TypeConverter<Dinero, int> $convertersbu = const ConvertidorDinero();
}

class RolAnual extends DataClass implements Insertable<RolAnual> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final int anio;
  final Dinero haber;

  /// Salario básico unificado que usa el rol de ese año.
  final Dinero sbu;
  const RolAnual({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.anio,
    required this.haber,
    required this.sbu,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['anio'] = Variable<int>(anio);
    {
      map['haber'] = Variable<int>($RolesAnualesTable.$converterhaber.toSql(haber));
    }
    {
      map['sbu'] = Variable<int>($RolesAnualesTable.$convertersbu.toSql(sbu));
    }
    return map;
  }

  RolesAnualesCompanion toCompanion(bool nullToAbsent) {
    return RolesAnualesCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      anio: Value(anio),
      haber: Value(haber),
      sbu: Value(sbu),
    );
  }

  factory RolAnual.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RolAnual(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      anio: serializer.fromJson<int>(json['anio']),
      haber: serializer.fromJson<Dinero>(json['haber']),
      sbu: serializer.fromJson<Dinero>(json['sbu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'anio': serializer.toJson<int>(anio),
      'haber': serializer.toJson<Dinero>(haber),
      'sbu': serializer.toJson<Dinero>(sbu),
    };
  }

  RolAnual copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    int? anio,
    Dinero? haber,
    Dinero? sbu,
  }) => RolAnual(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    anio: anio ?? this.anio,
    haber: haber ?? this.haber,
    sbu: sbu ?? this.sbu,
  );
  RolAnual copyWithCompanion(RolesAnualesCompanion data) {
    return RolAnual(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      anio: data.anio.present ? data.anio.value : this.anio,
      haber: data.haber.present ? data.haber.value : this.haber,
      sbu: data.sbu.present ? data.sbu.value : this.sbu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RolAnual(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('anio: $anio, ')
          ..write('haber: $haber, ')
          ..write('sbu: $sbu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, creadoEn, actualizadoEn, eliminadoEn, dispositivoId, anio, haber, sbu);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RolAnual &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.anio == this.anio &&
          other.haber == this.haber &&
          other.sbu == this.sbu);
}

class RolesAnualesCompanion extends UpdateCompanion<RolAnual> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<int> anio;
  final Value<Dinero> haber;
  final Value<Dinero> sbu;
  final Value<int> rowid;
  const RolesAnualesCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.anio = const Value.absent(),
    this.haber = const Value.absent(),
    this.sbu = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RolesAnualesCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required int anio,
    required Dinero haber,
    required Dinero sbu,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       anio = Value(anio),
       haber = Value(haber),
       sbu = Value(sbu);
  static Insertable<RolAnual> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<int>? anio,
    Expression<int>? haber,
    Expression<int>? sbu,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (anio != null) 'anio': anio,
      if (haber != null) 'haber': haber,
      if (sbu != null) 'sbu': sbu,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RolesAnualesCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<int>? anio,
    Value<Dinero>? haber,
    Value<Dinero>? sbu,
    Value<int>? rowid,
  }) {
    return RolesAnualesCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      anio: anio ?? this.anio,
      haber: haber ?? this.haber,
      sbu: sbu ?? this.sbu,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (anio.present) {
      map['anio'] = Variable<int>(anio.value);
    }
    if (haber.present) {
      map['haber'] = Variable<int>($RolesAnualesTable.$converterhaber.toSql(haber.value));
    }
    if (sbu.present) {
      map['sbu'] = Variable<int>($RolesAnualesTable.$convertersbu.toSql(sbu.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RolesAnualesCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('anio: $anio, ')
          ..write('haber: $haber, ')
          ..write('sbu: $sbu, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RolConceptosTable extends RolConceptos with TableInfo<$RolConceptosTable, RolConcepto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RolConceptosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rolIdMeta = const VerificationMeta('rolId');
  @override
  late final GeneratedColumn<String> rolId = GeneratedColumn<String>(
    'rol_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES roles_anuales (id)'),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoConceptoRol, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        check: () => soloCodigos(tipo, TipoConceptoRol.values),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoConceptoRol>($RolConceptosTable.$convertertipo);
  @override
  late final GeneratedColumnWithTypeConverter<BaseCalculoRol, String> baseCalculo =
      GeneratedColumn<String>(
        'base_calculo',
        aliasedName,
        false,
        check: () => soloCodigos(baseCalculo, BaseCalculoRol.values),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BaseCalculoRol>($RolConceptosTable.$converterbaseCalculo);
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _descontadoEnRolMeta = const VerificationMeta('descontadoEnRol');
  @override
  late final GeneratedColumn<bool> descontadoEnRol = GeneratedColumn<bool>(
    'descontado_en_rol',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("descontado_en_rol" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    rolId,
    nombre,
    tipo,
    baseCalculo,
    valor,
    descontadoEnRol,
    orden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rol_conceptos';
  @override
  VerificationContext validateIntegrity(
    Insertable<RolConcepto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('rol_id')) {
      context.handle(_rolIdMeta, rolId.isAcceptableOrUnknown(data['rol_id']!, _rolIdMeta));
    } else if (isInserting) {
      context.missing(_rolIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(_nombreMeta, nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta));
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(_valorMeta, valor.isAcceptableOrUnknown(data['valor']!, _valorMeta));
    }
    if (data.containsKey('descontado_en_rol')) {
      context.handle(
        _descontadoEnRolMeta,
        descontadoEnRol.isAcceptableOrUnknown(data['descontado_en_rol']!, _descontadoEnRolMeta),
      );
    }
    if (data.containsKey('orden')) {
      context.handle(_ordenMeta, orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RolConcepto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RolConcepto(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      rolId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rol_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: $RolConceptosTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}tipo'])!,
      ),
      baseCalculo: $RolConceptosTable.$converterbaseCalculo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}base_calculo'],
        )!,
      ),
      valor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}valor'])!,
      descontadoEnRol: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}descontado_en_rol'],
      )!,
      orden: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}orden'])!,
    );
  }

  @override
  $RolConceptosTable createAlias(String alias) {
    return $RolConceptosTable(attachedDatabase, alias);
  }

  static TypeConverter<TipoConceptoRol, String> $convertertipo = const ConvertidorCodigo(
    TipoConceptoRol.values,
  );
  static TypeConverter<BaseCalculoRol, String> $converterbaseCalculo = const ConvertidorCodigo(
    BaseCalculoRol.values,
  );
}

class RolConcepto extends DataClass implements Insertable<RolConcepto> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String rolId;
  final String nombre;
  final TipoConceptoRol tipo;
  final BaseCalculoRol baseCalculo;

  /// Centavos si la base es `fijo`; ppm si es `porcentaje_haber`; sin uso en las divisiones.
  final int valor;
  final bool descontadoEnRol;
  final int orden;
  const RolConcepto({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.rolId,
    required this.nombre,
    required this.tipo,
    required this.baseCalculo,
    required this.valor,
    required this.descontadoEnRol,
    required this.orden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['rol_id'] = Variable<String>(rolId);
    map['nombre'] = Variable<String>(nombre);
    {
      map['tipo'] = Variable<String>($RolConceptosTable.$convertertipo.toSql(tipo));
    }
    {
      map['base_calculo'] = Variable<String>(
        $RolConceptosTable.$converterbaseCalculo.toSql(baseCalculo),
      );
    }
    map['valor'] = Variable<int>(valor);
    map['descontado_en_rol'] = Variable<bool>(descontadoEnRol);
    map['orden'] = Variable<int>(orden);
    return map;
  }

  RolConceptosCompanion toCompanion(bool nullToAbsent) {
    return RolConceptosCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      rolId: Value(rolId),
      nombre: Value(nombre),
      tipo: Value(tipo),
      baseCalculo: Value(baseCalculo),
      valor: Value(valor),
      descontadoEnRol: Value(descontadoEnRol),
      orden: Value(orden),
    );
  }

  factory RolConcepto.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RolConcepto(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      rolId: serializer.fromJson<String>(json['rolId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<TipoConceptoRol>(json['tipo']),
      baseCalculo: serializer.fromJson<BaseCalculoRol>(json['baseCalculo']),
      valor: serializer.fromJson<int>(json['valor']),
      descontadoEnRol: serializer.fromJson<bool>(json['descontadoEnRol']),
      orden: serializer.fromJson<int>(json['orden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'rolId': serializer.toJson<String>(rolId),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<TipoConceptoRol>(tipo),
      'baseCalculo': serializer.toJson<BaseCalculoRol>(baseCalculo),
      'valor': serializer.toJson<int>(valor),
      'descontadoEnRol': serializer.toJson<bool>(descontadoEnRol),
      'orden': serializer.toJson<int>(orden),
    };
  }

  RolConcepto copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? rolId,
    String? nombre,
    TipoConceptoRol? tipo,
    BaseCalculoRol? baseCalculo,
    int? valor,
    bool? descontadoEnRol,
    int? orden,
  }) => RolConcepto(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    rolId: rolId ?? this.rolId,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    baseCalculo: baseCalculo ?? this.baseCalculo,
    valor: valor ?? this.valor,
    descontadoEnRol: descontadoEnRol ?? this.descontadoEnRol,
    orden: orden ?? this.orden,
  );
  RolConcepto copyWithCompanion(RolConceptosCompanion data) {
    return RolConcepto(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      rolId: data.rolId.present ? data.rolId.value : this.rolId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      baseCalculo: data.baseCalculo.present ? data.baseCalculo.value : this.baseCalculo,
      valor: data.valor.present ? data.valor.value : this.valor,
      descontadoEnRol: data.descontadoEnRol.present
          ? data.descontadoEnRol.value
          : this.descontadoEnRol,
      orden: data.orden.present ? data.orden.value : this.orden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RolConcepto(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('rolId: $rolId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('baseCalculo: $baseCalculo, ')
          ..write('valor: $valor, ')
          ..write('descontadoEnRol: $descontadoEnRol, ')
          ..write('orden: $orden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    rolId,
    nombre,
    tipo,
    baseCalculo,
    valor,
    descontadoEnRol,
    orden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RolConcepto &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.rolId == this.rolId &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.baseCalculo == this.baseCalculo &&
          other.valor == this.valor &&
          other.descontadoEnRol == this.descontadoEnRol &&
          other.orden == this.orden);
}

class RolConceptosCompanion extends UpdateCompanion<RolConcepto> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> rolId;
  final Value<String> nombre;
  final Value<TipoConceptoRol> tipo;
  final Value<BaseCalculoRol> baseCalculo;
  final Value<int> valor;
  final Value<bool> descontadoEnRol;
  final Value<int> orden;
  final Value<int> rowid;
  const RolConceptosCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.rolId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.baseCalculo = const Value.absent(),
    this.valor = const Value.absent(),
    this.descontadoEnRol = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RolConceptosCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String rolId,
    required String nombre,
    required TipoConceptoRol tipo,
    required BaseCalculoRol baseCalculo,
    this.valor = const Value.absent(),
    this.descontadoEnRol = const Value.absent(),
    this.orden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       rolId = Value(rolId),
       nombre = Value(nombre),
       tipo = Value(tipo),
       baseCalculo = Value(baseCalculo);
  static Insertable<RolConcepto> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? rolId,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<String>? baseCalculo,
    Expression<int>? valor,
    Expression<bool>? descontadoEnRol,
    Expression<int>? orden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (rolId != null) 'rol_id': rolId,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (baseCalculo != null) 'base_calculo': baseCalculo,
      if (valor != null) 'valor': valor,
      if (descontadoEnRol != null) 'descontado_en_rol': descontadoEnRol,
      if (orden != null) 'orden': orden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RolConceptosCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? rolId,
    Value<String>? nombre,
    Value<TipoConceptoRol>? tipo,
    Value<BaseCalculoRol>? baseCalculo,
    Value<int>? valor,
    Value<bool>? descontadoEnRol,
    Value<int>? orden,
    Value<int>? rowid,
  }) {
    return RolConceptosCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      rolId: rolId ?? this.rolId,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      baseCalculo: baseCalculo ?? this.baseCalculo,
      valor: valor ?? this.valor,
      descontadoEnRol: descontadoEnRol ?? this.descontadoEnRol,
      orden: orden ?? this.orden,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (rolId.present) {
      map['rol_id'] = Variable<String>(rolId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>($RolConceptosTable.$convertertipo.toSql(tipo.value));
    }
    if (baseCalculo.present) {
      map['base_calculo'] = Variable<String>(
        $RolConceptosTable.$converterbaseCalculo.toSql(baseCalculo.value),
      );
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (descontadoEnRol.present) {
      map['descontado_en_rol'] = Variable<bool>(descontadoEnRol.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RolConceptosCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('rolId: $rolId, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('baseCalculo: $baseCalculo, ')
          ..write('valor: $valor, ')
          ..write('descontadoEnRol: $descontadoEnRol, ')
          ..write('orden: $orden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PresupuestosTable extends Presupuestos with TableInfo<$PresupuestosTable, Presupuesto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PresupuestosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta('categoriaId');
  @override
  late final GeneratedColumn<String> categoriaId = GeneratedColumn<String>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES categorias (id)'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Periodo, String> desdePeriodo =
      GeneratedColumn<String>(
        'desde_periodo',
        aliasedName,
        false,
        check: () => formatoPeriodo(desdePeriodo),
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Periodo>($PresupuestosTable.$converterdesdePeriodo);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> monto = GeneratedColumn<int>(
    'monto',
    aliasedName,
    false,
    check: () => ComparableExpr(monto).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($PresupuestosTable.$convertermonto);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    categoriaId,
    desdePeriodo,
    monto,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'presupuestos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Presupuesto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(data['categoria_id']!, _categoriaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Presupuesto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Presupuesto(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_id'],
      )!,
      desdePeriodo: $PresupuestosTable.$converterdesdePeriodo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}desde_periodo'],
        )!,
      ),
      monto: $PresupuestosTable.$convertermonto.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}monto'])!,
      ),
    );
  }

  @override
  $PresupuestosTable createAlias(String alias) {
    return $PresupuestosTable(attachedDatabase, alias);
  }

  static TypeConverter<Periodo, String> $converterdesdePeriodo = const ConvertidorPeriodo();
  static TypeConverter<Dinero, int> $convertermonto = const ConvertidorDinero();
}

class Presupuesto extends DataClass implements Insertable<Presupuesto> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String categoriaId;

  /// Vigente desde este mes hasta que otro presupuesto de la misma categoría lo reemplace.
  final Periodo desdePeriodo;
  final Dinero monto;
  const Presupuesto({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.categoriaId,
    required this.desdePeriodo,
    required this.monto,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['categoria_id'] = Variable<String>(categoriaId);
    {
      map['desde_periodo'] = Variable<String>(
        $PresupuestosTable.$converterdesdePeriodo.toSql(desdePeriodo),
      );
    }
    {
      map['monto'] = Variable<int>($PresupuestosTable.$convertermonto.toSql(monto));
    }
    return map;
  }

  PresupuestosCompanion toCompanion(bool nullToAbsent) {
    return PresupuestosCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      categoriaId: Value(categoriaId),
      desdePeriodo: Value(desdePeriodo),
      monto: Value(monto),
    );
  }

  factory Presupuesto.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Presupuesto(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      categoriaId: serializer.fromJson<String>(json['categoriaId']),
      desdePeriodo: serializer.fromJson<Periodo>(json['desdePeriodo']),
      monto: serializer.fromJson<Dinero>(json['monto']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'categoriaId': serializer.toJson<String>(categoriaId),
      'desdePeriodo': serializer.toJson<Periodo>(desdePeriodo),
      'monto': serializer.toJson<Dinero>(monto),
    };
  }

  Presupuesto copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? categoriaId,
    Periodo? desdePeriodo,
    Dinero? monto,
  }) => Presupuesto(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    categoriaId: categoriaId ?? this.categoriaId,
    desdePeriodo: desdePeriodo ?? this.desdePeriodo,
    monto: monto ?? this.monto,
  );
  Presupuesto copyWithCompanion(PresupuestosCompanion data) {
    return Presupuesto(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      categoriaId: data.categoriaId.present ? data.categoriaId.value : this.categoriaId,
      desdePeriodo: data.desdePeriodo.present ? data.desdePeriodo.value : this.desdePeriodo,
      monto: data.monto.present ? data.monto.value : this.monto,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Presupuesto(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('desdePeriodo: $desdePeriodo, ')
          ..write('monto: $monto')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    categoriaId,
    desdePeriodo,
    monto,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Presupuesto &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.categoriaId == this.categoriaId &&
          other.desdePeriodo == this.desdePeriodo &&
          other.monto == this.monto);
}

class PresupuestosCompanion extends UpdateCompanion<Presupuesto> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> categoriaId;
  final Value<Periodo> desdePeriodo;
  final Value<Dinero> monto;
  final Value<int> rowid;
  const PresupuestosCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.desdePeriodo = const Value.absent(),
    this.monto = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PresupuestosCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String categoriaId,
    required Periodo desdePeriodo,
    required Dinero monto,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       categoriaId = Value(categoriaId),
       desdePeriodo = Value(desdePeriodo),
       monto = Value(monto);
  static Insertable<Presupuesto> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? categoriaId,
    Expression<String>? desdePeriodo,
    Expression<int>? monto,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (desdePeriodo != null) 'desde_periodo': desdePeriodo,
      if (monto != null) 'monto': monto,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PresupuestosCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? categoriaId,
    Value<Periodo>? desdePeriodo,
    Value<Dinero>? monto,
    Value<int>? rowid,
  }) {
    return PresupuestosCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      categoriaId: categoriaId ?? this.categoriaId,
      desdePeriodo: desdePeriodo ?? this.desdePeriodo,
      monto: monto ?? this.monto,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<String>(categoriaId.value);
    }
    if (desdePeriodo.present) {
      map['desde_periodo'] = Variable<String>(
        $PresupuestosTable.$converterdesdePeriodo.toSql(desdePeriodo.value),
      );
    }
    if (monto.present) {
      map['monto'] = Variable<int>($PresupuestosTable.$convertermonto.toSql(monto.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PresupuestosCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('desdePeriodo: $desdePeriodo, ')
          ..write('monto: $monto, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CuotasDiferidasTable extends CuotasDiferidas
    with TableInfo<$CuotasDiferidasTable, CuotaDiferida> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CuotasDiferidasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta('creadoEn');
  @override
  late final GeneratedColumn<int> creadoEn = GeneratedColumn<int>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta('actualizadoEn');
  @override
  late final GeneratedColumn<int> actualizadoEn = GeneratedColumn<int>(
    'actualizado_en',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eliminadoEnMeta = const VerificationMeta('eliminadoEn');
  @override
  late final GeneratedColumn<int> eliminadoEn = GeneratedColumn<int>(
    'eliminado_en',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta('dispositivoId');
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _compraDiferidaIdMeta = const VerificationMeta('compraDiferidaId');
  @override
  late final GeneratedColumn<String> compraDiferidaId = GeneratedColumn<String>(
    'compra_diferida_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('REFERENCES compras_diferidas (id)'),
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<int> numero = GeneratedColumn<int>(
    'numero',
    aliasedName,
    false,
    check: () => ComparableExpr(numero).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Periodo, String> ciclo = GeneratedColumn<String>(
    'ciclo',
    aliasedName,
    false,
    check: () => formatoPeriodo(ciclo),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Periodo>($CuotasDiferidasTable.$converterciclo);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> capital = GeneratedColumn<int>(
    'capital',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<Dinero>($CuotasDiferidasTable.$convertercapital);
  @override
  late final GeneratedColumnWithTypeConverter<Dinero, int> interes = GeneratedColumn<int>(
    'interes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  ).withConverter<Dinero>($CuotasDiferidasTable.$converterinteres);
  @override
  late final GeneratedColumnWithTypeConverter<EstadoCuota, String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    check: () => soloCodigos(estado, EstadoCuota.values),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<EstadoCuota>($CuotasDiferidasTable.$converterestado);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    compraDiferidaId,
    numero,
    ciclo,
    capital,
    interes,
    estado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cuotas_diferidas';
  @override
  VerificationContext validateIntegrity(
    Insertable<CuotaDiferida> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(data['actualizado_en']!, _actualizadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('eliminado_en')) {
      context.handle(
        _eliminadoEnMeta,
        eliminadoEn.isAcceptableOrUnknown(data['eliminado_en']!, _eliminadoEnMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(data['dispositivo_id']!, _dispositivoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('compra_diferida_id')) {
      context.handle(
        _compraDiferidaIdMeta,
        compraDiferidaId.isAcceptableOrUnknown(data['compra_diferida_id']!, _compraDiferidaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_compraDiferidaIdMeta);
    }
    if (data.containsKey('numero')) {
      context.handle(_numeroMeta, numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta));
    } else if (isInserting) {
      context.missing(_numeroMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CuotaDiferida map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CuotaDiferida(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actualizado_en'],
      )!,
      eliminadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}eliminado_en'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      compraDiferidaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}compra_diferida_id'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}numero'],
      )!,
      ciclo: $CuotasDiferidasTable.$converterciclo.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}ciclo'])!,
      ),
      capital: $CuotasDiferidasTable.$convertercapital.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}capital'])!,
      ),
      interes: $CuotasDiferidasTable.$converterinteres.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}interes'])!,
      ),
      estado: $CuotasDiferidasTable.$converterestado.fromSql(
        attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}estado'])!,
      ),
    );
  }

  @override
  $CuotasDiferidasTable createAlias(String alias) {
    return $CuotasDiferidasTable(attachedDatabase, alias);
  }

  static TypeConverter<Periodo, String> $converterciclo = const ConvertidorPeriodo();
  static TypeConverter<Dinero, int> $convertercapital = const ConvertidorDinero();
  static TypeConverter<Dinero, int> $converterinteres = const ConvertidorDinero();
  static TypeConverter<EstadoCuota, String> $converterestado = const ConvertidorCodigo(
    EstadoCuota.values,
  );
}

class CuotaDiferida extends DataClass implements Insertable<CuotaDiferida> {
  final String id;
  final int creadoEn;
  final int actualizadoEn;
  final int? eliminadoEn;
  final String dispositivoId;
  final String compraDiferidaId;
  final int numero;
  final Periodo ciclo;
  final Dinero capital;
  final Dinero interes;
  final EstadoCuota estado;
  const CuotaDiferida({
    required this.id,
    required this.creadoEn,
    required this.actualizadoEn,
    this.eliminadoEn,
    required this.dispositivoId,
    required this.compraDiferidaId,
    required this.numero,
    required this.ciclo,
    required this.capital,
    required this.interes,
    required this.estado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['creado_en'] = Variable<int>(creadoEn);
    map['actualizado_en'] = Variable<int>(actualizadoEn);
    if (!nullToAbsent || eliminadoEn != null) {
      map['eliminado_en'] = Variable<int>(eliminadoEn);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['compra_diferida_id'] = Variable<String>(compraDiferidaId);
    map['numero'] = Variable<int>(numero);
    {
      map['ciclo'] = Variable<String>($CuotasDiferidasTable.$converterciclo.toSql(ciclo));
    }
    {
      map['capital'] = Variable<int>($CuotasDiferidasTable.$convertercapital.toSql(capital));
    }
    {
      map['interes'] = Variable<int>($CuotasDiferidasTable.$converterinteres.toSql(interes));
    }
    {
      map['estado'] = Variable<String>($CuotasDiferidasTable.$converterestado.toSql(estado));
    }
    return map;
  }

  CuotasDiferidasCompanion toCompanion(bool nullToAbsent) {
    return CuotasDiferidasCompanion(
      id: Value(id),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      eliminadoEn: eliminadoEn == null && nullToAbsent ? const Value.absent() : Value(eliminadoEn),
      dispositivoId: Value(dispositivoId),
      compraDiferidaId: Value(compraDiferidaId),
      numero: Value(numero),
      ciclo: Value(ciclo),
      capital: Value(capital),
      interes: Value(interes),
      estado: Value(estado),
    );
  }

  factory CuotaDiferida.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CuotaDiferida(
      id: serializer.fromJson<String>(json['id']),
      creadoEn: serializer.fromJson<int>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<int>(json['actualizadoEn']),
      eliminadoEn: serializer.fromJson<int?>(json['eliminadoEn']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      compraDiferidaId: serializer.fromJson<String>(json['compraDiferidaId']),
      numero: serializer.fromJson<int>(json['numero']),
      ciclo: serializer.fromJson<Periodo>(json['ciclo']),
      capital: serializer.fromJson<Dinero>(json['capital']),
      interes: serializer.fromJson<Dinero>(json['interes']),
      estado: serializer.fromJson<EstadoCuota>(json['estado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'creadoEn': serializer.toJson<int>(creadoEn),
      'actualizadoEn': serializer.toJson<int>(actualizadoEn),
      'eliminadoEn': serializer.toJson<int?>(eliminadoEn),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'compraDiferidaId': serializer.toJson<String>(compraDiferidaId),
      'numero': serializer.toJson<int>(numero),
      'ciclo': serializer.toJson<Periodo>(ciclo),
      'capital': serializer.toJson<Dinero>(capital),
      'interes': serializer.toJson<Dinero>(interes),
      'estado': serializer.toJson<EstadoCuota>(estado),
    };
  }

  CuotaDiferida copyWith({
    String? id,
    int? creadoEn,
    int? actualizadoEn,
    Value<int?> eliminadoEn = const Value.absent(),
    String? dispositivoId,
    String? compraDiferidaId,
    int? numero,
    Periodo? ciclo,
    Dinero? capital,
    Dinero? interes,
    EstadoCuota? estado,
  }) => CuotaDiferida(
    id: id ?? this.id,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    eliminadoEn: eliminadoEn.present ? eliminadoEn.value : this.eliminadoEn,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    compraDiferidaId: compraDiferidaId ?? this.compraDiferidaId,
    numero: numero ?? this.numero,
    ciclo: ciclo ?? this.ciclo,
    capital: capital ?? this.capital,
    interes: interes ?? this.interes,
    estado: estado ?? this.estado,
  );
  CuotaDiferida copyWithCompanion(CuotasDiferidasCompanion data) {
    return CuotaDiferida(
      id: data.id.present ? data.id.value : this.id,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present ? data.actualizadoEn.value : this.actualizadoEn,
      eliminadoEn: data.eliminadoEn.present ? data.eliminadoEn.value : this.eliminadoEn,
      dispositivoId: data.dispositivoId.present ? data.dispositivoId.value : this.dispositivoId,
      compraDiferidaId: data.compraDiferidaId.present
          ? data.compraDiferidaId.value
          : this.compraDiferidaId,
      numero: data.numero.present ? data.numero.value : this.numero,
      ciclo: data.ciclo.present ? data.ciclo.value : this.ciclo,
      capital: data.capital.present ? data.capital.value : this.capital,
      interes: data.interes.present ? data.interes.value : this.interes,
      estado: data.estado.present ? data.estado.value : this.estado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CuotaDiferida(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('compraDiferidaId: $compraDiferidaId, ')
          ..write('numero: $numero, ')
          ..write('ciclo: $ciclo, ')
          ..write('capital: $capital, ')
          ..write('interes: $interes, ')
          ..write('estado: $estado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    creadoEn,
    actualizadoEn,
    eliminadoEn,
    dispositivoId,
    compraDiferidaId,
    numero,
    ciclo,
    capital,
    interes,
    estado,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CuotaDiferida &&
          other.id == this.id &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.eliminadoEn == this.eliminadoEn &&
          other.dispositivoId == this.dispositivoId &&
          other.compraDiferidaId == this.compraDiferidaId &&
          other.numero == this.numero &&
          other.ciclo == this.ciclo &&
          other.capital == this.capital &&
          other.interes == this.interes &&
          other.estado == this.estado);
}

class CuotasDiferidasCompanion extends UpdateCompanion<CuotaDiferida> {
  final Value<String> id;
  final Value<int> creadoEn;
  final Value<int> actualizadoEn;
  final Value<int?> eliminadoEn;
  final Value<String> dispositivoId;
  final Value<String> compraDiferidaId;
  final Value<int> numero;
  final Value<Periodo> ciclo;
  final Value<Dinero> capital;
  final Value<Dinero> interes;
  final Value<EstadoCuota> estado;
  final Value<int> rowid;
  const CuotasDiferidasCompanion({
    this.id = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.eliminadoEn = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.compraDiferidaId = const Value.absent(),
    this.numero = const Value.absent(),
    this.ciclo = const Value.absent(),
    this.capital = const Value.absent(),
    this.interes = const Value.absent(),
    this.estado = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CuotasDiferidasCompanion.insert({
    required String id,
    required int creadoEn,
    required int actualizadoEn,
    this.eliminadoEn = const Value.absent(),
    required String dispositivoId,
    required String compraDiferidaId,
    required int numero,
    required Periodo ciclo,
    required Dinero capital,
    this.interes = const Value.absent(),
    required EstadoCuota estado,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn),
       dispositivoId = Value(dispositivoId),
       compraDiferidaId = Value(compraDiferidaId),
       numero = Value(numero),
       ciclo = Value(ciclo),
       capital = Value(capital),
       estado = Value(estado);
  static Insertable<CuotaDiferida> custom({
    Expression<String>? id,
    Expression<int>? creadoEn,
    Expression<int>? actualizadoEn,
    Expression<int>? eliminadoEn,
    Expression<String>? dispositivoId,
    Expression<String>? compraDiferidaId,
    Expression<int>? numero,
    Expression<String>? ciclo,
    Expression<int>? capital,
    Expression<int>? interes,
    Expression<String>? estado,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (eliminadoEn != null) 'eliminado_en': eliminadoEn,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (compraDiferidaId != null) 'compra_diferida_id': compraDiferidaId,
      if (numero != null) 'numero': numero,
      if (ciclo != null) 'ciclo': ciclo,
      if (capital != null) 'capital': capital,
      if (interes != null) 'interes': interes,
      if (estado != null) 'estado': estado,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CuotasDiferidasCompanion copyWith({
    Value<String>? id,
    Value<int>? creadoEn,
    Value<int>? actualizadoEn,
    Value<int?>? eliminadoEn,
    Value<String>? dispositivoId,
    Value<String>? compraDiferidaId,
    Value<int>? numero,
    Value<Periodo>? ciclo,
    Value<Dinero>? capital,
    Value<Dinero>? interes,
    Value<EstadoCuota>? estado,
    Value<int>? rowid,
  }) {
    return CuotasDiferidasCompanion(
      id: id ?? this.id,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      eliminadoEn: eliminadoEn ?? this.eliminadoEn,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      compraDiferidaId: compraDiferidaId ?? this.compraDiferidaId,
      numero: numero ?? this.numero,
      ciclo: ciclo ?? this.ciclo,
      capital: capital ?? this.capital,
      interes: interes ?? this.interes,
      estado: estado ?? this.estado,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<int>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<int>(actualizadoEn.value);
    }
    if (eliminadoEn.present) {
      map['eliminado_en'] = Variable<int>(eliminadoEn.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (compraDiferidaId.present) {
      map['compra_diferida_id'] = Variable<String>(compraDiferidaId.value);
    }
    if (numero.present) {
      map['numero'] = Variable<int>(numero.value);
    }
    if (ciclo.present) {
      map['ciclo'] = Variable<String>($CuotasDiferidasTable.$converterciclo.toSql(ciclo.value));
    }
    if (capital.present) {
      map['capital'] = Variable<int>($CuotasDiferidasTable.$convertercapital.toSql(capital.value));
    }
    if (interes.present) {
      map['interes'] = Variable<int>($CuotasDiferidasTable.$converterinteres.toSql(interes.value));
    }
    if (estado.present) {
      map['estado'] = Variable<String>($CuotasDiferidasTable.$converterestado.toSql(estado.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CuotasDiferidasCompanion(')
          ..write('id: $id, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('eliminadoEn: $eliminadoEn, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('compraDiferidaId: $compraDiferidaId, ')
          ..write('numero: $numero, ')
          ..write('ciclo: $ciclo, ')
          ..write('capital: $capital, ')
          ..write('interes: $interes, ')
          ..write('estado: $estado, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AjustesTable extends Ajustes with TableInfo<$AjustesTable, Ajuste> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(Insertable<Ajuste> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(_claveMeta, clave.isAcceptableOrUnknown(data['clave']!, _claveMeta));
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(_valorMeta, valor.isAcceptableOrUnknown(data['valor']!, _valorMeta));
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  Ajuste map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ajuste(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $AjustesTable createAlias(String alias) {
    return $AjustesTable(attachedDatabase, alias);
  }
}

class Ajuste extends DataClass implements Insertable<Ajuste> {
  final String clave;
  final String valor;
  const Ajuste({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory Ajuste.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ajuste(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  Ajuste copyWith({String? clave, String? valor}) =>
      Ajuste(clave: clave ?? this.clave, valor: valor ?? this.valor);
  Ajuste copyWithCompanion(AjustesCompanion data) {
    return Ajuste(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ajuste(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ajuste && other.clave == this.clave && other.valor == this.valor);
}

class AjustesCompanion extends UpdateCompanion<Ajuste> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const AjustesCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<Ajuste> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({Value<String>? clave, Value<String>? valor, Value<int>? rowid}) {
    return AjustesCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RegistroCambiosTable extends RegistroCambios
    with TableInfo<$RegistroCambiosTable, RegistroCambio> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistroCambiosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _tablaMeta = const VerificationMeta('tabla');
  @override
  late final GeneratedColumn<String> tabla = GeneratedColumn<String>(
    'tabla',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registroIdMeta = const VerificationMeta('registroId');
  @override
  late final GeneratedColumn<String> registroId = GeneratedColumn<String>(
    'registro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operacionMeta = const VerificationMeta('operacion');
  @override
  late final GeneratedColumn<String> operacion = GeneratedColumn<String>(
    'operacion',
    aliasedName,
    false,
    check: () => operacion.isIn(const ['insert', 'update', 'delete']),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _momentoMeta = const VerificationMeta('momento');
  @override
  late final GeneratedColumn<int> momento = GeneratedColumn<int>(
    'momento',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, tabla, registroId, operacion, momento];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registro_cambios';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegistroCambio> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tabla')) {
      context.handle(_tablaMeta, tabla.isAcceptableOrUnknown(data['tabla']!, _tablaMeta));
    } else if (isInserting) {
      context.missing(_tablaMeta);
    }
    if (data.containsKey('registro_id')) {
      context.handle(
        _registroIdMeta,
        registroId.isAcceptableOrUnknown(data['registro_id']!, _registroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_registroIdMeta);
    }
    if (data.containsKey('operacion')) {
      context.handle(
        _operacionMeta,
        operacion.isAcceptableOrUnknown(data['operacion']!, _operacionMeta),
      );
    } else if (isInserting) {
      context.missing(_operacionMeta);
    }
    if (data.containsKey('momento')) {
      context.handle(_momentoMeta, momento.isAcceptableOrUnknown(data['momento']!, _momentoMeta));
    } else if (isInserting) {
      context.missing(_momentoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegistroCambio map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegistroCambio(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      tabla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabla'],
      )!,
      registroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registro_id'],
      )!,
      operacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operacion'],
      )!,
      momento: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}momento'],
      )!,
    );
  }

  @override
  $RegistroCambiosTable createAlias(String alias) {
    return $RegistroCambiosTable(attachedDatabase, alias);
  }
}

class RegistroCambio extends DataClass implements Insertable<RegistroCambio> {
  final int id;

  /// Nombre de la tabla en SQL (`movimientos`, `cuentas`…).
  final String tabla;
  final String registroId;

  /// `insert`, `update` o `delete` (borrado suave).
  final String operacion;

  /// `actualizado_en` de la fila en ese cambio (ms UTC).
  final int momento;
  const RegistroCambio({
    required this.id,
    required this.tabla,
    required this.registroId,
    required this.operacion,
    required this.momento,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tabla'] = Variable<String>(tabla);
    map['registro_id'] = Variable<String>(registroId);
    map['operacion'] = Variable<String>(operacion);
    map['momento'] = Variable<int>(momento);
    return map;
  }

  RegistroCambiosCompanion toCompanion(bool nullToAbsent) {
    return RegistroCambiosCompanion(
      id: Value(id),
      tabla: Value(tabla),
      registroId: Value(registroId),
      operacion: Value(operacion),
      momento: Value(momento),
    );
  }

  factory RegistroCambio.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegistroCambio(
      id: serializer.fromJson<int>(json['id']),
      tabla: serializer.fromJson<String>(json['tabla']),
      registroId: serializer.fromJson<String>(json['registroId']),
      operacion: serializer.fromJson<String>(json['operacion']),
      momento: serializer.fromJson<int>(json['momento']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tabla': serializer.toJson<String>(tabla),
      'registroId': serializer.toJson<String>(registroId),
      'operacion': serializer.toJson<String>(operacion),
      'momento': serializer.toJson<int>(momento),
    };
  }

  RegistroCambio copyWith({
    int? id,
    String? tabla,
    String? registroId,
    String? operacion,
    int? momento,
  }) => RegistroCambio(
    id: id ?? this.id,
    tabla: tabla ?? this.tabla,
    registroId: registroId ?? this.registroId,
    operacion: operacion ?? this.operacion,
    momento: momento ?? this.momento,
  );
  RegistroCambio copyWithCompanion(RegistroCambiosCompanion data) {
    return RegistroCambio(
      id: data.id.present ? data.id.value : this.id,
      tabla: data.tabla.present ? data.tabla.value : this.tabla,
      registroId: data.registroId.present ? data.registroId.value : this.registroId,
      operacion: data.operacion.present ? data.operacion.value : this.operacion,
      momento: data.momento.present ? data.momento.value : this.momento,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegistroCambio(')
          ..write('id: $id, ')
          ..write('tabla: $tabla, ')
          ..write('registroId: $registroId, ')
          ..write('operacion: $operacion, ')
          ..write('momento: $momento')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, tabla, registroId, operacion, momento);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegistroCambio &&
          other.id == this.id &&
          other.tabla == this.tabla &&
          other.registroId == this.registroId &&
          other.operacion == this.operacion &&
          other.momento == this.momento);
}

class RegistroCambiosCompanion extends UpdateCompanion<RegistroCambio> {
  final Value<int> id;
  final Value<String> tabla;
  final Value<String> registroId;
  final Value<String> operacion;
  final Value<int> momento;
  const RegistroCambiosCompanion({
    this.id = const Value.absent(),
    this.tabla = const Value.absent(),
    this.registroId = const Value.absent(),
    this.operacion = const Value.absent(),
    this.momento = const Value.absent(),
  });
  RegistroCambiosCompanion.insert({
    this.id = const Value.absent(),
    required String tabla,
    required String registroId,
    required String operacion,
    required int momento,
  }) : tabla = Value(tabla),
       registroId = Value(registroId),
       operacion = Value(operacion),
       momento = Value(momento);
  static Insertable<RegistroCambio> custom({
    Expression<int>? id,
    Expression<String>? tabla,
    Expression<String>? registroId,
    Expression<String>? operacion,
    Expression<int>? momento,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tabla != null) 'tabla': tabla,
      if (registroId != null) 'registro_id': registroId,
      if (operacion != null) 'operacion': operacion,
      if (momento != null) 'momento': momento,
    });
  }

  RegistroCambiosCompanion copyWith({
    Value<int>? id,
    Value<String>? tabla,
    Value<String>? registroId,
    Value<String>? operacion,
    Value<int>? momento,
  }) {
    return RegistroCambiosCompanion(
      id: id ?? this.id,
      tabla: tabla ?? this.tabla,
      registroId: registroId ?? this.registroId,
      operacion: operacion ?? this.operacion,
      momento: momento ?? this.momento,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tabla.present) {
      map['tabla'] = Variable<String>(tabla.value);
    }
    if (registroId.present) {
      map['registro_id'] = Variable<String>(registroId.value);
    }
    if (operacion.present) {
      map['operacion'] = Variable<String>(operacion.value);
    }
    if (momento.present) {
      map['momento'] = Variable<int>(momento.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistroCambiosCompanion(')
          ..write('id: $id, ')
          ..write('tabla: $tabla, ')
          ..write('registroId: $registroId, ')
          ..write('operacion: $operacion, ')
          ..write('momento: $momento')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LibrosTable libros = $LibrosTable(this);
  late final $PersonasTable personas = $PersonasTable(this);
  late final $CuentasTable cuentas = $CuentasTable(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $PerfilesTable perfiles = $PerfilesTable(this);
  late final $PrestamosTable prestamos = $PrestamosTable(this);
  late final $CuotasPrestamoTable cuotasPrestamo = $CuotasPrestamoTable(this);
  late final $MetasAhorroTable metasAhorro = $MetasAhorroTable(this);
  late final $PagosRecurrentesTable pagosRecurrentes = $PagosRecurrentesTable(this);
  late final $OcurrenciasChecklistTable ocurrenciasChecklist = $OcurrenciasChecklistTable(this);
  late final $ComprasDiferidasTable comprasDiferidas = $ComprasDiferidasTable(this);
  late final $MovimientosTable movimientos = $MovimientosTable(this);
  late final $AtajosTable atajos = $AtajosTable(this);
  late final $RolesAnualesTable rolesAnuales = $RolesAnualesTable(this);
  late final $RolConceptosTable rolConceptos = $RolConceptosTable(this);
  late final $PresupuestosTable presupuestos = $PresupuestosTable(this);
  late final $CuotasDiferidasTable cuotasDiferidas = $CuotasDiferidasTable(this);
  late final $AjustesTable ajustes = $AjustesTable(this);
  late final $RegistroCambiosTable registroCambios = $RegistroCambiosTable(this);
  late final Index movimientosLibroFecha = Index(
    'movimientos_libro_fecha',
    'CREATE INDEX movimientos_libro_fecha ON movimientos (libro_id, fecha)',
  );
  late final Index movimientosCategoriaFecha = Index(
    'movimientos_categoria_fecha',
    'CREATE INDEX movimientos_categoria_fecha ON movimientos (categoria_id, fecha)',
  );
  late final Index movimientosCuentaOrigen = Index(
    'movimientos_cuenta_origen',
    'CREATE INDEX movimientos_cuenta_origen ON movimientos (cuenta_origen_id)',
  );
  late final Index movimientosCuentaDestino = Index(
    'movimientos_cuenta_destino',
    'CREATE INDEX movimientos_cuenta_destino ON movimientos (cuenta_destino_id)',
  );
  late final Index rolesAnualesAnio = Index(
    'roles_anuales_anio',
    'CREATE UNIQUE INDEX roles_anuales_anio ON roles_anuales (anio) WHERE eliminado_en IS NULL',
  );
  late final Index ocurrenciasChecklistPeriodo = Index(
    'ocurrencias_checklist_periodo',
    'CREATE INDEX ocurrencias_checklist_periodo ON ocurrencias_checklist (periodo)',
  );
  late final Index ocurrenciasChecklistUnica = Index(
    'ocurrencias_checklist_unica',
    'CREATE UNIQUE INDEX ocurrencias_checklist_unica ON ocurrencias_checklist (pago_recurrente_id, periodo) WHERE eliminado_en IS NULL',
  );
  late final Index cuotasPrestamoNumero = Index(
    'cuotas_prestamo_numero',
    'CREATE UNIQUE INDEX cuotas_prestamo_numero ON cuotas_prestamo (prestamo_id, numero) WHERE eliminado_en IS NULL',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    libros,
    personas,
    cuentas,
    categorias,
    perfiles,
    prestamos,
    cuotasPrestamo,
    metasAhorro,
    pagosRecurrentes,
    ocurrenciasChecklist,
    comprasDiferidas,
    movimientos,
    atajos,
    rolesAnuales,
    rolConceptos,
    presupuestos,
    cuotasDiferidas,
    ajustes,
    registroCambios,
    movimientosLibroFecha,
    movimientosCategoriaFecha,
    movimientosCuentaOrigen,
    movimientosCuentaDestino,
    rolesAnualesAnio,
    ocurrenciasChecklistPeriodo,
    ocurrenciasChecklistUnica,
    cuotasPrestamoNumero,
  ];
}

typedef $$LibrosTableCreateCompanionBuilder = LibrosCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String nombre,
  required TipoLibro tipo,
  required int color,
  Value<int> orden,
  Value<int> rowid,
});
typedef $$LibrosTableUpdateCompanionBuilder = LibrosCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> nombre,
  Value<TipoLibro> tipo,
  Value<int> color,
  Value<int> orden,
  Value<int> rowid,
});

final class $$LibrosTableReferences extends BaseReferences<_$AppDatabase, $LibrosTable, Libro> {
  $$LibrosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CuentasTable, List<Cuenta>> _cuentasRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.cuentas, aliasName: 'libros__id__cuentas__libro_id');

  $$CuentasTableProcessedTableManager get cuentasRefs {
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cuentasRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CategoriasTable, List<Categoria>> _categoriasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(db.categorias, aliasName: 'libros__id__categorias__libro_id');

  $$CategoriasTableProcessedTableManager get categoriasRefs {
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_categoriasRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PrestamosTable, List<Prestamo>> _prestamosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(db.prestamos, aliasName: 'libros__id__prestamos__libro_id');

  $$PrestamosTableProcessedTableManager get prestamosRefs {
    final manager = $$PrestamosTableTableManager(
      $_db,
      $_db.prestamos,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_prestamosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PagosRecurrentesTable, List<PagoRecurrente>>
  _pagosRecurrentesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pagosRecurrentes,
    aliasName: 'libros__id__pagos_recurrentes__libro_id',
  );

  $$PagosRecurrentesTableProcessedTableManager get pagosRecurrentesRefs {
    final manager = $$PagosRecurrentesTableTableManager(
      $_db,
      $_db.pagosRecurrentes,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pagosRecurrentesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>> _movimientosRefsTable(
    _$AppDatabase db,
  ) =>
      MultiTypedResultKey.fromTable(db.movimientos, aliasName: 'libros__id__movimientos__libro_id');

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AtajosTable, List<Atajo>> _atajosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.atajos, aliasName: 'libros__id__atajos__libro_id');

  $$AtajosTableProcessedTableManager get atajosRefs {
    final manager = $$AtajosTableTableManager(
      $_db,
      $_db.atajos,
    ).filter((f) => f.libroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_atajosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$LibrosTableFilterComposer extends Composer<_$AppDatabase, $LibrosTable> {
  $$LibrosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TipoLibro, TipoLibro, String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnFilters(column));

  Expression<bool> cuentasRefs(Expression<bool> Function($$CuentasTableFilterComposer f) f) {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> categoriasRefs(Expression<bool> Function($$CategoriasTableFilterComposer f) f) {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> prestamosRefs(Expression<bool> Function($$PrestamosTableFilterComposer f) f) {
    final $$PrestamosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prestamos,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PrestamosTableFilterComposer(
            $db: $db,
            $table: $db.prestamos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pagosRecurrentesRefs(
    Expression<bool> Function($$PagosRecurrentesTableFilterComposer f) f,
  ) {
    final $$PagosRecurrentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagosRecurrentes,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PagosRecurrentesTableFilterComposer(
            $db: $db,
            $table: $db.pagosRecurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> atajosRefs(Expression<bool> Function($$AtajosTableFilterComposer f) f) {
    final $$AtajosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atajos,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AtajosTableFilterComposer(
            $db: $db,
            $table: $db.atajos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibrosTableOrderingComposer extends Composer<_$AppDatabase, $LibrosTable> {
  $$LibrosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnOrderings(column));
}

class $$LibrosTableAnnotationComposer extends Composer<_$AppDatabase, $LibrosTable> {
  $$LibrosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoLibro, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  Expression<T> cuentasRefs<T extends Object>(
    Expression<T> Function($$CuentasTableAnnotationComposer a) f,
  ) {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> categoriasRefs<T extends Object>(
    Expression<T> Function($$CategoriasTableAnnotationComposer a) f,
  ) {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> prestamosRefs<T extends Object>(
    Expression<T> Function($$PrestamosTableAnnotationComposer a) f,
  ) {
    final $$PrestamosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prestamos,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PrestamosTableAnnotationComposer(
            $db: $db,
            $table: $db.prestamos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pagosRecurrentesRefs<T extends Object>(
    Expression<T> Function($$PagosRecurrentesTableAnnotationComposer a) f,
  ) {
    final $$PagosRecurrentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagosRecurrentes,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PagosRecurrentesTableAnnotationComposer(
            $db: $db,
            $table: $db.pagosRecurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> atajosRefs<T extends Object>(
    Expression<T> Function($$AtajosTableAnnotationComposer a) f,
  ) {
    final $$AtajosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atajos,
      getReferencedColumn: (t) => t.libroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AtajosTableAnnotationComposer(
            $db: $db,
            $table: $db.atajos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LibrosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibrosTable,
          Libro,
          $$LibrosTableFilterComposer,
          $$LibrosTableOrderingComposer,
          $$LibrosTableAnnotationComposer,
          $$LibrosTableCreateCompanionBuilder,
          $$LibrosTableUpdateCompanionBuilder,
          (Libro, $$LibrosTableReferences),
          Libro,
          PrefetchHooks Function({
            bool cuentasRefs,
            bool categoriasRefs,
            bool prestamosRefs,
            bool pagosRecurrentesRefs,
            bool movimientosRefs,
            bool atajosRefs,
          })
        > {
  $$LibrosTableTableManager(_$AppDatabase db, $LibrosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LibrosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LibrosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibrosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<TipoLibro> tipo = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibrosCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                tipo: tipo,
                color: color,
                orden: orden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String nombre,
                required TipoLibro tipo,
                required int color,
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibrosCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                tipo: tipo,
                color: color,
                orden: orden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibrosTable, Libro>(table),
                  $$LibrosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cuentasRefs = false,
                categoriasRefs = false,
                prestamosRefs = false,
                pagosRecurrentesRefs = false,
                movimientosRefs = false,
                atajosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cuentasRefs) db.cuentas,
                    if (categoriasRefs) db.categorias,
                    if (prestamosRefs) db.prestamos,
                    if (pagosRecurrentesRefs) db.pagosRecurrentes,
                    if (movimientosRefs) db.movimientos,
                    if (atajosRefs) db.atajos,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cuentasRefs)
                        await $_getPrefetchedData<Libro, $LibrosTable, Cuenta>(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences._cuentasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(db, table, p0).cuentasRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.libroId == item.id),
                          typedResults: items,
                        ),
                      if (categoriasRefs)
                        await $_getPrefetchedData<Libro, $LibrosTable, Categoria>(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences._categoriasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(db, table, p0).categoriasRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.libroId == item.id),
                          typedResults: items,
                        ),
                      if (prestamosRefs)
                        await $_getPrefetchedData<Libro, $LibrosTable, Prestamo>(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences._prestamosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(db, table, p0).prestamosRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.libroId == item.id),
                          typedResults: items,
                        ),
                      if (pagosRecurrentesRefs)
                        await $_getPrefetchedData<Libro, $LibrosTable, PagoRecurrente>(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences._pagosRecurrentesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(db, table, p0).pagosRecurrentesRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.libroId == item.id),
                          typedResults: items,
                        ),
                      if (movimientosRefs)
                        await $_getPrefetchedData<Libro, $LibrosTable, Movimiento>(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences._movimientosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(db, table, p0).movimientosRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.libroId == item.id),
                          typedResults: items,
                        ),
                      if (atajosRefs)
                        await $_getPrefetchedData<Libro, $LibrosTable, Atajo>(
                          currentTable: table,
                          referencedTable: $$LibrosTableReferences._atajosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LibrosTableReferences(db, table, p0).atajosRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.libroId == item.id),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LibrosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibrosTable,
      Libro,
      $$LibrosTableFilterComposer,
      $$LibrosTableOrderingComposer,
      $$LibrosTableAnnotationComposer,
      $$LibrosTableCreateCompanionBuilder,
      $$LibrosTableUpdateCompanionBuilder,
      (Libro, $$LibrosTableReferences),
      Libro,
      PrefetchHooks Function({
        bool cuentasRefs,
        bool categoriasRefs,
        bool prestamosRefs,
        bool pagosRecurrentesRefs,
        bool movimientosRefs,
        bool atajosRefs,
      })
    >;
typedef $$PersonasTableCreateCompanionBuilder = PersonasCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String nombre,
  Value<bool> esTitular,
  Value<int> rowid,
});
typedef $$PersonasTableUpdateCompanionBuilder = PersonasCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> nombre,
  Value<bool> esTitular,
  Value<int> rowid,
});

final class $$PersonasTableReferences
    extends BaseReferences<_$AppDatabase, $PersonasTable, Persona> {
  $$PersonasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>> _movimientosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'personas__id__movimientos__persona_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.personaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PersonasTableFilterComposer extends Composer<_$AppDatabase, $PersonasTable> {
  $$PersonasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get esTitular =>
      $composableBuilder(column: $table.esTitular, builder: (column) => ColumnFilters(column));

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.personaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PersonasTableOrderingComposer extends Composer<_$AppDatabase, $PersonasTable> {
  $$PersonasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get esTitular =>
      $composableBuilder(column: $table.esTitular, builder: (column) => ColumnOrderings(column));
}

class $$PersonasTableAnnotationComposer extends Composer<_$AppDatabase, $PersonasTable> {
  $$PersonasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<bool> get esTitular =>
      $composableBuilder(column: $table.esTitular, builder: (column) => column);

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.personaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PersonasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonasTable,
          Persona,
          $$PersonasTableFilterComposer,
          $$PersonasTableOrderingComposer,
          $$PersonasTableAnnotationComposer,
          $$PersonasTableCreateCompanionBuilder,
          $$PersonasTableUpdateCompanionBuilder,
          (Persona, $$PersonasTableReferences),
          Persona,
          PrefetchHooks Function({bool movimientosRefs})
        > {
  $$PersonasTableTableManager(_$AppDatabase db, $PersonasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PersonasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PersonasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<bool> esTitular = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonasCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                esTitular: esTitular,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String nombre,
                Value<bool> esTitular = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonasCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                esTitular: esTitular,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonasTable, Persona>(table),
                  $$PersonasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({movimientosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (movimientosRefs) db.movimientos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (movimientosRefs)
                    await $_getPrefetchedData<Persona, $PersonasTable, Movimiento>(
                      currentTable: table,
                      referencedTable: $$PersonasTableReferences._movimientosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PersonasTableReferences(db, table, p0).movimientosRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.personaId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PersonasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonasTable,
      Persona,
      $$PersonasTableFilterComposer,
      $$PersonasTableOrderingComposer,
      $$PersonasTableAnnotationComposer,
      $$PersonasTableCreateCompanionBuilder,
      $$PersonasTableUpdateCompanionBuilder,
      (Persona, $$PersonasTableReferences),
      Persona,
      PrefetchHooks Function({bool movimientosRefs})
    >;
typedef $$CuentasTableCreateCompanionBuilder = CuentasCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String libroId,
  required String nombre,
  required TipoCuenta tipo,
  Value<String?> institucion,
  Value<Dinero> saldoInicial,
  required Fecha fechaSaldoInicial,
  Value<bool> controlaSaldo,
  Value<int?> diaCorte,
  Value<int?> diaPago,
  Value<bool> activa,
  Value<int> orden,
  Value<int> rowid,
});
typedef $$CuentasTableUpdateCompanionBuilder = CuentasCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> libroId,
  Value<String> nombre,
  Value<TipoCuenta> tipo,
  Value<String?> institucion,
  Value<Dinero> saldoInicial,
  Value<Fecha> fechaSaldoInicial,
  Value<bool> controlaSaldo,
  Value<int?> diaCorte,
  Value<int?> diaPago,
  Value<bool> activa,
  Value<int> orden,
  Value<int> rowid,
});

final class $$CuentasTableReferences extends BaseReferences<_$AppDatabase, $CuentasTable, Cuenta> {
  $$CuentasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('cuentas__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<String>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$MetasAhorroTable, List<MetaAhorro>> _metasAhorroRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.metasAhorro,
    aliasName: 'cuentas__id__metas_ahorro__cuenta_id',
  );

  $$MetasAhorroTableProcessedTableManager get metasAhorroRefs {
    final manager = $$MetasAhorroTableTableManager(
      $_db,
      $_db.metasAhorro,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_metasAhorroRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ComprasDiferidasTable, List<CompraDiferida>>
  _comprasDiferidasRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.comprasDiferidas,
    aliasName: 'cuentas__id__compras_diferidas__cuenta_tarjeta_id',
  );

  $$ComprasDiferidasTableProcessedTableManager get comprasDiferidasRefs {
    final manager = $$ComprasDiferidasTableTableManager(
      $_db,
      $_db.comprasDiferidas,
    ).filter((f) => f.cuentaTarjetaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_comprasDiferidasRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AtajosTable, List<Atajo>> _atajosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.atajos, aliasName: 'cuentas__id__atajos__cuenta_id');

  $$AtajosTableProcessedTableManager get atajosRefs {
    final manager = $$AtajosTableTableManager(
      $_db,
      $_db.atajos,
    ).filter((f) => f.cuentaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_atajosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CuentasTableFilterComposer extends Composer<_$AppDatabase, $CuentasTable> {
  $$CuentasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TipoCuenta, TipoCuenta, String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get institucion =>
      $composableBuilder(column: $table.institucion, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get saldoInicial => $composableBuilder(
    column: $table.saldoInicial,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Fecha, Fecha, String> get fechaSaldoInicial => $composableBuilder(
    column: $table.fechaSaldoInicial,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get controlaSaldo =>
      $composableBuilder(column: $table.controlaSaldo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get diaCorte =>
      $composableBuilder(column: $table.diaCorte, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get diaPago =>
      $composableBuilder(column: $table.diaPago, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnFilters(column));

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> metasAhorroRefs(
    Expression<bool> Function($$MetasAhorroTableFilterComposer f) f,
  ) {
    final $$MetasAhorroTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.metasAhorro,
      getReferencedColumn: (t) => t.cuentaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MetasAhorroTableFilterComposer(
            $db: $db,
            $table: $db.metasAhorro,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> comprasDiferidasRefs(
    Expression<bool> Function($$ComprasDiferidasTableFilterComposer f) f,
  ) {
    final $$ComprasDiferidasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.cuentaTarjetaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableFilterComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> atajosRefs(Expression<bool> Function($$AtajosTableFilterComposer f) f) {
    final $$AtajosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atajos,
      getReferencedColumn: (t) => t.cuentaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AtajosTableFilterComposer(
            $db: $db,
            $table: $db.atajos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CuentasTableOrderingComposer extends Composer<_$AppDatabase, $CuentasTable> {
  $$CuentasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get institucion =>
      $composableBuilder(column: $table.institucion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get saldoInicial =>
      $composableBuilder(column: $table.saldoInicial, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fechaSaldoInicial => $composableBuilder(
    column: $table.fechaSaldoInicial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get controlaSaldo => $composableBuilder(
    column: $table.controlaSaldo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diaCorte =>
      $composableBuilder(column: $table.diaCorte, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get diaPago =>
      $composableBuilder(column: $table.diaPago, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnOrderings(column));

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CuentasTableAnnotationComposer extends Composer<_$AppDatabase, $CuentasTable> {
  $$CuentasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoCuenta, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get institucion =>
      $composableBuilder(column: $table.institucion, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get saldoInicial =>
      $composableBuilder(column: $table.saldoInicial, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Fecha, String> get fechaSaldoInicial =>
      $composableBuilder(column: $table.fechaSaldoInicial, builder: (column) => column);

  GeneratedColumn<bool> get controlaSaldo =>
      $composableBuilder(column: $table.controlaSaldo, builder: (column) => column);

  GeneratedColumn<int> get diaCorte =>
      $composableBuilder(column: $table.diaCorte, builder: (column) => column);

  GeneratedColumn<int> get diaPago =>
      $composableBuilder(column: $table.diaPago, builder: (column) => column);

  GeneratedColumn<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> metasAhorroRefs<T extends Object>(
    Expression<T> Function($$MetasAhorroTableAnnotationComposer a) f,
  ) {
    final $$MetasAhorroTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.metasAhorro,
      getReferencedColumn: (t) => t.cuentaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MetasAhorroTableAnnotationComposer(
            $db: $db,
            $table: $db.metasAhorro,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> comprasDiferidasRefs<T extends Object>(
    Expression<T> Function($$ComprasDiferidasTableAnnotationComposer a) f,
  ) {
    final $$ComprasDiferidasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.cuentaTarjetaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableAnnotationComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> atajosRefs<T extends Object>(
    Expression<T> Function($$AtajosTableAnnotationComposer a) f,
  ) {
    final $$AtajosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atajos,
      getReferencedColumn: (t) => t.cuentaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AtajosTableAnnotationComposer(
            $db: $db,
            $table: $db.atajos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CuentasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CuentasTable,
          Cuenta,
          $$CuentasTableFilterComposer,
          $$CuentasTableOrderingComposer,
          $$CuentasTableAnnotationComposer,
          $$CuentasTableCreateCompanionBuilder,
          $$CuentasTableUpdateCompanionBuilder,
          (Cuenta, $$CuentasTableReferences),
          Cuenta,
          PrefetchHooks Function({
            bool libroId,
            bool metasAhorroRefs,
            bool comprasDiferidasRefs,
            bool atajosRefs,
          })
        > {
  $$CuentasTableTableManager(_$AppDatabase db, $CuentasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CuentasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CuentasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CuentasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> libroId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<TipoCuenta> tipo = const Value.absent(),
                Value<String?> institucion = const Value.absent(),
                Value<Dinero> saldoInicial = const Value.absent(),
                Value<Fecha> fechaSaldoInicial = const Value.absent(),
                Value<bool> controlaSaldo = const Value.absent(),
                Value<int?> diaCorte = const Value.absent(),
                Value<int?> diaPago = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuentasCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                nombre: nombre,
                tipo: tipo,
                institucion: institucion,
                saldoInicial: saldoInicial,
                fechaSaldoInicial: fechaSaldoInicial,
                controlaSaldo: controlaSaldo,
                diaCorte: diaCorte,
                diaPago: diaPago,
                activa: activa,
                orden: orden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String libroId,
                required String nombre,
                required TipoCuenta tipo,
                Value<String?> institucion = const Value.absent(),
                Value<Dinero> saldoInicial = const Value.absent(),
                required Fecha fechaSaldoInicial,
                Value<bool> controlaSaldo = const Value.absent(),
                Value<int?> diaCorte = const Value.absent(),
                Value<int?> diaPago = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuentasCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                nombre: nombre,
                tipo: tipo,
                institucion: institucion,
                saldoInicial: saldoInicial,
                fechaSaldoInicial: fechaSaldoInicial,
                controlaSaldo: controlaSaldo,
                diaCorte: diaCorte,
                diaPago: diaPago,
                activa: activa,
                orden: orden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CuentasTable, Cuenta>(table),
                  $$CuentasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libroId = false,
                metasAhorroRefs = false,
                comprasDiferidasRefs = false,
                atajosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (metasAhorroRefs) db.metasAhorro,
                    if (comprasDiferidasRefs) db.comprasDiferidas,
                    if (atajosRefs) db.atajos,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libroId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.libroId,
                            referencedTable: $$CuentasTableReferences._libroIdTable(db),
                            referencedColumn: $$CuentasTableReferences._libroIdTable(db).id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (metasAhorroRefs)
                        await $_getPrefetchedData<Cuenta, $CuentasTable, MetaAhorro>(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences._metasAhorroRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(db, table, p0).metasAhorroRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.cuentaId == item.id),
                          typedResults: items,
                        ),
                      if (comprasDiferidasRefs)
                        await $_getPrefetchedData<Cuenta, $CuentasTable, CompraDiferida>(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences._comprasDiferidasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(db, table, p0).comprasDiferidasRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.cuentaTarjetaId == item.id),
                          typedResults: items,
                        ),
                      if (atajosRefs)
                        await $_getPrefetchedData<Cuenta, $CuentasTable, Atajo>(
                          currentTable: table,
                          referencedTable: $$CuentasTableReferences._atajosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CuentasTableReferences(db, table, p0).atajosRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.cuentaId == item.id),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CuentasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CuentasTable,
      Cuenta,
      $$CuentasTableFilterComposer,
      $$CuentasTableOrderingComposer,
      $$CuentasTableAnnotationComposer,
      $$CuentasTableCreateCompanionBuilder,
      $$CuentasTableUpdateCompanionBuilder,
      (Cuenta, $$CuentasTableReferences),
      Cuenta,
      PrefetchHooks Function({
        bool libroId,
        bool metasAhorroRefs,
        bool comprasDiferidasRefs,
        bool atajosRefs,
      })
    >;
typedef $$CategoriasTableCreateCompanionBuilder = CategoriasCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String libroId,
  required String nombre,
  required TipoCategoria tipo,
  Value<String?> icono,
  Value<int?> color,
  Value<bool> activa,
  Value<int> orden,
  Value<int> rowid,
});
typedef $$CategoriasTableUpdateCompanionBuilder = CategoriasCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> libroId,
  Value<String> nombre,
  Value<TipoCategoria> tipo,
  Value<String?> icono,
  Value<int?> color,
  Value<bool> activa,
  Value<int> orden,
  Value<int> rowid,
});

final class $$CategoriasTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('categorias__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<String>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$PagosRecurrentesTable, List<PagoRecurrente>>
  _pagosRecurrentesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pagosRecurrentes,
    aliasName: 'categorias__id__pagos_recurrentes__categoria_id',
  );

  $$PagosRecurrentesTableProcessedTableManager get pagosRecurrentesRefs {
    final manager = $$PagosRecurrentesTableTableManager(
      $_db,
      $_db.pagosRecurrentes,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pagosRecurrentesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>> _movimientosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'categorias__id__movimientos__categoria_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AtajosTable, List<Atajo>> _atajosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.atajos, aliasName: 'categorias__id__atajos__categoria_id');

  $$AtajosTableProcessedTableManager get atajosRefs {
    final manager = $$AtajosTableTableManager(
      $_db,
      $_db.atajos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_atajosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PresupuestosTable, List<Presupuesto>> _presupuestosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.presupuestos,
    aliasName: 'categorias__id__presupuestos__categoria_id',
  );

  $$PresupuestosTableProcessedTableManager get presupuestosRefs {
    final manager = $$PresupuestosTableTableManager(
      $_db,
      $_db.presupuestos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_presupuestosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CategoriasTableFilterComposer extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TipoCategoria, TipoCategoria, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get icono =>
      $composableBuilder(column: $table.icono, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnFilters(column));

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> pagosRecurrentesRefs(
    Expression<bool> Function($$PagosRecurrentesTableFilterComposer f) f,
  ) {
    final $$PagosRecurrentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagosRecurrentes,
      getReferencedColumn: (t) => t.categoriaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PagosRecurrentesTableFilterComposer(
            $db: $db,
            $table: $db.pagosRecurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.categoriaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> atajosRefs(Expression<bool> Function($$AtajosTableFilterComposer f) f) {
    final $$AtajosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atajos,
      getReferencedColumn: (t) => t.categoriaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AtajosTableFilterComposer(
            $db: $db,
            $table: $db.atajos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> presupuestosRefs(
    Expression<bool> Function($$PresupuestosTableFilterComposer f) f,
  ) {
    final $$PresupuestosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.presupuestos,
      getReferencedColumn: (t) => t.categoriaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PresupuestosTableFilterComposer(
            $db: $db,
            $table: $db.presupuestos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icono =>
      $composableBuilder(column: $table.icono, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnOrderings(column));

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoriasTableAnnotationComposer extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoCategoria, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get icono =>
      $composableBuilder(column: $table.icono, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> pagosRecurrentesRefs<T extends Object>(
    Expression<T> Function($$PagosRecurrentesTableAnnotationComposer a) f,
  ) {
    final $$PagosRecurrentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagosRecurrentes,
      getReferencedColumn: (t) => t.categoriaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PagosRecurrentesTableAnnotationComposer(
            $db: $db,
            $table: $db.pagosRecurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.categoriaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> atajosRefs<T extends Object>(
    Expression<T> Function($$AtajosTableAnnotationComposer a) f,
  ) {
    final $$AtajosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atajos,
      getReferencedColumn: (t) => t.categoriaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AtajosTableAnnotationComposer(
            $db: $db,
            $table: $db.atajos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> presupuestosRefs<T extends Object>(
    Expression<T> Function($$PresupuestosTableAnnotationComposer a) f,
  ) {
    final $$PresupuestosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.presupuestos,
      getReferencedColumn: (t) => t.categoriaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PresupuestosTableAnnotationComposer(
            $db: $db,
            $table: $db.presupuestos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, $$CategoriasTableReferences),
          Categoria,
          PrefetchHooks Function({
            bool libroId,
            bool pagosRecurrentesRefs,
            bool movimientosRefs,
            bool atajosRefs,
            bool presupuestosRefs,
          })
        > {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> libroId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<TipoCategoria> tipo = const Value.absent(),
                Value<String?> icono = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                nombre: nombre,
                tipo: tipo,
                icono: icono,
                color: color,
                activa: activa,
                orden: orden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String libroId,
                required String nombre,
                required TipoCategoria tipo,
                Value<String?> icono = const Value.absent(),
                Value<int?> color = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                nombre: nombre,
                tipo: tipo,
                icono: icono,
                color: color,
                activa: activa,
                orden: orden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriasTable, Categoria>(table),
                  $$CategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libroId = false,
                pagosRecurrentesRefs = false,
                movimientosRefs = false,
                atajosRefs = false,
                presupuestosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pagosRecurrentesRefs) db.pagosRecurrentes,
                    if (movimientosRefs) db.movimientos,
                    if (atajosRefs) db.atajos,
                    if (presupuestosRefs) db.presupuestos,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libroId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.libroId,
                            referencedTable: $$CategoriasTableReferences._libroIdTable(db),
                            referencedColumn: $$CategoriasTableReferences._libroIdTable(db).id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pagosRecurrentesRefs)
                        await $_getPrefetchedData<Categoria, $CategoriasTable, PagoRecurrente>(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences._pagosRecurrentesRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(db, table, p0).pagosRecurrentesRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.categoriaId == item.id),
                          typedResults: items,
                        ),
                      if (movimientosRefs)
                        await $_getPrefetchedData<Categoria, $CategoriasTable, Movimiento>(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences._movimientosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(db, table, p0).movimientosRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.categoriaId == item.id),
                          typedResults: items,
                        ),
                      if (atajosRefs)
                        await $_getPrefetchedData<Categoria, $CategoriasTable, Atajo>(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences._atajosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(db, table, p0).atajosRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.categoriaId == item.id),
                          typedResults: items,
                        ),
                      if (presupuestosRefs)
                        await $_getPrefetchedData<Categoria, $CategoriasTable, Presupuesto>(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences._presupuestosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(db, table, p0).presupuestosRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.categoriaId == item.id),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, $$CategoriasTableReferences),
      Categoria,
      PrefetchHooks Function({
        bool libroId,
        bool pagosRecurrentesRefs,
        bool movimientosRefs,
        bool atajosRefs,
        bool presupuestosRefs,
      })
    >;
typedef $$PerfilesTableCreateCompanionBuilder = PerfilesCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String nombre,
  required TipoPerfil tipo,
  Value<String?> notas,
  Value<bool> activo,
  Value<int> rowid,
});
typedef $$PerfilesTableUpdateCompanionBuilder = PerfilesCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> nombre,
  Value<TipoPerfil> tipo,
  Value<String?> notas,
  Value<bool> activo,
  Value<int> rowid,
});

final class $$PerfilesTableReferences
    extends BaseReferences<_$AppDatabase, $PerfilesTable, Perfil> {
  $$PerfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>> _movimientosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'perfiles__id__movimientos__perfil_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AtajosTable, List<Atajo>> _atajosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.atajos, aliasName: 'perfiles__id__atajos__perfil_id');

  $$AtajosTableProcessedTableManager get atajosRefs {
    final manager = $$AtajosTableTableManager(
      $_db,
      $_db.atajos,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_atajosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PerfilesTableFilterComposer extends Composer<_$AppDatabase, $PerfilesTable> {
  $$PerfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TipoPerfil, TipoPerfil, String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => ColumnFilters(column));

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.perfilId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> atajosRefs(Expression<bool> Function($$AtajosTableFilterComposer f) f) {
    final $$AtajosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atajos,
      getReferencedColumn: (t) => t.perfilId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AtajosTableFilterComposer(
            $db: $db,
            $table: $db.atajos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerfilesTableOrderingComposer extends Composer<_$AppDatabase, $PerfilesTable> {
  $$PerfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => ColumnOrderings(column));
}

class $$PerfilesTableAnnotationComposer extends Composer<_$AppDatabase, $PerfilesTable> {
  $$PerfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoPerfil, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.perfilId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> atajosRefs<T extends Object>(
    Expression<T> Function($$AtajosTableAnnotationComposer a) f,
  ) {
    final $$AtajosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.atajos,
      getReferencedColumn: (t) => t.perfilId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$AtajosTableAnnotationComposer(
            $db: $db,
            $table: $db.atajos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PerfilesTable,
          Perfil,
          $$PerfilesTableFilterComposer,
          $$PerfilesTableOrderingComposer,
          $$PerfilesTableAnnotationComposer,
          $$PerfilesTableCreateCompanionBuilder,
          $$PerfilesTableUpdateCompanionBuilder,
          (Perfil, $$PerfilesTableReferences),
          Perfil,
          PrefetchHooks Function({bool movimientosRefs, bool atajosRefs})
        > {
  $$PerfilesTableTableManager(_$AppDatabase db, $PerfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PerfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PerfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<TipoPerfil> tipo = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerfilesCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                tipo: tipo,
                notas: notas,
                activo: activo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String nombre,
                required TipoPerfil tipo,
                Value<String?> notas = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerfilesCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                tipo: tipo,
                notas: notas,
                activo: activo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PerfilesTable, Perfil>(table),
                  $$PerfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({movimientosRefs = false, atajosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (movimientosRefs) db.movimientos,
                if (atajosRefs) db.atajos,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (movimientosRefs)
                    await $_getPrefetchedData<Perfil, $PerfilesTable, Movimiento>(
                      currentTable: table,
                      referencedTable: $$PerfilesTableReferences._movimientosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PerfilesTableReferences(db, table, p0).movimientosRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.perfilId == item.id),
                      typedResults: items,
                    ),
                  if (atajosRefs)
                    await $_getPrefetchedData<Perfil, $PerfilesTable, Atajo>(
                      currentTable: table,
                      referencedTable: $$PerfilesTableReferences._atajosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PerfilesTableReferences(db, table, p0).atajosRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.perfilId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PerfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PerfilesTable,
      Perfil,
      $$PerfilesTableFilterComposer,
      $$PerfilesTableOrderingComposer,
      $$PerfilesTableAnnotationComposer,
      $$PerfilesTableCreateCompanionBuilder,
      $$PerfilesTableUpdateCompanionBuilder,
      (Perfil, $$PerfilesTableReferences),
      Perfil,
      PrefetchHooks Function({bool movimientosRefs, bool atajosRefs})
    >;
typedef $$PrestamosTableCreateCompanionBuilder = PrestamosCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String libroId,
  required String nombre,
  required String entidad,
  required Dinero monto,
  required Tasa tasaAnualPpm,
  required int plazoMeses,
  required Fecha fechaDesembolso,
  required Fecha fechaPrimeraCuota,
  required ConvencionInteres convencion,
  required FuenteTabla fuenteTabla,
  required String cuentaPagoId,
  Value<String?> cuentaDebitoId,
  Value<int?> diaDebito,
  Value<int> rowid,
});
typedef $$PrestamosTableUpdateCompanionBuilder = PrestamosCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> libroId,
  Value<String> nombre,
  Value<String> entidad,
  Value<Dinero> monto,
  Value<Tasa> tasaAnualPpm,
  Value<int> plazoMeses,
  Value<Fecha> fechaDesembolso,
  Value<Fecha> fechaPrimeraCuota,
  Value<ConvencionInteres> convencion,
  Value<FuenteTabla> fuenteTabla,
  Value<String> cuentaPagoId,
  Value<String?> cuentaDebitoId,
  Value<int?> diaDebito,
  Value<int> rowid,
});

final class $$PrestamosTableReferences
    extends BaseReferences<_$AppDatabase, $PrestamosTable, Prestamo> {
  $$PrestamosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('prestamos__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<String>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CuentasTable _cuentaPagoIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('prestamos__cuenta_pago_id__cuentas__id');

  $$CuentasTableProcessedTableManager get cuentaPagoId {
    final $_column = $_itemColumn<String>('cuenta_pago_id')!;

    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaPagoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CuentasTable _cuentaDebitoIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('prestamos__cuenta_debito_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaDebitoId {
    final $_column = $_itemColumn<String>('cuenta_debito_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaDebitoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$CuotasPrestamoTable, List<CuotaPrestamo>> _cuotasPrestamoRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cuotasPrestamo,
    aliasName: 'prestamos__id__cuotas_prestamo__prestamo_id',
  );

  $$CuotasPrestamoTableProcessedTableManager get cuotasPrestamoRefs {
    final manager = $$CuotasPrestamoTableTableManager(
      $_db,
      $_db.cuotasPrestamo,
    ).filter((f) => f.prestamoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cuotasPrestamoRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PrestamosTableFilterComposer extends Composer<_$AppDatabase, $PrestamosTable> {
  $$PrestamosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entidad =>
      $composableBuilder(column: $table.entidad, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Tasa, Tasa, int> get tasaAnualPpm => $composableBuilder(
    column: $table.tasaAnualPpm,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get plazoMeses =>
      $composableBuilder(column: $table.plazoMeses, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Fecha, Fecha, String> get fechaDesembolso => $composableBuilder(
    column: $table.fechaDesembolso,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Fecha, Fecha, String> get fechaPrimeraCuota => $composableBuilder(
    column: $table.fechaPrimeraCuota,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<ConvencionInteres, ConvencionInteres, String> get convencion =>
      $composableBuilder(
        column: $table.convencion,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<FuenteTabla, FuenteTabla, String> get fuenteTabla =>
      $composableBuilder(
        column: $table.fuenteTabla,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get diaDebito =>
      $composableBuilder(column: $table.diaDebito, builder: (column) => ColumnFilters(column));

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaPagoId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaPagoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaDebitoId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDebitoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> cuotasPrestamoRefs(
    Expression<bool> Function($$CuotasPrestamoTableFilterComposer f) f,
  ) {
    final $$CuotasPrestamoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cuotasPrestamo,
      getReferencedColumn: (t) => t.prestamoId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuotasPrestamoTableFilterComposer(
            $db: $db,
            $table: $db.cuotasPrestamo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PrestamosTableOrderingComposer extends Composer<_$AppDatabase, $PrestamosTable> {
  $$PrestamosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entidad =>
      $composableBuilder(column: $table.entidad, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tasaAnualPpm =>
      $composableBuilder(column: $table.tasaAnualPpm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get plazoMeses =>
      $composableBuilder(column: $table.plazoMeses, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fechaDesembolso => $composableBuilder(
    column: $table.fechaDesembolso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaPrimeraCuota => $composableBuilder(
    column: $table.fechaPrimeraCuota,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get convencion =>
      $composableBuilder(column: $table.convencion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fuenteTabla =>
      $composableBuilder(column: $table.fuenteTabla, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get diaDebito =>
      $composableBuilder(column: $table.diaDebito, builder: (column) => ColumnOrderings(column));

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaPagoId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaPagoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaDebitoId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDebitoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrestamosTableAnnotationComposer extends Composer<_$AppDatabase, $PrestamosTable> {
  $$PrestamosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get entidad =>
      $composableBuilder(column: $table.entidad, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Tasa, int> get tasaAnualPpm =>
      $composableBuilder(column: $table.tasaAnualPpm, builder: (column) => column);

  GeneratedColumn<int> get plazoMeses =>
      $composableBuilder(column: $table.plazoMeses, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Fecha, String> get fechaDesembolso =>
      $composableBuilder(column: $table.fechaDesembolso, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Fecha, String> get fechaPrimeraCuota =>
      $composableBuilder(column: $table.fechaPrimeraCuota, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ConvencionInteres, String> get convencion =>
      $composableBuilder(column: $table.convencion, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FuenteTabla, String> get fuenteTabla =>
      $composableBuilder(column: $table.fuenteTabla, builder: (column) => column);

  GeneratedColumn<int> get diaDebito =>
      $composableBuilder(column: $table.diaDebito, builder: (column) => column);

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaPagoId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaPagoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaDebitoId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDebitoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> cuotasPrestamoRefs<T extends Object>(
    Expression<T> Function($$CuotasPrestamoTableAnnotationComposer a) f,
  ) {
    final $$CuotasPrestamoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cuotasPrestamo,
      getReferencedColumn: (t) => t.prestamoId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuotasPrestamoTableAnnotationComposer(
            $db: $db,
            $table: $db.cuotasPrestamo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PrestamosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrestamosTable,
          Prestamo,
          $$PrestamosTableFilterComposer,
          $$PrestamosTableOrderingComposer,
          $$PrestamosTableAnnotationComposer,
          $$PrestamosTableCreateCompanionBuilder,
          $$PrestamosTableUpdateCompanionBuilder,
          (Prestamo, $$PrestamosTableReferences),
          Prestamo,
          PrefetchHooks Function({
            bool libroId,
            bool cuentaPagoId,
            bool cuentaDebitoId,
            bool cuotasPrestamoRefs,
          })
        > {
  $$PrestamosTableTableManager(_$AppDatabase db, $PrestamosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PrestamosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PrestamosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrestamosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> libroId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> entidad = const Value.absent(),
                Value<Dinero> monto = const Value.absent(),
                Value<Tasa> tasaAnualPpm = const Value.absent(),
                Value<int> plazoMeses = const Value.absent(),
                Value<Fecha> fechaDesembolso = const Value.absent(),
                Value<Fecha> fechaPrimeraCuota = const Value.absent(),
                Value<ConvencionInteres> convencion = const Value.absent(),
                Value<FuenteTabla> fuenteTabla = const Value.absent(),
                Value<String> cuentaPagoId = const Value.absent(),
                Value<String?> cuentaDebitoId = const Value.absent(),
                Value<int?> diaDebito = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrestamosCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                nombre: nombre,
                entidad: entidad,
                monto: monto,
                tasaAnualPpm: tasaAnualPpm,
                plazoMeses: plazoMeses,
                fechaDesembolso: fechaDesembolso,
                fechaPrimeraCuota: fechaPrimeraCuota,
                convencion: convencion,
                fuenteTabla: fuenteTabla,
                cuentaPagoId: cuentaPagoId,
                cuentaDebitoId: cuentaDebitoId,
                diaDebito: diaDebito,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String libroId,
                required String nombre,
                required String entidad,
                required Dinero monto,
                required Tasa tasaAnualPpm,
                required int plazoMeses,
                required Fecha fechaDesembolso,
                required Fecha fechaPrimeraCuota,
                required ConvencionInteres convencion,
                required FuenteTabla fuenteTabla,
                required String cuentaPagoId,
                Value<String?> cuentaDebitoId = const Value.absent(),
                Value<int?> diaDebito = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrestamosCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                nombre: nombre,
                entidad: entidad,
                monto: monto,
                tasaAnualPpm: tasaAnualPpm,
                plazoMeses: plazoMeses,
                fechaDesembolso: fechaDesembolso,
                fechaPrimeraCuota: fechaPrimeraCuota,
                convencion: convencion,
                fuenteTabla: fuenteTabla,
                cuentaPagoId: cuentaPagoId,
                cuentaDebitoId: cuentaDebitoId,
                diaDebito: diaDebito,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrestamosTable, Prestamo>(table),
                  $$PrestamosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libroId = false,
                cuentaPagoId = false,
                cuentaDebitoId = false,
                cuotasPrestamoRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (cuotasPrestamoRefs) db.cuotasPrestamo],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libroId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.libroId,
                            referencedTable: $$PrestamosTableReferences._libroIdTable(db),
                            referencedColumn: $$PrestamosTableReferences._libroIdTable(db).id,
                          ) as T;
                        }
                        if (cuentaPagoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaPagoId,
                            referencedTable: $$PrestamosTableReferences._cuentaPagoIdTable(db),
                            referencedColumn: $$PrestamosTableReferences._cuentaPagoIdTable(db).id,
                          ) as T;
                        }
                        if (cuentaDebitoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaDebitoId,
                            referencedTable: $$PrestamosTableReferences._cuentaDebitoIdTable(db),
                            referencedColumn: $$PrestamosTableReferences
                                ._cuentaDebitoIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cuotasPrestamoRefs)
                        await $_getPrefetchedData<Prestamo, $PrestamosTable, CuotaPrestamo>(
                          currentTable: table,
                          referencedTable: $$PrestamosTableReferences._cuotasPrestamoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PrestamosTableReferences(db, table, p0).cuotasPrestamoRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.prestamoId == item.id),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PrestamosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrestamosTable,
      Prestamo,
      $$PrestamosTableFilterComposer,
      $$PrestamosTableOrderingComposer,
      $$PrestamosTableAnnotationComposer,
      $$PrestamosTableCreateCompanionBuilder,
      $$PrestamosTableUpdateCompanionBuilder,
      (Prestamo, $$PrestamosTableReferences),
      Prestamo,
      PrefetchHooks Function({
        bool libroId,
        bool cuentaPagoId,
        bool cuentaDebitoId,
        bool cuotasPrestamoRefs,
      })
    >;
typedef $$CuotasPrestamoTableCreateCompanionBuilder = CuotasPrestamoCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String prestamoId,
  required int numero,
  required Fecha fechaVencimiento,
  required Dinero capital,
  required Dinero interes,
  Value<Dinero> seguros,
  required Dinero total,
  required Dinero saldoDespues,
  required EstadoCuota estado,
  Value<int> rowid,
});
typedef $$CuotasPrestamoTableUpdateCompanionBuilder = CuotasPrestamoCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> prestamoId,
  Value<int> numero,
  Value<Fecha> fechaVencimiento,
  Value<Dinero> capital,
  Value<Dinero> interes,
  Value<Dinero> seguros,
  Value<Dinero> total,
  Value<Dinero> saldoDespues,
  Value<EstadoCuota> estado,
  Value<int> rowid,
});

final class $$CuotasPrestamoTableReferences
    extends BaseReferences<_$AppDatabase, $CuotasPrestamoTable, CuotaPrestamo> {
  $$CuotasPrestamoTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PrestamosTable _prestamoIdTable(_$AppDatabase db) =>
      db.prestamos.createAlias('cuotas_prestamo__prestamo_id__prestamos__id');

  $$PrestamosTableProcessedTableManager get prestamoId {
    final $_column = $_itemColumn<String>('prestamo_id')!;

    final manager = $$PrestamosTableTableManager(
      $_db,
      $_db.prestamos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_prestamoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>> _movimientosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'cuotas_prestamo__id__movimientos__cuota_prestamo_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.cuotaPrestamoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CuotasPrestamoTableFilterComposer extends Composer<_$AppDatabase, $CuotasPrestamoTable> {
  $$CuotasPrestamoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Fecha, Fecha, String> get fechaVencimiento => $composableBuilder(
    column: $table.fechaVencimiento,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get capital => $composableBuilder(
    column: $table.capital,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get interes => $composableBuilder(
    column: $table.interes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get seguros => $composableBuilder(
    column: $table.seguros,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get saldoDespues => $composableBuilder(
    column: $table.saldoDespues,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoCuota, EstadoCuota, String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$PrestamosTableFilterComposer get prestamoId {
    final $$PrestamosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prestamoId,
      referencedTable: $db.prestamos,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PrestamosTableFilterComposer(
            $db: $db,
            $table: $db.prestamos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.cuotaPrestamoId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CuotasPrestamoTableOrderingComposer extends Composer<_$AppDatabase, $CuotasPrestamoTable> {
  $$CuotasPrestamoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fechaVencimiento => $composableBuilder(
    column: $table.fechaVencimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capital =>
      $composableBuilder(column: $table.capital, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get interes =>
      $composableBuilder(column: $table.interes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seguros =>
      $composableBuilder(column: $table.seguros, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get saldoDespues =>
      $composableBuilder(column: $table.saldoDespues, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => ColumnOrderings(column));

  $$PrestamosTableOrderingComposer get prestamoId {
    final $$PrestamosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prestamoId,
      referencedTable: $db.prestamos,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PrestamosTableOrderingComposer(
            $db: $db,
            $table: $db.prestamos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CuotasPrestamoTableAnnotationComposer
    extends Composer<_$AppDatabase, $CuotasPrestamoTable> {
  $$CuotasPrestamoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Fecha, String> get fechaVencimiento =>
      $composableBuilder(column: $table.fechaVencimiento, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get capital =>
      $composableBuilder(column: $table.capital, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get interes =>
      $composableBuilder(column: $table.interes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get seguros =>
      $composableBuilder(column: $table.seguros, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get saldoDespues =>
      $composableBuilder(column: $table.saldoDespues, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EstadoCuota, String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  $$PrestamosTableAnnotationComposer get prestamoId {
    final $$PrestamosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prestamoId,
      referencedTable: $db.prestamos,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PrestamosTableAnnotationComposer(
            $db: $db,
            $table: $db.prestamos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.cuotaPrestamoId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CuotasPrestamoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CuotasPrestamoTable,
          CuotaPrestamo,
          $$CuotasPrestamoTableFilterComposer,
          $$CuotasPrestamoTableOrderingComposer,
          $$CuotasPrestamoTableAnnotationComposer,
          $$CuotasPrestamoTableCreateCompanionBuilder,
          $$CuotasPrestamoTableUpdateCompanionBuilder,
          (CuotaPrestamo, $$CuotasPrestamoTableReferences),
          CuotaPrestamo,
          PrefetchHooks Function({bool prestamoId, bool movimientosRefs})
        > {
  $$CuotasPrestamoTableTableManager(_$AppDatabase db, $CuotasPrestamoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CuotasPrestamoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CuotasPrestamoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CuotasPrestamoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> prestamoId = const Value.absent(),
                Value<int> numero = const Value.absent(),
                Value<Fecha> fechaVencimiento = const Value.absent(),
                Value<Dinero> capital = const Value.absent(),
                Value<Dinero> interes = const Value.absent(),
                Value<Dinero> seguros = const Value.absent(),
                Value<Dinero> total = const Value.absent(),
                Value<Dinero> saldoDespues = const Value.absent(),
                Value<EstadoCuota> estado = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuotasPrestamoCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                prestamoId: prestamoId,
                numero: numero,
                fechaVencimiento: fechaVencimiento,
                capital: capital,
                interes: interes,
                seguros: seguros,
                total: total,
                saldoDespues: saldoDespues,
                estado: estado,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String prestamoId,
                required int numero,
                required Fecha fechaVencimiento,
                required Dinero capital,
                required Dinero interes,
                Value<Dinero> seguros = const Value.absent(),
                required Dinero total,
                required Dinero saldoDespues,
                required EstadoCuota estado,
                Value<int> rowid = const Value.absent(),
              }) => CuotasPrestamoCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                prestamoId: prestamoId,
                numero: numero,
                fechaVencimiento: fechaVencimiento,
                capital: capital,
                interes: interes,
                seguros: seguros,
                total: total,
                saldoDespues: saldoDespues,
                estado: estado,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CuotasPrestamoTable, CuotaPrestamo>(table),
                  $$CuotasPrestamoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({prestamoId = false, movimientosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (movimientosRefs) db.movimientos],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (prestamoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.prestamoId,
                        referencedTable: $$CuotasPrestamoTableReferences._prestamoIdTable(db),
                        referencedColumn: $$CuotasPrestamoTableReferences._prestamoIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (movimientosRefs)
                    await $_getPrefetchedData<CuotaPrestamo, $CuotasPrestamoTable, Movimiento>(
                      currentTable: table,
                      referencedTable: $$CuotasPrestamoTableReferences._movimientosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CuotasPrestamoTableReferences(db, table, p0).movimientosRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.cuotaPrestamoId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CuotasPrestamoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CuotasPrestamoTable,
      CuotaPrestamo,
      $$CuotasPrestamoTableFilterComposer,
      $$CuotasPrestamoTableOrderingComposer,
      $$CuotasPrestamoTableAnnotationComposer,
      $$CuotasPrestamoTableCreateCompanionBuilder,
      $$CuotasPrestamoTableUpdateCompanionBuilder,
      (CuotaPrestamo, $$CuotasPrestamoTableReferences),
      CuotaPrestamo,
      PrefetchHooks Function({bool prestamoId, bool movimientosRefs})
    >;
typedef $$MetasAhorroTableCreateCompanionBuilder = MetasAhorroCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String nombre,
  required String cuentaId,
  Value<Dinero?> objetivo,
  Value<Dinero> aporteMensual,
  Value<bool> activa,
  Value<int> rowid,
});
typedef $$MetasAhorroTableUpdateCompanionBuilder = MetasAhorroCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> nombre,
  Value<String> cuentaId,
  Value<Dinero?> objetivo,
  Value<Dinero> aporteMensual,
  Value<bool> activa,
  Value<int> rowid,
});

final class $$MetasAhorroTableReferences
    extends BaseReferences<_$AppDatabase, $MetasAhorroTable, MetaAhorro> {
  $$MetasAhorroTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CuentasTable _cuentaIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('metas_ahorro__cuenta_id__cuentas__id');

  $$CuentasTableProcessedTableManager get cuentaId {
    final $_column = $_itemColumn<String>('cuenta_id')!;

    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$PagosRecurrentesTable, List<PagoRecurrente>>
  _pagosRecurrentesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.pagosRecurrentes,
    aliasName: 'metas_ahorro__id__pagos_recurrentes__meta_ahorro_id',
  );

  $$PagosRecurrentesTableProcessedTableManager get pagosRecurrentesRefs {
    final manager = $$PagosRecurrentesTableTableManager(
      $_db,
      $_db.pagosRecurrentes,
    ).filter((f) => f.metaAhorroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_pagosRecurrentesRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MetasAhorroTableFilterComposer extends Composer<_$AppDatabase, $MetasAhorroTable> {
  $$MetasAhorroTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Dinero?, Dinero, int> get objetivo => $composableBuilder(
    column: $table.objetivo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get aporteMensual => $composableBuilder(
    column: $table.aporteMensual,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => ColumnFilters(column));

  $$CuentasTableFilterComposer get cuentaId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> pagosRecurrentesRefs(
    Expression<bool> Function($$PagosRecurrentesTableFilterComposer f) f,
  ) {
    final $$PagosRecurrentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagosRecurrentes,
      getReferencedColumn: (t) => t.metaAhorroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PagosRecurrentesTableFilterComposer(
            $db: $db,
            $table: $db.pagosRecurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MetasAhorroTableOrderingComposer extends Composer<_$AppDatabase, $MetasAhorroTable> {
  $$MetasAhorroTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get objetivo =>
      $composableBuilder(column: $table.objetivo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get aporteMensual => $composableBuilder(
    column: $table.aporteMensual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => ColumnOrderings(column));

  $$CuentasTableOrderingComposer get cuentaId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MetasAhorroTableAnnotationComposer extends Composer<_$AppDatabase, $MetasAhorroTable> {
  $$MetasAhorroTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero?, int> get objetivo =>
      $composableBuilder(column: $table.objetivo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get aporteMensual =>
      $composableBuilder(column: $table.aporteMensual, builder: (column) => column);

  GeneratedColumn<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => column);

  $$CuentasTableAnnotationComposer get cuentaId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> pagosRecurrentesRefs<T extends Object>(
    Expression<T> Function($$PagosRecurrentesTableAnnotationComposer a) f,
  ) {
    final $$PagosRecurrentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pagosRecurrentes,
      getReferencedColumn: (t) => t.metaAhorroId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PagosRecurrentesTableAnnotationComposer(
            $db: $db,
            $table: $db.pagosRecurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MetasAhorroTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetasAhorroTable,
          MetaAhorro,
          $$MetasAhorroTableFilterComposer,
          $$MetasAhorroTableOrderingComposer,
          $$MetasAhorroTableAnnotationComposer,
          $$MetasAhorroTableCreateCompanionBuilder,
          $$MetasAhorroTableUpdateCompanionBuilder,
          (MetaAhorro, $$MetasAhorroTableReferences),
          MetaAhorro,
          PrefetchHooks Function({bool cuentaId, bool pagosRecurrentesRefs})
        > {
  $$MetasAhorroTableTableManager(_$AppDatabase db, $MetasAhorroTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MetasAhorroTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MetasAhorroTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MetasAhorroTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> cuentaId = const Value.absent(),
                Value<Dinero?> objetivo = const Value.absent(),
                Value<Dinero> aporteMensual = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetasAhorroCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                cuentaId: cuentaId,
                objetivo: objetivo,
                aporteMensual: aporteMensual,
                activa: activa,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String nombre,
                required String cuentaId,
                Value<Dinero?> objetivo = const Value.absent(),
                Value<Dinero> aporteMensual = const Value.absent(),
                Value<bool> activa = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetasAhorroCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                cuentaId: cuentaId,
                objetivo: objetivo,
                aporteMensual: aporteMensual,
                activa: activa,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MetasAhorroTable, MetaAhorro>(table),
                  $$MetasAhorroTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cuentaId = false, pagosRecurrentesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (pagosRecurrentesRefs) db.pagosRecurrentes],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (cuentaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cuentaId,
                        referencedTable: $$MetasAhorroTableReferences._cuentaIdTable(db),
                        referencedColumn: $$MetasAhorroTableReferences._cuentaIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (pagosRecurrentesRefs)
                    await $_getPrefetchedData<MetaAhorro, $MetasAhorroTable, PagoRecurrente>(
                      currentTable: table,
                      referencedTable: $$MetasAhorroTableReferences._pagosRecurrentesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MetasAhorroTableReferences(db, table, p0).pagosRecurrentesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.metaAhorroId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MetasAhorroTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetasAhorroTable,
      MetaAhorro,
      $$MetasAhorroTableFilterComposer,
      $$MetasAhorroTableOrderingComposer,
      $$MetasAhorroTableAnnotationComposer,
      $$MetasAhorroTableCreateCompanionBuilder,
      $$MetasAhorroTableUpdateCompanionBuilder,
      (MetaAhorro, $$MetasAhorroTableReferences),
      MetaAhorro,
      PrefetchHooks Function({bool cuentaId, bool pagosRecurrentesRefs})
    >;
typedef $$PagosRecurrentesTableCreateCompanionBuilder = PagosRecurrentesCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String libroId,
  required String nombre,
  required Dinero monto,
  Value<String?> cuentaOrigenId,
  Value<String?> categoriaId,
  Value<String?> cuentaDestinoId,
  Value<String?> metaAhorroId,
  Value<int?> diaSugerido,
  Value<bool> activo,
  Value<int> rowid,
});
typedef $$PagosRecurrentesTableUpdateCompanionBuilder = PagosRecurrentesCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> libroId,
  Value<String> nombre,
  Value<Dinero> monto,
  Value<String?> cuentaOrigenId,
  Value<String?> categoriaId,
  Value<String?> cuentaDestinoId,
  Value<String?> metaAhorroId,
  Value<int?> diaSugerido,
  Value<bool> activo,
  Value<int> rowid,
});

final class $$PagosRecurrentesTableReferences
    extends BaseReferences<_$AppDatabase, $PagosRecurrentesTable, PagoRecurrente> {
  $$PagosRecurrentesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('pagos_recurrentes__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<String>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CuentasTable _cuentaOrigenIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('pagos_recurrentes__cuenta_origen_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaOrigenId {
    final $_column = $_itemColumn<String>('cuenta_origen_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaOrigenIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('pagos_recurrentes__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager? get categoriaId {
    final $_column = $_itemColumn<String>('categoria_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CuentasTable _cuentaDestinoIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('pagos_recurrentes__cuenta_destino_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaDestinoId {
    final $_column = $_itemColumn<String>('cuenta_destino_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaDestinoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MetasAhorroTable _metaAhorroIdTable(_$AppDatabase db) =>
      db.metasAhorro.createAlias('pagos_recurrentes__meta_ahorro_id__metas_ahorro__id');

  $$MetasAhorroTableProcessedTableManager? get metaAhorroId {
    final $_column = $_itemColumn<String>('meta_ahorro_id');
    if ($_column == null) return null;
    final manager = $$MetasAhorroTableTableManager(
      $_db,
      $_db.metasAhorro,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_metaAhorroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$OcurrenciasChecklistTable, List<OcurrenciaChecklist>>
  _ocurrenciasChecklistRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ocurrenciasChecklist,
    aliasName: 'pagos_recurrentes__id__ocurrencias_checklist__pago_recurrente_id',
  );

  $$OcurrenciasChecklistTableProcessedTableManager get ocurrenciasChecklistRefs {
    final manager = $$OcurrenciasChecklistTableTableManager(
      $_db,
      $_db.ocurrenciasChecklist,
    ).filter((f) => f.pagoRecurrenteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ocurrenciasChecklistRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PagosRecurrentesTableFilterComposer
    extends Composer<_$AppDatabase, $PagosRecurrentesTable> {
  $$PagosRecurrentesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get diaSugerido =>
      $composableBuilder(column: $table.diaSugerido, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => ColumnFilters(column));

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaOrigenId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaOrigenId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaDestinoId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MetasAhorroTableFilterComposer get metaAhorroId {
    final $$MetasAhorroTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.metaAhorroId,
      referencedTable: $db.metasAhorro,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MetasAhorroTableFilterComposer(
            $db: $db,
            $table: $db.metasAhorro,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ocurrenciasChecklistRefs(
    Expression<bool> Function($$OcurrenciasChecklistTableFilterComposer f) f,
  ) {
    final $$OcurrenciasChecklistTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ocurrenciasChecklist,
      getReferencedColumn: (t) => t.pagoRecurrenteId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$OcurrenciasChecklistTableFilterComposer(
            $db: $db,
            $table: $db.ocurrenciasChecklist,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PagosRecurrentesTableOrderingComposer
    extends Composer<_$AppDatabase, $PagosRecurrentesTable> {
  $$PagosRecurrentesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get diaSugerido =>
      $composableBuilder(column: $table.diaSugerido, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => ColumnOrderings(column));

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaOrigenId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaOrigenId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaDestinoId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MetasAhorroTableOrderingComposer get metaAhorroId {
    final $$MetasAhorroTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.metaAhorroId,
      referencedTable: $db.metasAhorro,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MetasAhorroTableOrderingComposer(
            $db: $db,
            $table: $db.metasAhorro,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PagosRecurrentesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PagosRecurrentesTable> {
  $$PagosRecurrentesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<int> get diaSugerido =>
      $composableBuilder(column: $table.diaSugerido, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaOrigenId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaOrigenId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaDestinoId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MetasAhorroTableAnnotationComposer get metaAhorroId {
    final $$MetasAhorroTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.metaAhorroId,
      referencedTable: $db.metasAhorro,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MetasAhorroTableAnnotationComposer(
            $db: $db,
            $table: $db.metasAhorro,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ocurrenciasChecklistRefs<T extends Object>(
    Expression<T> Function($$OcurrenciasChecklistTableAnnotationComposer a) f,
  ) {
    final $$OcurrenciasChecklistTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ocurrenciasChecklist,
      getReferencedColumn: (t) => t.pagoRecurrenteId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$OcurrenciasChecklistTableAnnotationComposer(
            $db: $db,
            $table: $db.ocurrenciasChecklist,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PagosRecurrentesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PagosRecurrentesTable,
          PagoRecurrente,
          $$PagosRecurrentesTableFilterComposer,
          $$PagosRecurrentesTableOrderingComposer,
          $$PagosRecurrentesTableAnnotationComposer,
          $$PagosRecurrentesTableCreateCompanionBuilder,
          $$PagosRecurrentesTableUpdateCompanionBuilder,
          (PagoRecurrente, $$PagosRecurrentesTableReferences),
          PagoRecurrente,
          PrefetchHooks Function({
            bool libroId,
            bool cuentaOrigenId,
            bool categoriaId,
            bool cuentaDestinoId,
            bool metaAhorroId,
            bool ocurrenciasChecklistRefs,
          })
        > {
  $$PagosRecurrentesTableTableManager(_$AppDatabase db, $PagosRecurrentesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PagosRecurrentesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PagosRecurrentesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PagosRecurrentesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> libroId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<Dinero> monto = const Value.absent(),
                Value<String?> cuentaOrigenId = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> cuentaDestinoId = const Value.absent(),
                Value<String?> metaAhorroId = const Value.absent(),
                Value<int?> diaSugerido = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagosRecurrentesCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                nombre: nombre,
                monto: monto,
                cuentaOrigenId: cuentaOrigenId,
                categoriaId: categoriaId,
                cuentaDestinoId: cuentaDestinoId,
                metaAhorroId: metaAhorroId,
                diaSugerido: diaSugerido,
                activo: activo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String libroId,
                required String nombre,
                required Dinero monto,
                Value<String?> cuentaOrigenId = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> cuentaDestinoId = const Value.absent(),
                Value<String?> metaAhorroId = const Value.absent(),
                Value<int?> diaSugerido = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PagosRecurrentesCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                nombre: nombre,
                monto: monto,
                cuentaOrigenId: cuentaOrigenId,
                categoriaId: categoriaId,
                cuentaDestinoId: cuentaDestinoId,
                metaAhorroId: metaAhorroId,
                diaSugerido: diaSugerido,
                activo: activo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PagosRecurrentesTable, PagoRecurrente>(table),
                  $$PagosRecurrentesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libroId = false,
                cuentaOrigenId = false,
                categoriaId = false,
                cuentaDestinoId = false,
                metaAhorroId = false,
                ocurrenciasChecklistRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (ocurrenciasChecklistRefs) db.ocurrenciasChecklist],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libroId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.libroId,
                            referencedTable: $$PagosRecurrentesTableReferences._libroIdTable(db),
                            referencedColumn: $$PagosRecurrentesTableReferences
                                ._libroIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cuentaOrigenId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaOrigenId,
                            referencedTable: $$PagosRecurrentesTableReferences._cuentaOrigenIdTable(
                              db,
                            ),
                            referencedColumn: $$PagosRecurrentesTableReferences
                                ._cuentaOrigenIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$PagosRecurrentesTableReferences._categoriaIdTable(
                              db,
                            ),
                            referencedColumn: $$PagosRecurrentesTableReferences
                                ._categoriaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cuentaDestinoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaDestinoId,
                            referencedTable: $$PagosRecurrentesTableReferences
                                ._cuentaDestinoIdTable(db),
                            referencedColumn: $$PagosRecurrentesTableReferences
                                ._cuentaDestinoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (metaAhorroId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.metaAhorroId,
                            referencedTable: $$PagosRecurrentesTableReferences._metaAhorroIdTable(
                              db,
                            ),
                            referencedColumn: $$PagosRecurrentesTableReferences
                                ._metaAhorroIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ocurrenciasChecklistRefs)
                        await $_getPrefetchedData<
                          PagoRecurrente,
                          $PagosRecurrentesTable,
                          OcurrenciaChecklist
                        >(
                          currentTable: table,
                          referencedTable: $$PagosRecurrentesTableReferences
                              ._ocurrenciasChecklistRefsTable(db),
                          managerFromTypedResult: (p0) => $$PagosRecurrentesTableReferences(
                            db,
                            table,
                            p0,
                          ).ocurrenciasChecklistRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.pagoRecurrenteId == item.id),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PagosRecurrentesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PagosRecurrentesTable,
      PagoRecurrente,
      $$PagosRecurrentesTableFilterComposer,
      $$PagosRecurrentesTableOrderingComposer,
      $$PagosRecurrentesTableAnnotationComposer,
      $$PagosRecurrentesTableCreateCompanionBuilder,
      $$PagosRecurrentesTableUpdateCompanionBuilder,
      (PagoRecurrente, $$PagosRecurrentesTableReferences),
      PagoRecurrente,
      PrefetchHooks Function({
        bool libroId,
        bool cuentaOrigenId,
        bool categoriaId,
        bool cuentaDestinoId,
        bool metaAhorroId,
        bool ocurrenciasChecklistRefs,
      })
    >;
typedef $$OcurrenciasChecklistTableCreateCompanionBuilder = OcurrenciasChecklistCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String pagoRecurrenteId,
  required Periodo periodo,
  required EstadoOcurrencia estado,
  Value<String?> movimientoId,
  Value<int> rowid,
});
typedef $$OcurrenciasChecklistTableUpdateCompanionBuilder = OcurrenciasChecklistCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> pagoRecurrenteId,
  Value<Periodo> periodo,
  Value<EstadoOcurrencia> estado,
  Value<String?> movimientoId,
  Value<int> rowid,
});

final class $$OcurrenciasChecklistTableReferences
    extends BaseReferences<_$AppDatabase, $OcurrenciasChecklistTable, OcurrenciaChecklist> {
  $$OcurrenciasChecklistTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PagosRecurrentesTable _pagoRecurrenteIdTable(_$AppDatabase db) => db.pagosRecurrentes
      .createAlias('ocurrencias_checklist__pago_recurrente_id__pagos_recurrentes__id');

  $$PagosRecurrentesTableProcessedTableManager get pagoRecurrenteId {
    final $_column = $_itemColumn<String>('pago_recurrente_id')!;

    final manager = $$PagosRecurrentesTableTableManager(
      $_db,
      $_db.pagosRecurrentes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pagoRecurrenteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $MovimientosTable _movimientoIdTable(_$AppDatabase db) =>
      db.movimientos.createAlias('ocurrencias_checklist__movimiento_id__movimientos__id');

  $$MovimientosTableProcessedTableManager? get movimientoId {
    final $_column = $_itemColumn<String>('movimiento_id');
    if ($_column == null) return null;
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_movimientoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>> _movimientosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'ocurrencias_checklist__id__movimientos__ocurrencia_checklist_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.ocurrenciaChecklistId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$OcurrenciasChecklistTableFilterComposer
    extends Composer<_$AppDatabase, $OcurrenciasChecklistTable> {
  $$OcurrenciasChecklistTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Periodo, Periodo, String> get periodo => $composableBuilder(
    column: $table.periodo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoOcurrencia, EstadoOcurrencia, String> get estado =>
      $composableBuilder(
        column: $table.estado,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$PagosRecurrentesTableFilterComposer get pagoRecurrenteId {
    final $$PagosRecurrentesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pagoRecurrenteId,
      referencedTable: $db.pagosRecurrentes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PagosRecurrentesTableFilterComposer(
            $db: $db,
            $table: $db.pagosRecurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MovimientosTableFilterComposer get movimientoId {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.movimientoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.ocurrenciaChecklistId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OcurrenciasChecklistTableOrderingComposer
    extends Composer<_$AppDatabase, $OcurrenciasChecklistTable> {
  $$OcurrenciasChecklistTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodo =>
      $composableBuilder(column: $table.periodo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => ColumnOrderings(column));

  $$PagosRecurrentesTableOrderingComposer get pagoRecurrenteId {
    final $$PagosRecurrentesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pagoRecurrenteId,
      referencedTable: $db.pagosRecurrentes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PagosRecurrentesTableOrderingComposer(
            $db: $db,
            $table: $db.pagosRecurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MovimientosTableOrderingComposer get movimientoId {
    final $$MovimientosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.movimientoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableOrderingComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OcurrenciasChecklistTableAnnotationComposer
    extends Composer<_$AppDatabase, $OcurrenciasChecklistTable> {
  $$OcurrenciasChecklistTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Periodo, String> get periodo =>
      $composableBuilder(column: $table.periodo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EstadoOcurrencia, String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  $$PagosRecurrentesTableAnnotationComposer get pagoRecurrenteId {
    final $$PagosRecurrentesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pagoRecurrenteId,
      referencedTable: $db.pagosRecurrentes,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PagosRecurrentesTableAnnotationComposer(
            $db: $db,
            $table: $db.pagosRecurrentes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MovimientosTableAnnotationComposer get movimientoId {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.movimientoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.ocurrenciaChecklistId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OcurrenciasChecklistTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OcurrenciasChecklistTable,
          OcurrenciaChecklist,
          $$OcurrenciasChecklistTableFilterComposer,
          $$OcurrenciasChecklistTableOrderingComposer,
          $$OcurrenciasChecklistTableAnnotationComposer,
          $$OcurrenciasChecklistTableCreateCompanionBuilder,
          $$OcurrenciasChecklistTableUpdateCompanionBuilder,
          (OcurrenciaChecklist, $$OcurrenciasChecklistTableReferences),
          OcurrenciaChecklist,
          PrefetchHooks Function({bool pagoRecurrenteId, bool movimientoId, bool movimientosRefs})
        > {
  $$OcurrenciasChecklistTableTableManager(_$AppDatabase db, $OcurrenciasChecklistTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OcurrenciasChecklistTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OcurrenciasChecklistTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OcurrenciasChecklistTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> pagoRecurrenteId = const Value.absent(),
                Value<Periodo> periodo = const Value.absent(),
                Value<EstadoOcurrencia> estado = const Value.absent(),
                Value<String?> movimientoId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OcurrenciasChecklistCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                pagoRecurrenteId: pagoRecurrenteId,
                periodo: periodo,
                estado: estado,
                movimientoId: movimientoId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String pagoRecurrenteId,
                required Periodo periodo,
                required EstadoOcurrencia estado,
                Value<String?> movimientoId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OcurrenciasChecklistCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                pagoRecurrenteId: pagoRecurrenteId,
                periodo: periodo,
                estado: estado,
                movimientoId: movimientoId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OcurrenciasChecklistTable, OcurrenciaChecklist>(table),
                  $$OcurrenciasChecklistTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({pagoRecurrenteId = false, movimientoId = false, movimientosRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (movimientosRefs) db.movimientos],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (pagoRecurrenteId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pagoRecurrenteId,
                            referencedTable: $$OcurrenciasChecklistTableReferences
                                ._pagoRecurrenteIdTable(db),
                            referencedColumn: $$OcurrenciasChecklistTableReferences
                                ._pagoRecurrenteIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (movimientoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.movimientoId,
                            referencedTable: $$OcurrenciasChecklistTableReferences
                                ._movimientoIdTable(db),
                            referencedColumn: $$OcurrenciasChecklistTableReferences
                                ._movimientoIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (movimientosRefs)
                        await $_getPrefetchedData<
                          OcurrenciaChecklist,
                          $OcurrenciasChecklistTable,
                          Movimiento
                        >(
                          currentTable: table,
                          referencedTable: $$OcurrenciasChecklistTableReferences
                              ._movimientosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OcurrenciasChecklistTableReferences(db, table, p0).movimientosRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.ocurrenciaChecklistId == item.id),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OcurrenciasChecklistTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OcurrenciasChecklistTable,
      OcurrenciaChecklist,
      $$OcurrenciasChecklistTableFilterComposer,
      $$OcurrenciasChecklistTableOrderingComposer,
      $$OcurrenciasChecklistTableAnnotationComposer,
      $$OcurrenciasChecklistTableCreateCompanionBuilder,
      $$OcurrenciasChecklistTableUpdateCompanionBuilder,
      (OcurrenciaChecklist, $$OcurrenciasChecklistTableReferences),
      OcurrenciaChecklist,
      PrefetchHooks Function({bool pagoRecurrenteId, bool movimientoId, bool movimientosRefs})
    >;
typedef $$ComprasDiferidasTableCreateCompanionBuilder = ComprasDiferidasCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String movimientoId,
  required String cuentaTarjetaId,
  required int numeroCuotas,
  Value<Tasa> tasaAnualPpm,
  required Periodo primerCiclo,
  Value<int> rowid,
});
typedef $$ComprasDiferidasTableUpdateCompanionBuilder = ComprasDiferidasCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> movimientoId,
  Value<String> cuentaTarjetaId,
  Value<int> numeroCuotas,
  Value<Tasa> tasaAnualPpm,
  Value<Periodo> primerCiclo,
  Value<int> rowid,
});

final class $$ComprasDiferidasTableReferences
    extends BaseReferences<_$AppDatabase, $ComprasDiferidasTable, CompraDiferida> {
  $$ComprasDiferidasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MovimientosTable _movimientoIdTable(_$AppDatabase db) =>
      db.movimientos.createAlias('compras_diferidas__movimiento_id__movimientos__id');

  $$MovimientosTableProcessedTableManager get movimientoId {
    final $_column = $_itemColumn<String>('movimiento_id')!;

    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_movimientoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CuentasTable _cuentaTarjetaIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('compras_diferidas__cuenta_tarjeta_id__cuentas__id');

  $$CuentasTableProcessedTableManager get cuentaTarjetaId {
    final $_column = $_itemColumn<String>('cuenta_tarjeta_id')!;

    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaTarjetaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$MovimientosTable, List<Movimiento>> _movimientosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.movimientos,
    aliasName: 'compras_diferidas__id__movimientos__compra_diferida_id',
  );

  $$MovimientosTableProcessedTableManager get movimientosRefs {
    final manager = $$MovimientosTableTableManager(
      $_db,
      $_db.movimientos,
    ).filter((f) => f.compraDiferidaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_movimientosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CuotasDiferidasTable, List<CuotaDiferida>> _cuotasDiferidasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cuotasDiferidas,
    aliasName: 'compras_diferidas__id__cuotas_diferidas__compra_diferida_id',
  );

  $$CuotasDiferidasTableProcessedTableManager get cuotasDiferidasRefs {
    final manager = $$CuotasDiferidasTableTableManager(
      $_db,
      $_db.cuotasDiferidas,
    ).filter((f) => f.compraDiferidaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cuotasDiferidasRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$ComprasDiferidasTableFilterComposer
    extends Composer<_$AppDatabase, $ComprasDiferidasTable> {
  $$ComprasDiferidasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get numeroCuotas =>
      $composableBuilder(column: $table.numeroCuotas, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Tasa, Tasa, int> get tasaAnualPpm => $composableBuilder(
    column: $table.tasaAnualPpm,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Periodo, Periodo, String> get primerCiclo => $composableBuilder(
    column: $table.primerCiclo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$MovimientosTableFilterComposer get movimientoId {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.movimientoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaTarjetaId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaTarjetaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> movimientosRefs(
    Expression<bool> Function($$MovimientosTableFilterComposer f) f,
  ) {
    final $$MovimientosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.compraDiferidaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableFilterComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cuotasDiferidasRefs(
    Expression<bool> Function($$CuotasDiferidasTableFilterComposer f) f,
  ) {
    final $$CuotasDiferidasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cuotasDiferidas,
      getReferencedColumn: (t) => t.compraDiferidaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuotasDiferidasTableFilterComposer(
            $db: $db,
            $table: $db.cuotasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComprasDiferidasTableOrderingComposer
    extends Composer<_$AppDatabase, $ComprasDiferidasTable> {
  $$ComprasDiferidasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numeroCuotas =>
      $composableBuilder(column: $table.numeroCuotas, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tasaAnualPpm =>
      $composableBuilder(column: $table.tasaAnualPpm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get primerCiclo =>
      $composableBuilder(column: $table.primerCiclo, builder: (column) => ColumnOrderings(column));

  $$MovimientosTableOrderingComposer get movimientoId {
    final $$MovimientosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.movimientoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableOrderingComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaTarjetaId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaTarjetaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ComprasDiferidasTableAnnotationComposer
    extends Composer<_$AppDatabase, $ComprasDiferidasTable> {
  $$ComprasDiferidasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<int> get numeroCuotas =>
      $composableBuilder(column: $table.numeroCuotas, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Tasa, int> get tasaAnualPpm =>
      $composableBuilder(column: $table.tasaAnualPpm, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Periodo, String> get primerCiclo =>
      $composableBuilder(column: $table.primerCiclo, builder: (column) => column);

  $$MovimientosTableAnnotationComposer get movimientoId {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.movimientoId,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaTarjetaId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaTarjetaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> movimientosRefs<T extends Object>(
    Expression<T> Function($$MovimientosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.movimientos,
      getReferencedColumn: (t) => t.compraDiferidaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$MovimientosTableAnnotationComposer(
            $db: $db,
            $table: $db.movimientos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cuotasDiferidasRefs<T extends Object>(
    Expression<T> Function($$CuotasDiferidasTableAnnotationComposer a) f,
  ) {
    final $$CuotasDiferidasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cuotasDiferidas,
      getReferencedColumn: (t) => t.compraDiferidaId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuotasDiferidasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuotasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ComprasDiferidasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ComprasDiferidasTable,
          CompraDiferida,
          $$ComprasDiferidasTableFilterComposer,
          $$ComprasDiferidasTableOrderingComposer,
          $$ComprasDiferidasTableAnnotationComposer,
          $$ComprasDiferidasTableCreateCompanionBuilder,
          $$ComprasDiferidasTableUpdateCompanionBuilder,
          (CompraDiferida, $$ComprasDiferidasTableReferences),
          CompraDiferida,
          PrefetchHooks Function({
            bool movimientoId,
            bool cuentaTarjetaId,
            bool movimientosRefs,
            bool cuotasDiferidasRefs,
          })
        > {
  $$ComprasDiferidasTableTableManager(_$AppDatabase db, $ComprasDiferidasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ComprasDiferidasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ComprasDiferidasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ComprasDiferidasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> movimientoId = const Value.absent(),
                Value<String> cuentaTarjetaId = const Value.absent(),
                Value<int> numeroCuotas = const Value.absent(),
                Value<Tasa> tasaAnualPpm = const Value.absent(),
                Value<Periodo> primerCiclo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ComprasDiferidasCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                movimientoId: movimientoId,
                cuentaTarjetaId: cuentaTarjetaId,
                numeroCuotas: numeroCuotas,
                tasaAnualPpm: tasaAnualPpm,
                primerCiclo: primerCiclo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String movimientoId,
                required String cuentaTarjetaId,
                required int numeroCuotas,
                Value<Tasa> tasaAnualPpm = const Value.absent(),
                required Periodo primerCiclo,
                Value<int> rowid = const Value.absent(),
              }) => ComprasDiferidasCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                movimientoId: movimientoId,
                cuentaTarjetaId: cuentaTarjetaId,
                numeroCuotas: numeroCuotas,
                tasaAnualPpm: tasaAnualPpm,
                primerCiclo: primerCiclo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ComprasDiferidasTable, CompraDiferida>(table),
                  $$ComprasDiferidasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                movimientoId = false,
                cuentaTarjetaId = false,
                movimientosRefs = false,
                cuotasDiferidasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (movimientosRefs) db.movimientos,
                    if (cuotasDiferidasRefs) db.cuotasDiferidas,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (movimientoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.movimientoId,
                            referencedTable: $$ComprasDiferidasTableReferences._movimientoIdTable(
                              db,
                            ),
                            referencedColumn: $$ComprasDiferidasTableReferences
                                ._movimientoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cuentaTarjetaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaTarjetaId,
                            referencedTable: $$ComprasDiferidasTableReferences
                                ._cuentaTarjetaIdTable(db),
                            referencedColumn: $$ComprasDiferidasTableReferences
                                ._cuentaTarjetaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (movimientosRefs)
                        await $_getPrefetchedData<
                          CompraDiferida,
                          $ComprasDiferidasTable,
                          Movimiento
                        >(
                          currentTable: table,
                          referencedTable: $$ComprasDiferidasTableReferences._movimientosRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $$ComprasDiferidasTableReferences(db, table, p0).movimientosRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.compraDiferidaId == item.id),
                          typedResults: items,
                        ),
                      if (cuotasDiferidasRefs)
                        await $_getPrefetchedData<
                          CompraDiferida,
                          $ComprasDiferidasTable,
                          CuotaDiferida
                        >(
                          currentTable: table,
                          referencedTable: $$ComprasDiferidasTableReferences
                              ._cuotasDiferidasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ComprasDiferidasTableReferences(db, table, p0).cuotasDiferidasRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.compraDiferidaId == item.id),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ComprasDiferidasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ComprasDiferidasTable,
      CompraDiferida,
      $$ComprasDiferidasTableFilterComposer,
      $$ComprasDiferidasTableOrderingComposer,
      $$ComprasDiferidasTableAnnotationComposer,
      $$ComprasDiferidasTableCreateCompanionBuilder,
      $$ComprasDiferidasTableUpdateCompanionBuilder,
      (CompraDiferida, $$ComprasDiferidasTableReferences),
      CompraDiferida,
      PrefetchHooks Function({
        bool movimientoId,
        bool cuentaTarjetaId,
        bool movimientosRefs,
        bool cuotasDiferidasRefs,
      })
    >;
typedef $$MovimientosTableCreateCompanionBuilder = MovimientosCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String libroId,
  required TipoMovimiento tipo,
  required Fecha fecha,
  required Dinero monto,
  Value<String?> cuentaOrigenId,
  Value<String?> cuentaDestinoId,
  Value<String?> categoriaId,
  Value<String?> perfilId,
  Value<String?> personaId,
  Value<String?> nota,
  Value<String?> cuotaPrestamoId,
  Value<String?> compraDiferidaId,
  Value<String?> ocurrenciaChecklistId,
  Value<int> rowid,
});
typedef $$MovimientosTableUpdateCompanionBuilder = MovimientosCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> libroId,
  Value<TipoMovimiento> tipo,
  Value<Fecha> fecha,
  Value<Dinero> monto,
  Value<String?> cuentaOrigenId,
  Value<String?> cuentaDestinoId,
  Value<String?> categoriaId,
  Value<String?> perfilId,
  Value<String?> personaId,
  Value<String?> nota,
  Value<String?> cuotaPrestamoId,
  Value<String?> compraDiferidaId,
  Value<String?> ocurrenciaChecklistId,
  Value<int> rowid,
});

final class $$MovimientosTableReferences
    extends BaseReferences<_$AppDatabase, $MovimientosTable, Movimiento> {
  $$MovimientosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('movimientos__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<String>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CuentasTable _cuentaOrigenIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('movimientos__cuenta_origen_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaOrigenId {
    final $_column = $_itemColumn<String>('cuenta_origen_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaOrigenIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CuentasTable _cuentaDestinoIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('movimientos__cuenta_destino_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaDestinoId {
    final $_column = $_itemColumn<String>('cuenta_destino_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaDestinoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('movimientos__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager? get categoriaId {
    final $_column = $_itemColumn<String>('categoria_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $PerfilesTable _perfilIdTable(_$AppDatabase db) =>
      db.perfiles.createAlias('movimientos__perfil_id__perfiles__id');

  $$PerfilesTableProcessedTableManager? get perfilId {
    final $_column = $_itemColumn<String>('perfil_id');
    if ($_column == null) return null;
    final manager = $$PerfilesTableTableManager(
      $_db,
      $_db.perfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $PersonasTable _personaIdTable(_$AppDatabase db) =>
      db.personas.createAlias('movimientos__persona_id__personas__id');

  $$PersonasTableProcessedTableManager? get personaId {
    final $_column = $_itemColumn<String>('persona_id');
    if ($_column == null) return null;
    final manager = $$PersonasTableTableManager(
      $_db,
      $_db.personas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CuotasPrestamoTable _cuotaPrestamoIdTable(_$AppDatabase db) =>
      db.cuotasPrestamo.createAlias('movimientos__cuota_prestamo_id__cuotas_prestamo__id');

  $$CuotasPrestamoTableProcessedTableManager? get cuotaPrestamoId {
    final $_column = $_itemColumn<String>('cuota_prestamo_id');
    if ($_column == null) return null;
    final manager = $$CuotasPrestamoTableTableManager(
      $_db,
      $_db.cuotasPrestamo,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuotaPrestamoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $ComprasDiferidasTable _compraDiferidaIdTable(_$AppDatabase db) =>
      db.comprasDiferidas.createAlias('movimientos__compra_diferida_id__compras_diferidas__id');

  $$ComprasDiferidasTableProcessedTableManager? get compraDiferidaId {
    final $_column = $_itemColumn<String>('compra_diferida_id');
    if ($_column == null) return null;
    final manager = $$ComprasDiferidasTableTableManager(
      $_db,
      $_db.comprasDiferidas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_compraDiferidaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $OcurrenciasChecklistTable _ocurrenciaChecklistIdTable(_$AppDatabase db) => db
      .ocurrenciasChecklist
      .createAlias('movimientos__ocurrencia_checklist_id__ocurrencias_checklist__id');

  $$OcurrenciasChecklistTableProcessedTableManager? get ocurrenciaChecklistId {
    final $_column = $_itemColumn<String>('ocurrencia_checklist_id');
    if ($_column == null) return null;
    final manager = $$OcurrenciasChecklistTableTableManager(
      $_db,
      $_db.ocurrenciasChecklist,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ocurrenciaChecklistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$OcurrenciasChecklistTable, List<OcurrenciaChecklist>>
  _ocurrenciasChecklistRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ocurrenciasChecklist,
    aliasName: 'movimientos__id__ocurrencias_checklist__movimiento_id',
  );

  $$OcurrenciasChecklistTableProcessedTableManager get ocurrenciasChecklistRefs {
    final manager = $$OcurrenciasChecklistTableTableManager(
      $_db,
      $_db.ocurrenciasChecklist,
    ).filter((f) => f.movimientoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ocurrenciasChecklistRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ComprasDiferidasTable, List<CompraDiferida>>
  _comprasDiferidasRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.comprasDiferidas,
    aliasName: 'movimientos__id__compras_diferidas__movimiento_id',
  );

  $$ComprasDiferidasTableProcessedTableManager get comprasDiferidasRefs {
    final manager = $$ComprasDiferidasTableTableManager(
      $_db,
      $_db.comprasDiferidas,
    ).filter((f) => f.movimientoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_comprasDiferidasRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MovimientosTableFilterComposer extends Composer<_$AppDatabase, $MovimientosTable> {
  $$MovimientosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TipoMovimiento, TipoMovimiento, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Fecha, Fecha, String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => ColumnFilters(column));

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaOrigenId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaOrigenId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaDestinoId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PerfilesTableFilterComposer get perfilId {
    final $$PerfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfiles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PerfilesTableFilterComposer(
            $db: $db,
            $table: $db.perfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PersonasTableFilterComposer get personaId {
    final $$PersonasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personaId,
      referencedTable: $db.personas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PersonasTableFilterComposer(
            $db: $db,
            $table: $db.personas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuotasPrestamoTableFilterComposer get cuotaPrestamoId {
    final $$CuotasPrestamoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuotaPrestamoId,
      referencedTable: $db.cuotasPrestamo,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuotasPrestamoTableFilterComposer(
            $db: $db,
            $table: $db.cuotasPrestamo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComprasDiferidasTableFilterComposer get compraDiferidaId {
    final $$ComprasDiferidasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraDiferidaId,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableFilterComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OcurrenciasChecklistTableFilterComposer get ocurrenciaChecklistId {
    final $$OcurrenciasChecklistTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ocurrenciaChecklistId,
      referencedTable: $db.ocurrenciasChecklist,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$OcurrenciasChecklistTableFilterComposer(
            $db: $db,
            $table: $db.ocurrenciasChecklist,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ocurrenciasChecklistRefs(
    Expression<bool> Function($$OcurrenciasChecklistTableFilterComposer f) f,
  ) {
    final $$OcurrenciasChecklistTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ocurrenciasChecklist,
      getReferencedColumn: (t) => t.movimientoId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$OcurrenciasChecklistTableFilterComposer(
            $db: $db,
            $table: $db.ocurrenciasChecklist,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> comprasDiferidasRefs(
    Expression<bool> Function($$ComprasDiferidasTableFilterComposer f) f,
  ) {
    final $$ComprasDiferidasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.movimientoId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableFilterComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MovimientosTableOrderingComposer extends Composer<_$AppDatabase, $MovimientosTable> {
  $$MovimientosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => ColumnOrderings(column));

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaOrigenId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaOrigenId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaDestinoId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PerfilesTableOrderingComposer get perfilId {
    final $$PerfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfiles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PerfilesTableOrderingComposer(
            $db: $db,
            $table: $db.perfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PersonasTableOrderingComposer get personaId {
    final $$PersonasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personaId,
      referencedTable: $db.personas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PersonasTableOrderingComposer(
            $db: $db,
            $table: $db.personas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuotasPrestamoTableOrderingComposer get cuotaPrestamoId {
    final $$CuotasPrestamoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuotaPrestamoId,
      referencedTable: $db.cuotasPrestamo,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuotasPrestamoTableOrderingComposer(
            $db: $db,
            $table: $db.cuotasPrestamo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComprasDiferidasTableOrderingComposer get compraDiferidaId {
    final $$ComprasDiferidasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraDiferidaId,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableOrderingComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OcurrenciasChecklistTableOrderingComposer get ocurrenciaChecklistId {
    final $$OcurrenciasChecklistTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ocurrenciaChecklistId,
      referencedTable: $db.ocurrenciasChecklist,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$OcurrenciasChecklistTableOrderingComposer(
            $db: $db,
            $table: $db.ocurrenciasChecklist,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosTableAnnotationComposer extends Composer<_$AppDatabase, $MovimientosTable> {
  $$MovimientosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoMovimiento, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Fecha, String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaOrigenId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaOrigenId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaDestinoId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaDestinoId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PerfilesTableAnnotationComposer get perfilId {
    final $$PerfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfiles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PerfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.perfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PersonasTableAnnotationComposer get personaId {
    final $$PersonasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personaId,
      referencedTable: $db.personas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PersonasTableAnnotationComposer(
            $db: $db,
            $table: $db.personas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuotasPrestamoTableAnnotationComposer get cuotaPrestamoId {
    final $$CuotasPrestamoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuotaPrestamoId,
      referencedTable: $db.cuotasPrestamo,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuotasPrestamoTableAnnotationComposer(
            $db: $db,
            $table: $db.cuotasPrestamo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ComprasDiferidasTableAnnotationComposer get compraDiferidaId {
    final $$ComprasDiferidasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraDiferidaId,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableAnnotationComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OcurrenciasChecklistTableAnnotationComposer get ocurrenciaChecklistId {
    final $$OcurrenciasChecklistTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ocurrenciaChecklistId,
      referencedTable: $db.ocurrenciasChecklist,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$OcurrenciasChecklistTableAnnotationComposer(
            $db: $db,
            $table: $db.ocurrenciasChecklist,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ocurrenciasChecklistRefs<T extends Object>(
    Expression<T> Function($$OcurrenciasChecklistTableAnnotationComposer a) f,
  ) {
    final $$OcurrenciasChecklistTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ocurrenciasChecklist,
      getReferencedColumn: (t) => t.movimientoId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$OcurrenciasChecklistTableAnnotationComposer(
            $db: $db,
            $table: $db.ocurrenciasChecklist,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> comprasDiferidasRefs<T extends Object>(
    Expression<T> Function($$ComprasDiferidasTableAnnotationComposer a) f,
  ) {
    final $$ComprasDiferidasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.movimientoId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableAnnotationComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MovimientosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MovimientosTable,
          Movimiento,
          $$MovimientosTableFilterComposer,
          $$MovimientosTableOrderingComposer,
          $$MovimientosTableAnnotationComposer,
          $$MovimientosTableCreateCompanionBuilder,
          $$MovimientosTableUpdateCompanionBuilder,
          (Movimiento, $$MovimientosTableReferences),
          Movimiento,
          PrefetchHooks Function({
            bool libroId,
            bool cuentaOrigenId,
            bool cuentaDestinoId,
            bool categoriaId,
            bool perfilId,
            bool personaId,
            bool cuotaPrestamoId,
            bool compraDiferidaId,
            bool ocurrenciaChecklistId,
            bool ocurrenciasChecklistRefs,
            bool comprasDiferidasRefs,
          })
        > {
  $$MovimientosTableTableManager(_$AppDatabase db, $MovimientosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MovimientosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MovimientosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MovimientosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> libroId = const Value.absent(),
                Value<TipoMovimiento> tipo = const Value.absent(),
                Value<Fecha> fecha = const Value.absent(),
                Value<Dinero> monto = const Value.absent(),
                Value<String?> cuentaOrigenId = const Value.absent(),
                Value<String?> cuentaDestinoId = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> perfilId = const Value.absent(),
                Value<String?> personaId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String?> cuotaPrestamoId = const Value.absent(),
                Value<String?> compraDiferidaId = const Value.absent(),
                Value<String?> ocurrenciaChecklistId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MovimientosCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                tipo: tipo,
                fecha: fecha,
                monto: monto,
                cuentaOrigenId: cuentaOrigenId,
                cuentaDestinoId: cuentaDestinoId,
                categoriaId: categoriaId,
                perfilId: perfilId,
                personaId: personaId,
                nota: nota,
                cuotaPrestamoId: cuotaPrestamoId,
                compraDiferidaId: compraDiferidaId,
                ocurrenciaChecklistId: ocurrenciaChecklistId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String libroId,
                required TipoMovimiento tipo,
                required Fecha fecha,
                required Dinero monto,
                Value<String?> cuentaOrigenId = const Value.absent(),
                Value<String?> cuentaDestinoId = const Value.absent(),
                Value<String?> categoriaId = const Value.absent(),
                Value<String?> perfilId = const Value.absent(),
                Value<String?> personaId = const Value.absent(),
                Value<String?> nota = const Value.absent(),
                Value<String?> cuotaPrestamoId = const Value.absent(),
                Value<String?> compraDiferidaId = const Value.absent(),
                Value<String?> ocurrenciaChecklistId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MovimientosCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                libroId: libroId,
                tipo: tipo,
                fecha: fecha,
                monto: monto,
                cuentaOrigenId: cuentaOrigenId,
                cuentaDestinoId: cuentaDestinoId,
                categoriaId: categoriaId,
                perfilId: perfilId,
                personaId: personaId,
                nota: nota,
                cuotaPrestamoId: cuotaPrestamoId,
                compraDiferidaId: compraDiferidaId,
                ocurrenciaChecklistId: ocurrenciaChecklistId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MovimientosTable, Movimiento>(table),
                  $$MovimientosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                libroId = false,
                cuentaOrigenId = false,
                cuentaDestinoId = false,
                categoriaId = false,
                perfilId = false,
                personaId = false,
                cuotaPrestamoId = false,
                compraDiferidaId = false,
                ocurrenciaChecklistId = false,
                ocurrenciasChecklistRefs = false,
                comprasDiferidasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ocurrenciasChecklistRefs) db.ocurrenciasChecklist,
                    if (comprasDiferidasRefs) db.comprasDiferidas,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libroId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.libroId,
                            referencedTable: $$MovimientosTableReferences._libroIdTable(db),
                            referencedColumn: $$MovimientosTableReferences._libroIdTable(db).id,
                          ) as T;
                        }
                        if (cuentaOrigenId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaOrigenId,
                            referencedTable: $$MovimientosTableReferences._cuentaOrigenIdTable(db),
                            referencedColumn: $$MovimientosTableReferences
                                ._cuentaOrigenIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cuentaDestinoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaDestinoId,
                            referencedTable: $$MovimientosTableReferences._cuentaDestinoIdTable(db),
                            referencedColumn: $$MovimientosTableReferences
                                ._cuentaDestinoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$MovimientosTableReferences._categoriaIdTable(db),
                            referencedColumn: $$MovimientosTableReferences._categoriaIdTable(db).id,
                          ) as T;
                        }
                        if (perfilId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.perfilId,
                            referencedTable: $$MovimientosTableReferences._perfilIdTable(db),
                            referencedColumn: $$MovimientosTableReferences._perfilIdTable(db).id,
                          ) as T;
                        }
                        if (personaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.personaId,
                            referencedTable: $$MovimientosTableReferences._personaIdTable(db),
                            referencedColumn: $$MovimientosTableReferences._personaIdTable(db).id,
                          ) as T;
                        }
                        if (cuotaPrestamoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuotaPrestamoId,
                            referencedTable: $$MovimientosTableReferences._cuotaPrestamoIdTable(db),
                            referencedColumn: $$MovimientosTableReferences
                                ._cuotaPrestamoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (compraDiferidaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.compraDiferidaId,
                            referencedTable: $$MovimientosTableReferences._compraDiferidaIdTable(
                              db,
                            ),
                            referencedColumn: $$MovimientosTableReferences
                                ._compraDiferidaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (ocurrenciaChecklistId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.ocurrenciaChecklistId,
                            referencedTable: $$MovimientosTableReferences
                                ._ocurrenciaChecklistIdTable(db),
                            referencedColumn: $$MovimientosTableReferences
                                ._ocurrenciaChecklistIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ocurrenciasChecklistRefs)
                        await $_getPrefetchedData<
                          Movimiento,
                          $MovimientosTable,
                          OcurrenciaChecklist
                        >(
                          currentTable: table,
                          referencedTable: $$MovimientosTableReferences
                              ._ocurrenciasChecklistRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MovimientosTableReferences(db, table, p0).ocurrenciasChecklistRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.movimientoId == item.id),
                          typedResults: items,
                        ),
                      if (comprasDiferidasRefs)
                        await $_getPrefetchedData<Movimiento, $MovimientosTable, CompraDiferida>(
                          currentTable: table,
                          referencedTable: $$MovimientosTableReferences._comprasDiferidasRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $$MovimientosTableReferences(db, table, p0).comprasDiferidasRefs,
                          referencedItemsForCurrentItem: (item, referencedItems) =>
                              referencedItems.where((e) => e.movimientoId == item.id),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MovimientosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MovimientosTable,
      Movimiento,
      $$MovimientosTableFilterComposer,
      $$MovimientosTableOrderingComposer,
      $$MovimientosTableAnnotationComposer,
      $$MovimientosTableCreateCompanionBuilder,
      $$MovimientosTableUpdateCompanionBuilder,
      (Movimiento, $$MovimientosTableReferences),
      Movimiento,
      PrefetchHooks Function({
        bool libroId,
        bool cuentaOrigenId,
        bool cuentaDestinoId,
        bool categoriaId,
        bool perfilId,
        bool personaId,
        bool cuotaPrestamoId,
        bool compraDiferidaId,
        bool ocurrenciaChecklistId,
        bool ocurrenciasChecklistRefs,
        bool comprasDiferidasRefs,
      })
    >;
typedef $$AtajosTableCreateCompanionBuilder = AtajosCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String nombre,
  Value<Dinero?> monto,
  required String libroId,
  required String categoriaId,
  Value<String?> cuentaId,
  Value<String?> perfilId,
  Value<int> orden,
  Value<int> rowid,
});
typedef $$AtajosTableUpdateCompanionBuilder = AtajosCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> nombre,
  Value<Dinero?> monto,
  Value<String> libroId,
  Value<String> categoriaId,
  Value<String?> cuentaId,
  Value<String?> perfilId,
  Value<int> orden,
  Value<int> rowid,
});

final class $$AtajosTableReferences extends BaseReferences<_$AppDatabase, $AtajosTable, Atajo> {
  $$AtajosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LibrosTable _libroIdTable(_$AppDatabase db) =>
      db.libros.createAlias('atajos__libro_id__libros__id');

  $$LibrosTableProcessedTableManager get libroId {
    final $_column = $_itemColumn<String>('libro_id')!;

    final manager = $$LibrosTableTableManager(
      $_db,
      $_db.libros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_libroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('atajos__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<String>('categoria_id')!;

    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $CuentasTable _cuentaIdTable(_$AppDatabase db) =>
      db.cuentas.createAlias('atajos__cuenta_id__cuentas__id');

  $$CuentasTableProcessedTableManager? get cuentaId {
    final $_column = $_itemColumn<String>('cuenta_id');
    if ($_column == null) return null;
    final manager = $$CuentasTableTableManager(
      $_db,
      $_db.cuentas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cuentaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }

  static $PerfilesTable _perfilIdTable(_$AppDatabase db) =>
      db.perfiles.createAlias('atajos__perfil_id__perfiles__id');

  $$PerfilesTableProcessedTableManager? get perfilId {
    final $_column = $_itemColumn<String>('perfil_id');
    if ($_column == null) return null;
    final manager = $$PerfilesTableTableManager(
      $_db,
      $_db.perfiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AtajosTableFilterComposer extends Composer<_$AppDatabase, $AtajosTable> {
  $$AtajosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Dinero?, Dinero, int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnFilters(column));

  $$LibrosTableFilterComposer get libroId {
    final $$LibrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableFilterComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableFilterComposer get cuentaId {
    final $$CuentasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableFilterComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PerfilesTableFilterComposer get perfilId {
    final $$PerfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfiles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PerfilesTableFilterComposer(
            $db: $db,
            $table: $db.perfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtajosTableOrderingComposer extends Composer<_$AppDatabase, $AtajosTable> {
  $$AtajosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnOrderings(column));

  $$LibrosTableOrderingComposer get libroId {
    final $$LibrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableOrderingComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableOrderingComposer get cuentaId {
    final $$CuentasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableOrderingComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PerfilesTableOrderingComposer get perfilId {
    final $$PerfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfiles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PerfilesTableOrderingComposer(
            $db: $db,
            $table: $db.perfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtajosTableAnnotationComposer extends Composer<_$AppDatabase, $AtajosTable> {
  $$AtajosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero?, int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  $$LibrosTableAnnotationComposer get libroId {
    final $$LibrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.libroId,
      referencedTable: $db.libros,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$LibrosTableAnnotationComposer(
            $db: $db,
            $table: $db.libros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CuentasTableAnnotationComposer get cuentaId {
    final $$CuentasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cuentaId,
      referencedTable: $db.cuentas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CuentasTableAnnotationComposer(
            $db: $db,
            $table: $db.cuentas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PerfilesTableAnnotationComposer get perfilId {
    final $$PerfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfiles,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$PerfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.perfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AtajosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AtajosTable,
          Atajo,
          $$AtajosTableFilterComposer,
          $$AtajosTableOrderingComposer,
          $$AtajosTableAnnotationComposer,
          $$AtajosTableCreateCompanionBuilder,
          $$AtajosTableUpdateCompanionBuilder,
          (Atajo, $$AtajosTableReferences),
          Atajo,
          PrefetchHooks Function({bool libroId, bool categoriaId, bool cuentaId, bool perfilId})
        > {
  $$AtajosTableTableManager(_$AppDatabase db, $AtajosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AtajosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AtajosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AtajosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<Dinero?> monto = const Value.absent(),
                Value<String> libroId = const Value.absent(),
                Value<String> categoriaId = const Value.absent(),
                Value<String?> cuentaId = const Value.absent(),
                Value<String?> perfilId = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtajosCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                monto: monto,
                libroId: libroId,
                categoriaId: categoriaId,
                cuentaId: cuentaId,
                perfilId: perfilId,
                orden: orden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String nombre,
                Value<Dinero?> monto = const Value.absent(),
                required String libroId,
                required String categoriaId,
                Value<String?> cuentaId = const Value.absent(),
                Value<String?> perfilId = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AtajosCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                nombre: nombre,
                monto: monto,
                libroId: libroId,
                categoriaId: categoriaId,
                cuentaId: cuentaId,
                perfilId: perfilId,
                orden: orden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AtajosTable, Atajo>(table),
                  $$AtajosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({libroId = false, categoriaId = false, cuentaId = false, perfilId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (libroId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.libroId,
                            referencedTable: $$AtajosTableReferences._libroIdTable(db),
                            referencedColumn: $$AtajosTableReferences._libroIdTable(db).id,
                          ) as T;
                        }
                        if (categoriaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoriaId,
                            referencedTable: $$AtajosTableReferences._categoriaIdTable(db),
                            referencedColumn: $$AtajosTableReferences._categoriaIdTable(db).id,
                          ) as T;
                        }
                        if (cuentaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cuentaId,
                            referencedTable: $$AtajosTableReferences._cuentaIdTable(db),
                            referencedColumn: $$AtajosTableReferences._cuentaIdTable(db).id,
                          ) as T;
                        }
                        if (perfilId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.perfilId,
                            referencedTable: $$AtajosTableReferences._perfilIdTable(db),
                            referencedColumn: $$AtajosTableReferences._perfilIdTable(db).id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$AtajosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AtajosTable,
      Atajo,
      $$AtajosTableFilterComposer,
      $$AtajosTableOrderingComposer,
      $$AtajosTableAnnotationComposer,
      $$AtajosTableCreateCompanionBuilder,
      $$AtajosTableUpdateCompanionBuilder,
      (Atajo, $$AtajosTableReferences),
      Atajo,
      PrefetchHooks Function({bool libroId, bool categoriaId, bool cuentaId, bool perfilId})
    >;
typedef $$RolesAnualesTableCreateCompanionBuilder = RolesAnualesCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required int anio,
  required Dinero haber,
  required Dinero sbu,
  Value<int> rowid,
});
typedef $$RolesAnualesTableUpdateCompanionBuilder = RolesAnualesCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<int> anio,
  Value<Dinero> haber,
  Value<Dinero> sbu,
  Value<int> rowid,
});

final class $$RolesAnualesTableReferences
    extends BaseReferences<_$AppDatabase, $RolesAnualesTable, RolAnual> {
  $$RolesAnualesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RolConceptosTable, List<RolConcepto>> _rolConceptosRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.rolConceptos,
    aliasName: 'roles_anuales__id__rol_conceptos__rol_id',
  );

  $$RolConceptosTableProcessedTableManager get rolConceptosRefs {
    final manager = $$RolConceptosTableTableManager(
      $_db,
      $_db.rolConceptos,
    ).filter((f) => f.rolId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_rolConceptosRefsTable($_db));
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$RolesAnualesTableFilterComposer extends Composer<_$AppDatabase, $RolesAnualesTable> {
  $$RolesAnualesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get anio =>
      $composableBuilder(column: $table.anio, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get haber => $composableBuilder(
    column: $table.haber,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get sbu => $composableBuilder(
    column: $table.sbu,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> rolConceptosRefs(
    Expression<bool> Function($$RolConceptosTableFilterComposer f) f,
  ) {
    final $$RolConceptosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rolConceptos,
      getReferencedColumn: (t) => t.rolId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RolConceptosTableFilterComposer(
            $db: $db,
            $table: $db.rolConceptos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RolesAnualesTableOrderingComposer extends Composer<_$AppDatabase, $RolesAnualesTable> {
  $$RolesAnualesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anio =>
      $composableBuilder(column: $table.anio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get haber =>
      $composableBuilder(column: $table.haber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sbu =>
      $composableBuilder(column: $table.sbu, builder: (column) => ColumnOrderings(column));
}

class $$RolesAnualesTableAnnotationComposer extends Composer<_$AppDatabase, $RolesAnualesTable> {
  $$RolesAnualesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<int> get anio =>
      $composableBuilder(column: $table.anio, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get haber =>
      $composableBuilder(column: $table.haber, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get sbu =>
      $composableBuilder(column: $table.sbu, builder: (column) => column);

  Expression<T> rolConceptosRefs<T extends Object>(
    Expression<T> Function($$RolConceptosTableAnnotationComposer a) f,
  ) {
    final $$RolConceptosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rolConceptos,
      getReferencedColumn: (t) => t.rolId,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RolConceptosTableAnnotationComposer(
            $db: $db,
            $table: $db.rolConceptos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RolesAnualesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RolesAnualesTable,
          RolAnual,
          $$RolesAnualesTableFilterComposer,
          $$RolesAnualesTableOrderingComposer,
          $$RolesAnualesTableAnnotationComposer,
          $$RolesAnualesTableCreateCompanionBuilder,
          $$RolesAnualesTableUpdateCompanionBuilder,
          (RolAnual, $$RolesAnualesTableReferences),
          RolAnual,
          PrefetchHooks Function({bool rolConceptosRefs})
        > {
  $$RolesAnualesTableTableManager(_$AppDatabase db, $RolesAnualesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RolesAnualesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RolesAnualesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RolesAnualesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<int> anio = const Value.absent(),
                Value<Dinero> haber = const Value.absent(),
                Value<Dinero> sbu = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RolesAnualesCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                anio: anio,
                haber: haber,
                sbu: sbu,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required int anio,
                required Dinero haber,
                required Dinero sbu,
                Value<int> rowid = const Value.absent(),
              }) => RolesAnualesCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                anio: anio,
                haber: haber,
                sbu: sbu,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RolesAnualesTable, RolAnual>(table),
                  $$RolesAnualesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({rolConceptosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (rolConceptosRefs) db.rolConceptos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (rolConceptosRefs)
                    await $_getPrefetchedData<RolAnual, $RolesAnualesTable, RolConcepto>(
                      currentTable: table,
                      referencedTable: $$RolesAnualesTableReferences._rolConceptosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RolesAnualesTableReferences(db, table, p0).rolConceptosRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.rolId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RolesAnualesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RolesAnualesTable,
      RolAnual,
      $$RolesAnualesTableFilterComposer,
      $$RolesAnualesTableOrderingComposer,
      $$RolesAnualesTableAnnotationComposer,
      $$RolesAnualesTableCreateCompanionBuilder,
      $$RolesAnualesTableUpdateCompanionBuilder,
      (RolAnual, $$RolesAnualesTableReferences),
      RolAnual,
      PrefetchHooks Function({bool rolConceptosRefs})
    >;
typedef $$RolConceptosTableCreateCompanionBuilder = RolConceptosCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String rolId,
  required String nombre,
  required TipoConceptoRol tipo,
  required BaseCalculoRol baseCalculo,
  Value<int> valor,
  Value<bool> descontadoEnRol,
  Value<int> orden,
  Value<int> rowid,
});
typedef $$RolConceptosTableUpdateCompanionBuilder = RolConceptosCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> rolId,
  Value<String> nombre,
  Value<TipoConceptoRol> tipo,
  Value<BaseCalculoRol> baseCalculo,
  Value<int> valor,
  Value<bool> descontadoEnRol,
  Value<int> orden,
  Value<int> rowid,
});

final class $$RolConceptosTableReferences
    extends BaseReferences<_$AppDatabase, $RolConceptosTable, RolConcepto> {
  $$RolConceptosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RolesAnualesTable _rolIdTable(_$AppDatabase db) =>
      db.rolesAnuales.createAlias('rol_conceptos__rol_id__roles_anuales__id');

  $$RolesAnualesTableProcessedTableManager get rolId {
    final $_column = $_itemColumn<String>('rol_id')!;

    final manager = $$RolesAnualesTableTableManager(
      $_db,
      $_db.rolesAnuales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_rolIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RolConceptosTableFilterComposer extends Composer<_$AppDatabase, $RolConceptosTable> {
  $$RolConceptosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TipoConceptoRol, TipoConceptoRol, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<BaseCalculoRol, BaseCalculoRol, String> get baseCalculo =>
      $composableBuilder(
        column: $table.baseCalculo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get descontadoEnRol => $composableBuilder(
    column: $table.descontadoEnRol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnFilters(column));

  $$RolesAnualesTableFilterComposer get rolId {
    final $$RolesAnualesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rolId,
      referencedTable: $db.rolesAnuales,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RolesAnualesTableFilterComposer(
            $db: $db,
            $table: $db.rolesAnuales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RolConceptosTableOrderingComposer extends Composer<_$AppDatabase, $RolConceptosTable> {
  $$RolConceptosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseCalculo =>
      $composableBuilder(column: $table.baseCalculo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get descontadoEnRol => $composableBuilder(
    column: $table.descontadoEnRol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => ColumnOrderings(column));

  $$RolesAnualesTableOrderingComposer get rolId {
    final $$RolesAnualesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rolId,
      referencedTable: $db.rolesAnuales,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RolesAnualesTableOrderingComposer(
            $db: $db,
            $table: $db.rolesAnuales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RolConceptosTableAnnotationComposer extends Composer<_$AppDatabase, $RolConceptosTable> {
  $$RolConceptosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoConceptoRol, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BaseCalculoRol, String> get baseCalculo =>
      $composableBuilder(column: $table.baseCalculo, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<bool> get descontadoEnRol =>
      $composableBuilder(column: $table.descontadoEnRol, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  $$RolesAnualesTableAnnotationComposer get rolId {
    final $$RolesAnualesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.rolId,
      referencedTable: $db.rolesAnuales,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$RolesAnualesTableAnnotationComposer(
            $db: $db,
            $table: $db.rolesAnuales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RolConceptosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RolConceptosTable,
          RolConcepto,
          $$RolConceptosTableFilterComposer,
          $$RolConceptosTableOrderingComposer,
          $$RolConceptosTableAnnotationComposer,
          $$RolConceptosTableCreateCompanionBuilder,
          $$RolConceptosTableUpdateCompanionBuilder,
          (RolConcepto, $$RolConceptosTableReferences),
          RolConcepto,
          PrefetchHooks Function({bool rolId})
        > {
  $$RolConceptosTableTableManager(_$AppDatabase db, $RolConceptosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RolConceptosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RolConceptosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RolConceptosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> rolId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<TipoConceptoRol> tipo = const Value.absent(),
                Value<BaseCalculoRol> baseCalculo = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<bool> descontadoEnRol = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RolConceptosCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                rolId: rolId,
                nombre: nombre,
                tipo: tipo,
                baseCalculo: baseCalculo,
                valor: valor,
                descontadoEnRol: descontadoEnRol,
                orden: orden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String rolId,
                required String nombre,
                required TipoConceptoRol tipo,
                required BaseCalculoRol baseCalculo,
                Value<int> valor = const Value.absent(),
                Value<bool> descontadoEnRol = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RolConceptosCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                rolId: rolId,
                nombre: nombre,
                tipo: tipo,
                baseCalculo: baseCalculo,
                valor: valor,
                descontadoEnRol: descontadoEnRol,
                orden: orden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RolConceptosTable, RolConcepto>(table),
                  $$RolConceptosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({rolId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (rolId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.rolId,
                        referencedTable: $$RolConceptosTableReferences._rolIdTable(db),
                        referencedColumn: $$RolConceptosTableReferences._rolIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RolConceptosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RolConceptosTable,
      RolConcepto,
      $$RolConceptosTableFilterComposer,
      $$RolConceptosTableOrderingComposer,
      $$RolConceptosTableAnnotationComposer,
      $$RolConceptosTableCreateCompanionBuilder,
      $$RolConceptosTableUpdateCompanionBuilder,
      (RolConcepto, $$RolConceptosTableReferences),
      RolConcepto,
      PrefetchHooks Function({bool rolId})
    >;
typedef $$PresupuestosTableCreateCompanionBuilder = PresupuestosCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String categoriaId,
  required Periodo desdePeriodo,
  required Dinero monto,
  Value<int> rowid,
});
typedef $$PresupuestosTableUpdateCompanionBuilder = PresupuestosCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> categoriaId,
  Value<Periodo> desdePeriodo,
  Value<Dinero> monto,
  Value<int> rowid,
});

final class $$PresupuestosTableReferences
    extends BaseReferences<_$AppDatabase, $PresupuestosTable, Presupuesto> {
  $$PresupuestosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('presupuestos__categoria_id__categorias__id');

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<String>('categoria_id')!;

    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PresupuestosTableFilterComposer extends Composer<_$AppDatabase, $PresupuestosTable> {
  $$PresupuestosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Periodo, Periodo, String> get desdePeriodo => $composableBuilder(
    column: $table.desdePeriodo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PresupuestosTableOrderingComposer extends Composer<_$AppDatabase, $PresupuestosTable> {
  $$PresupuestosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desdePeriodo =>
      $composableBuilder(column: $table.desdePeriodo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => ColumnOrderings(column));

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PresupuestosTableAnnotationComposer extends Composer<_$AppDatabase, $PresupuestosTable> {
  $$PresupuestosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Periodo, String> get desdePeriodo =>
      $composableBuilder(column: $table.desdePeriodo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PresupuestosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PresupuestosTable,
          Presupuesto,
          $$PresupuestosTableFilterComposer,
          $$PresupuestosTableOrderingComposer,
          $$PresupuestosTableAnnotationComposer,
          $$PresupuestosTableCreateCompanionBuilder,
          $$PresupuestosTableUpdateCompanionBuilder,
          (Presupuesto, $$PresupuestosTableReferences),
          Presupuesto,
          PrefetchHooks Function({bool categoriaId})
        > {
  $$PresupuestosTableTableManager(_$AppDatabase db, $PresupuestosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PresupuestosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PresupuestosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PresupuestosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> categoriaId = const Value.absent(),
                Value<Periodo> desdePeriodo = const Value.absent(),
                Value<Dinero> monto = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PresupuestosCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                categoriaId: categoriaId,
                desdePeriodo: desdePeriodo,
                monto: monto,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String categoriaId,
                required Periodo desdePeriodo,
                required Dinero monto,
                Value<int> rowid = const Value.absent(),
              }) => PresupuestosCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                categoriaId: categoriaId,
                desdePeriodo: desdePeriodo,
                monto: monto,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PresupuestosTable, Presupuesto>(table),
                  $$PresupuestosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoriaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (categoriaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoriaId,
                        referencedTable: $$PresupuestosTableReferences._categoriaIdTable(db),
                        referencedColumn: $$PresupuestosTableReferences._categoriaIdTable(db).id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PresupuestosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PresupuestosTable,
      Presupuesto,
      $$PresupuestosTableFilterComposer,
      $$PresupuestosTableOrderingComposer,
      $$PresupuestosTableAnnotationComposer,
      $$PresupuestosTableCreateCompanionBuilder,
      $$PresupuestosTableUpdateCompanionBuilder,
      (Presupuesto, $$PresupuestosTableReferences),
      Presupuesto,
      PrefetchHooks Function({bool categoriaId})
    >;
typedef $$CuotasDiferidasTableCreateCompanionBuilder = CuotasDiferidasCompanion Function({
  required String id,
  required int creadoEn,
  required int actualizadoEn,
  Value<int?> eliminadoEn,
  required String dispositivoId,
  required String compraDiferidaId,
  required int numero,
  required Periodo ciclo,
  required Dinero capital,
  Value<Dinero> interes,
  required EstadoCuota estado,
  Value<int> rowid,
});
typedef $$CuotasDiferidasTableUpdateCompanionBuilder = CuotasDiferidasCompanion Function({
  Value<String> id,
  Value<int> creadoEn,
  Value<int> actualizadoEn,
  Value<int?> eliminadoEn,
  Value<String> dispositivoId,
  Value<String> compraDiferidaId,
  Value<int> numero,
  Value<Periodo> ciclo,
  Value<Dinero> capital,
  Value<Dinero> interes,
  Value<EstadoCuota> estado,
  Value<int> rowid,
});

final class $$CuotasDiferidasTableReferences
    extends BaseReferences<_$AppDatabase, $CuotasDiferidasTable, CuotaDiferida> {
  $$CuotasDiferidasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ComprasDiferidasTable _compraDiferidaIdTable(_$AppDatabase db) => db.comprasDiferidas
      .createAlias('cuotas_diferidas__compra_diferida_id__compras_diferidas__id');

  $$ComprasDiferidasTableProcessedTableManager get compraDiferidaId {
    final $_column = $_itemColumn<String>('compra_diferida_id')!;

    final manager = $$ComprasDiferidasTableTableManager(
      $_db,
      $_db.comprasDiferidas,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_compraDiferidaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CuotasDiferidasTableFilterComposer extends Composer<_$AppDatabase, $CuotasDiferidasTable> {
  $$CuotasDiferidasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Periodo, Periodo, String> get ciclo => $composableBuilder(
    column: $table.ciclo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get capital => $composableBuilder(
    column: $table.capital,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Dinero, Dinero, int> get interes => $composableBuilder(
    column: $table.interes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoCuota, EstadoCuota, String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ComprasDiferidasTableFilterComposer get compraDiferidaId {
    final $$ComprasDiferidasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraDiferidaId,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableFilterComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CuotasDiferidasTableOrderingComposer
    extends Composer<_$AppDatabase, $CuotasDiferidasTable> {
  $$CuotasDiferidasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ciclo =>
      $composableBuilder(column: $table.ciclo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get capital =>
      $composableBuilder(column: $table.capital, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get interes =>
      $composableBuilder(column: $table.interes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => ColumnOrderings(column));

  $$ComprasDiferidasTableOrderingComposer get compraDiferidaId {
    final $$ComprasDiferidasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraDiferidaId,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableOrderingComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CuotasDiferidasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CuotasDiferidasTable> {
  $$CuotasDiferidasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get actualizadoEn =>
      $composableBuilder(column: $table.actualizadoEn, builder: (column) => column);

  GeneratedColumn<int> get eliminadoEn =>
      $composableBuilder(column: $table.eliminadoEn, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId =>
      $composableBuilder(column: $table.dispositivoId, builder: (column) => column);

  GeneratedColumn<int> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Periodo, String> get ciclo =>
      $composableBuilder(column: $table.ciclo, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get capital =>
      $composableBuilder(column: $table.capital, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Dinero, int> get interes =>
      $composableBuilder(column: $table.interes, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EstadoCuota, String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  $$ComprasDiferidasTableAnnotationComposer get compraDiferidaId {
    final $$ComprasDiferidasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.compraDiferidaId,
      referencedTable: $db.comprasDiferidas,
      getReferencedColumn: (t) => t.id,
      builder: (joinBuilder, {$addJoinBuilderToRootComposer, $removeJoinBuilderFromRootComposer}) =>
          $$ComprasDiferidasTableAnnotationComposer(
            $db: $db,
            $table: $db.comprasDiferidas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer: $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CuotasDiferidasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CuotasDiferidasTable,
          CuotaDiferida,
          $$CuotasDiferidasTableFilterComposer,
          $$CuotasDiferidasTableOrderingComposer,
          $$CuotasDiferidasTableAnnotationComposer,
          $$CuotasDiferidasTableCreateCompanionBuilder,
          $$CuotasDiferidasTableUpdateCompanionBuilder,
          (CuotaDiferida, $$CuotasDiferidasTableReferences),
          CuotaDiferida,
          PrefetchHooks Function({bool compraDiferidaId})
        > {
  $$CuotasDiferidasTableTableManager(_$AppDatabase db, $CuotasDiferidasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CuotasDiferidasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CuotasDiferidasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CuotasDiferidasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> creadoEn = const Value.absent(),
                Value<int> actualizadoEn = const Value.absent(),
                Value<int?> eliminadoEn = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String> compraDiferidaId = const Value.absent(),
                Value<int> numero = const Value.absent(),
                Value<Periodo> ciclo = const Value.absent(),
                Value<Dinero> capital = const Value.absent(),
                Value<Dinero> interes = const Value.absent(),
                Value<EstadoCuota> estado = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CuotasDiferidasCompanion(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                compraDiferidaId: compraDiferidaId,
                numero: numero,
                ciclo: ciclo,
                capital: capital,
                interes: interes,
                estado: estado,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int creadoEn,
                required int actualizadoEn,
                Value<int?> eliminadoEn = const Value.absent(),
                required String dispositivoId,
                required String compraDiferidaId,
                required int numero,
                required Periodo ciclo,
                required Dinero capital,
                Value<Dinero> interes = const Value.absent(),
                required EstadoCuota estado,
                Value<int> rowid = const Value.absent(),
              }) => CuotasDiferidasCompanion.insert(
                id: id,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                eliminadoEn: eliminadoEn,
                dispositivoId: dispositivoId,
                compraDiferidaId: compraDiferidaId,
                numero: numero,
                ciclo: ciclo,
                capital: capital,
                interes: interes,
                estado: estado,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CuotasDiferidasTable, CuotaDiferida>(table),
                  $$CuotasDiferidasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({compraDiferidaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (compraDiferidaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.compraDiferidaId,
                        referencedTable: $$CuotasDiferidasTableReferences._compraDiferidaIdTable(
                          db,
                        ),
                        referencedColumn: $$CuotasDiferidasTableReferences
                            ._compraDiferidaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CuotasDiferidasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CuotasDiferidasTable,
      CuotaDiferida,
      $$CuotasDiferidasTableFilterComposer,
      $$CuotasDiferidasTableOrderingComposer,
      $$CuotasDiferidasTableAnnotationComposer,
      $$CuotasDiferidasTableCreateCompanionBuilder,
      $$CuotasDiferidasTableUpdateCompanionBuilder,
      (CuotaDiferida, $$CuotasDiferidasTableReferences),
      CuotaDiferida,
      PrefetchHooks Function({bool compraDiferidaId})
    >;
typedef $$AjustesTableCreateCompanionBuilder = AjustesCompanion Function({
  required String clave,
  required String valor,
  Value<int> rowid,
});
typedef $$AjustesTableUpdateCompanionBuilder = AjustesCompanion Function({
  Value<String> clave,
  Value<String> valor,
  Value<int> rowid,
});

class $$AjustesTableFilterComposer extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => ColumnFilters(column));
}

class $$AjustesTableOrderingComposer extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => ColumnOrderings(column));
}

class $$AjustesTableAnnotationComposer extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$AjustesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AjustesTable,
          Ajuste,
          $$AjustesTableFilterComposer,
          $$AjustesTableOrderingComposer,
          $$AjustesTableAnnotationComposer,
          $$AjustesTableCreateCompanionBuilder,
          $$AjustesTableUpdateCompanionBuilder,
          (Ajuste, BaseReferences<_$AppDatabase, $AjustesTable, Ajuste>),
          Ajuste,
          PrefetchHooks Function()
        > {
  $$AjustesTableTableManager(_$AppDatabase db, $AjustesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AjustesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AjustesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AjustesCompanion(clave: clave, valor: valor, rowid: rowid),
          createCompanionCallback: ({
            required String clave,
            required String valor,
            Value<int> rowid = const Value.absent(),
          }) => AjustesCompanion.insert(clave: clave, valor: valor, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesTable, Ajuste>(table),
                  BaseReferences<_$AppDatabase, $AjustesTable, Ajuste>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AjustesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AjustesTable,
      Ajuste,
      $$AjustesTableFilterComposer,
      $$AjustesTableOrderingComposer,
      $$AjustesTableAnnotationComposer,
      $$AjustesTableCreateCompanionBuilder,
      $$AjustesTableUpdateCompanionBuilder,
      (Ajuste, BaseReferences<_$AppDatabase, $AjustesTable, Ajuste>),
      Ajuste,
      PrefetchHooks Function()
    >;
typedef $$RegistroCambiosTableCreateCompanionBuilder = RegistroCambiosCompanion Function({
  Value<int> id,
  required String tabla,
  required String registroId,
  required String operacion,
  required int momento,
});
typedef $$RegistroCambiosTableUpdateCompanionBuilder = RegistroCambiosCompanion Function({
  Value<int> id,
  Value<String> tabla,
  Value<String> registroId,
  Value<String> operacion,
  Value<int> momento,
});

class $$RegistroCambiosTableFilterComposer extends Composer<_$AppDatabase, $RegistroCambiosTable> {
  $$RegistroCambiosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tabla =>
      $composableBuilder(column: $table.tabla, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get registroId =>
      $composableBuilder(column: $table.registroId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operacion =>
      $composableBuilder(column: $table.operacion, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get momento =>
      $composableBuilder(column: $table.momento, builder: (column) => ColumnFilters(column));
}

class $$RegistroCambiosTableOrderingComposer
    extends Composer<_$AppDatabase, $RegistroCambiosTable> {
  $$RegistroCambiosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tabla =>
      $composableBuilder(column: $table.tabla, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get registroId =>
      $composableBuilder(column: $table.registroId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operacion =>
      $composableBuilder(column: $table.operacion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get momento =>
      $composableBuilder(column: $table.momento, builder: (column) => ColumnOrderings(column));
}

class $$RegistroCambiosTableAnnotationComposer
    extends Composer<_$AppDatabase, $RegistroCambiosTable> {
  $$RegistroCambiosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tabla =>
      $composableBuilder(column: $table.tabla, builder: (column) => column);

  GeneratedColumn<String> get registroId =>
      $composableBuilder(column: $table.registroId, builder: (column) => column);

  GeneratedColumn<String> get operacion =>
      $composableBuilder(column: $table.operacion, builder: (column) => column);

  GeneratedColumn<int> get momento =>
      $composableBuilder(column: $table.momento, builder: (column) => column);
}

class $$RegistroCambiosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RegistroCambiosTable,
          RegistroCambio,
          $$RegistroCambiosTableFilterComposer,
          $$RegistroCambiosTableOrderingComposer,
          $$RegistroCambiosTableAnnotationComposer,
          $$RegistroCambiosTableCreateCompanionBuilder,
          $$RegistroCambiosTableUpdateCompanionBuilder,
          (RegistroCambio, BaseReferences<_$AppDatabase, $RegistroCambiosTable, RegistroCambio>),
          RegistroCambio,
          PrefetchHooks Function()
        > {
  $$RegistroCambiosTableTableManager(_$AppDatabase db, $RegistroCambiosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistroCambiosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistroCambiosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistroCambiosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tabla = const Value.absent(),
                Value<String> registroId = const Value.absent(),
                Value<String> operacion = const Value.absent(),
                Value<int> momento = const Value.absent(),
              }) => RegistroCambiosCompanion(
                id: id,
                tabla: tabla,
                registroId: registroId,
                operacion: operacion,
                momento: momento,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tabla,
                required String registroId,
                required String operacion,
                required int momento,
              }) => RegistroCambiosCompanion.insert(
                id: id,
                tabla: tabla,
                registroId: registroId,
                operacion: operacion,
                momento: momento,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RegistroCambiosTable, RegistroCambio>(table),
                  BaseReferences<_$AppDatabase, $RegistroCambiosTable, RegistroCambio>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RegistroCambiosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RegistroCambiosTable,
      RegistroCambio,
      $$RegistroCambiosTableFilterComposer,
      $$RegistroCambiosTableOrderingComposer,
      $$RegistroCambiosTableAnnotationComposer,
      $$RegistroCambiosTableCreateCompanionBuilder,
      $$RegistroCambiosTableUpdateCompanionBuilder,
      (RegistroCambio, BaseReferences<_$AppDatabase, $RegistroCambiosTable, RegistroCambio>),
      RegistroCambio,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LibrosTableTableManager get libros => $$LibrosTableTableManager(_db, _db.libros);
  $$PersonasTableTableManager get personas => $$PersonasTableTableManager(_db, _db.personas);
  $$CuentasTableTableManager get cuentas => $$CuentasTableTableManager(_db, _db.cuentas);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$PerfilesTableTableManager get perfiles => $$PerfilesTableTableManager(_db, _db.perfiles);
  $$PrestamosTableTableManager get prestamos => $$PrestamosTableTableManager(_db, _db.prestamos);
  $$CuotasPrestamoTableTableManager get cuotasPrestamo =>
      $$CuotasPrestamoTableTableManager(_db, _db.cuotasPrestamo);
  $$MetasAhorroTableTableManager get metasAhorro =>
      $$MetasAhorroTableTableManager(_db, _db.metasAhorro);
  $$PagosRecurrentesTableTableManager get pagosRecurrentes =>
      $$PagosRecurrentesTableTableManager(_db, _db.pagosRecurrentes);
  $$OcurrenciasChecklistTableTableManager get ocurrenciasChecklist =>
      $$OcurrenciasChecklistTableTableManager(_db, _db.ocurrenciasChecklist);
  $$ComprasDiferidasTableTableManager get comprasDiferidas =>
      $$ComprasDiferidasTableTableManager(_db, _db.comprasDiferidas);
  $$MovimientosTableTableManager get movimientos =>
      $$MovimientosTableTableManager(_db, _db.movimientos);
  $$AtajosTableTableManager get atajos => $$AtajosTableTableManager(_db, _db.atajos);
  $$RolesAnualesTableTableManager get rolesAnuales =>
      $$RolesAnualesTableTableManager(_db, _db.rolesAnuales);
  $$RolConceptosTableTableManager get rolConceptos =>
      $$RolConceptosTableTableManager(_db, _db.rolConceptos);
  $$PresupuestosTableTableManager get presupuestos =>
      $$PresupuestosTableTableManager(_db, _db.presupuestos);
  $$CuotasDiferidasTableTableManager get cuotasDiferidas =>
      $$CuotasDiferidasTableTableManager(_db, _db.cuotasDiferidas);
  $$AjustesTableTableManager get ajustes => $$AjustesTableTableManager(_db, _db.ajustes);
  $$RegistroCambiosTableTableManager get registroCambios =>
      $$RegistroCambiosTableTableManager(_db, _db.registroCambios);
}
