// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $KartuKeluargaTableTable extends KartuKeluargaTable
    with TableInfo<$KartuKeluargaTableTable, KartuKeluargaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KartuKeluargaTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noKkMeta = const VerificationMeta('noKk');
  @override
  late final GeneratedColumn<String> noKk = GeneratedColumn<String>(
    'no_kk',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 16,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jenisKkMeta = const VerificationMeta(
    'jenisKk',
  );
  @override
  late final GeneratedColumn<String> jenisKk = GeneratedColumn<String>(
    'jenis_kk',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tetap'),
  );
  static const VerificationMeta _alamatMeta = const VerificationMeta('alamat');
  @override
  late final GeneratedColumn<String> alamat = GeneratedColumn<String>(
    'alamat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rtMeta = const VerificationMeta('rt');
  @override
  late final GeneratedColumn<String> rt = GeneratedColumn<String>(
    'rt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rwMeta = const VerificationMeta('rw');
  @override
  late final GeneratedColumn<String> rw = GeneratedColumn<String>(
    'rw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kelurahanMeta = const VerificationMeta(
    'kelurahan',
  );
  @override
  late final GeneratedColumn<String> kelurahan = GeneratedColumn<String>(
    'kelurahan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kecamatanMeta = const VerificationMeta(
    'kecamatan',
  );
  @override
  late final GeneratedColumn<String> kecamatan = GeneratedColumn<String>(
    'kecamatan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kabupatenMeta = const VerificationMeta(
    'kabupaten',
  );
  @override
  late final GeneratedColumn<String> kabupaten = GeneratedColumn<String>(
    'kabupaten',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _provinsiMeta = const VerificationMeta(
    'provinsi',
  );
  @override
  late final GeneratedColumn<String> provinsi = GeneratedColumn<String>(
    'provinsi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    noKk,
    jenisKk,
    alamat,
    rt,
    rw,
    kelurahan,
    kecamatan,
    kabupaten,
    provinsi,
    catatan,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kartu_keluarga';
  @override
  VerificationContext validateIntegrity(
    Insertable<KartuKeluargaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('no_kk')) {
      context.handle(
        _noKkMeta,
        noKk.isAcceptableOrUnknown(data['no_kk']!, _noKkMeta),
      );
    } else if (isInserting) {
      context.missing(_noKkMeta);
    }
    if (data.containsKey('jenis_kk')) {
      context.handle(
        _jenisKkMeta,
        jenisKk.isAcceptableOrUnknown(data['jenis_kk']!, _jenisKkMeta),
      );
    }
    if (data.containsKey('alamat')) {
      context.handle(
        _alamatMeta,
        alamat.isAcceptableOrUnknown(data['alamat']!, _alamatMeta),
      );
    }
    if (data.containsKey('rt')) {
      context.handle(_rtMeta, rt.isAcceptableOrUnknown(data['rt']!, _rtMeta));
    }
    if (data.containsKey('rw')) {
      context.handle(_rwMeta, rw.isAcceptableOrUnknown(data['rw']!, _rwMeta));
    }
    if (data.containsKey('kelurahan')) {
      context.handle(
        _kelurahanMeta,
        kelurahan.isAcceptableOrUnknown(data['kelurahan']!, _kelurahanMeta),
      );
    }
    if (data.containsKey('kecamatan')) {
      context.handle(
        _kecamatanMeta,
        kecamatan.isAcceptableOrUnknown(data['kecamatan']!, _kecamatanMeta),
      );
    }
    if (data.containsKey('kabupaten')) {
      context.handle(
        _kabupatenMeta,
        kabupaten.isAcceptableOrUnknown(data['kabupaten']!, _kabupatenMeta),
      );
    }
    if (data.containsKey('provinsi')) {
      context.handle(
        _provinsiMeta,
        provinsi.isAcceptableOrUnknown(data['provinsi']!, _provinsiMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noKk};
  @override
  KartuKeluargaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KartuKeluargaRow(
      noKk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}no_kk'],
      )!,
      jenisKk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis_kk'],
      )!,
      alamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat'],
      )!,
      rt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rt'],
      )!,
      rw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rw'],
      )!,
      kelurahan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kelurahan'],
      )!,
      kecamatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kecamatan'],
      )!,
      kabupaten: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kabupaten'],
      )!,
      provinsi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provinsi'],
      )!,
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $KartuKeluargaTableTable createAlias(String alias) {
    return $KartuKeluargaTableTable(attachedDatabase, alias);
  }
}

class KartuKeluargaRow extends DataClass
    implements Insertable<KartuKeluargaRow> {
  final String noKk;
  final String jenisKk;
  final String alamat;
  final String rt;
  final String rw;
  final String kelurahan;
  final String kecamatan;
  final String kabupaten;
  final String provinsi;
  final String catatan;
  final String createdAt;
  final String updatedAt;
  const KartuKeluargaRow({
    required this.noKk,
    required this.jenisKk,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.kelurahan,
    required this.kecamatan,
    required this.kabupaten,
    required this.provinsi,
    required this.catatan,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['no_kk'] = Variable<String>(noKk);
    map['jenis_kk'] = Variable<String>(jenisKk);
    map['alamat'] = Variable<String>(alamat);
    map['rt'] = Variable<String>(rt);
    map['rw'] = Variable<String>(rw);
    map['kelurahan'] = Variable<String>(kelurahan);
    map['kecamatan'] = Variable<String>(kecamatan);
    map['kabupaten'] = Variable<String>(kabupaten);
    map['provinsi'] = Variable<String>(provinsi);
    map['catatan'] = Variable<String>(catatan);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  KartuKeluargaTableCompanion toCompanion(bool nullToAbsent) {
    return KartuKeluargaTableCompanion(
      noKk: Value(noKk),
      jenisKk: Value(jenisKk),
      alamat: Value(alamat),
      rt: Value(rt),
      rw: Value(rw),
      kelurahan: Value(kelurahan),
      kecamatan: Value(kecamatan),
      kabupaten: Value(kabupaten),
      provinsi: Value(provinsi),
      catatan: Value(catatan),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory KartuKeluargaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KartuKeluargaRow(
      noKk: serializer.fromJson<String>(json['noKk']),
      jenisKk: serializer.fromJson<String>(json['jenisKk']),
      alamat: serializer.fromJson<String>(json['alamat']),
      rt: serializer.fromJson<String>(json['rt']),
      rw: serializer.fromJson<String>(json['rw']),
      kelurahan: serializer.fromJson<String>(json['kelurahan']),
      kecamatan: serializer.fromJson<String>(json['kecamatan']),
      kabupaten: serializer.fromJson<String>(json['kabupaten']),
      provinsi: serializer.fromJson<String>(json['provinsi']),
      catatan: serializer.fromJson<String>(json['catatan']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noKk': serializer.toJson<String>(noKk),
      'jenisKk': serializer.toJson<String>(jenisKk),
      'alamat': serializer.toJson<String>(alamat),
      'rt': serializer.toJson<String>(rt),
      'rw': serializer.toJson<String>(rw),
      'kelurahan': serializer.toJson<String>(kelurahan),
      'kecamatan': serializer.toJson<String>(kecamatan),
      'kabupaten': serializer.toJson<String>(kabupaten),
      'provinsi': serializer.toJson<String>(provinsi),
      'catatan': serializer.toJson<String>(catatan),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  KartuKeluargaRow copyWith({
    String? noKk,
    String? jenisKk,
    String? alamat,
    String? rt,
    String? rw,
    String? kelurahan,
    String? kecamatan,
    String? kabupaten,
    String? provinsi,
    String? catatan,
    String? createdAt,
    String? updatedAt,
  }) => KartuKeluargaRow(
    noKk: noKk ?? this.noKk,
    jenisKk: jenisKk ?? this.jenisKk,
    alamat: alamat ?? this.alamat,
    rt: rt ?? this.rt,
    rw: rw ?? this.rw,
    kelurahan: kelurahan ?? this.kelurahan,
    kecamatan: kecamatan ?? this.kecamatan,
    kabupaten: kabupaten ?? this.kabupaten,
    provinsi: provinsi ?? this.provinsi,
    catatan: catatan ?? this.catatan,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  KartuKeluargaRow copyWithCompanion(KartuKeluargaTableCompanion data) {
    return KartuKeluargaRow(
      noKk: data.noKk.present ? data.noKk.value : this.noKk,
      jenisKk: data.jenisKk.present ? data.jenisKk.value : this.jenisKk,
      alamat: data.alamat.present ? data.alamat.value : this.alamat,
      rt: data.rt.present ? data.rt.value : this.rt,
      rw: data.rw.present ? data.rw.value : this.rw,
      kelurahan: data.kelurahan.present ? data.kelurahan.value : this.kelurahan,
      kecamatan: data.kecamatan.present ? data.kecamatan.value : this.kecamatan,
      kabupaten: data.kabupaten.present ? data.kabupaten.value : this.kabupaten,
      provinsi: data.provinsi.present ? data.provinsi.value : this.provinsi,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KartuKeluargaRow(')
          ..write('noKk: $noKk, ')
          ..write('jenisKk: $jenisKk, ')
          ..write('alamat: $alamat, ')
          ..write('rt: $rt, ')
          ..write('rw: $rw, ')
          ..write('kelurahan: $kelurahan, ')
          ..write('kecamatan: $kecamatan, ')
          ..write('kabupaten: $kabupaten, ')
          ..write('provinsi: $provinsi, ')
          ..write('catatan: $catatan, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    noKk,
    jenisKk,
    alamat,
    rt,
    rw,
    kelurahan,
    kecamatan,
    kabupaten,
    provinsi,
    catatan,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KartuKeluargaRow &&
          other.noKk == this.noKk &&
          other.jenisKk == this.jenisKk &&
          other.alamat == this.alamat &&
          other.rt == this.rt &&
          other.rw == this.rw &&
          other.kelurahan == this.kelurahan &&
          other.kecamatan == this.kecamatan &&
          other.kabupaten == this.kabupaten &&
          other.provinsi == this.provinsi &&
          other.catatan == this.catatan &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class KartuKeluargaTableCompanion extends UpdateCompanion<KartuKeluargaRow> {
  final Value<String> noKk;
  final Value<String> jenisKk;
  final Value<String> alamat;
  final Value<String> rt;
  final Value<String> rw;
  final Value<String> kelurahan;
  final Value<String> kecamatan;
  final Value<String> kabupaten;
  final Value<String> provinsi;
  final Value<String> catatan;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const KartuKeluargaTableCompanion({
    this.noKk = const Value.absent(),
    this.jenisKk = const Value.absent(),
    this.alamat = const Value.absent(),
    this.rt = const Value.absent(),
    this.rw = const Value.absent(),
    this.kelurahan = const Value.absent(),
    this.kecamatan = const Value.absent(),
    this.kabupaten = const Value.absent(),
    this.provinsi = const Value.absent(),
    this.catatan = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KartuKeluargaTableCompanion.insert({
    required String noKk,
    this.jenisKk = const Value.absent(),
    this.alamat = const Value.absent(),
    this.rt = const Value.absent(),
    this.rw = const Value.absent(),
    this.kelurahan = const Value.absent(),
    this.kecamatan = const Value.absent(),
    this.kabupaten = const Value.absent(),
    this.provinsi = const Value.absent(),
    this.catatan = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : noKk = Value(noKk);
  static Insertable<KartuKeluargaRow> custom({
    Expression<String>? noKk,
    Expression<String>? jenisKk,
    Expression<String>? alamat,
    Expression<String>? rt,
    Expression<String>? rw,
    Expression<String>? kelurahan,
    Expression<String>? kecamatan,
    Expression<String>? kabupaten,
    Expression<String>? provinsi,
    Expression<String>? catatan,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noKk != null) 'no_kk': noKk,
      if (jenisKk != null) 'jenis_kk': jenisKk,
      if (alamat != null) 'alamat': alamat,
      if (rt != null) 'rt': rt,
      if (rw != null) 'rw': rw,
      if (kelurahan != null) 'kelurahan': kelurahan,
      if (kecamatan != null) 'kecamatan': kecamatan,
      if (kabupaten != null) 'kabupaten': kabupaten,
      if (provinsi != null) 'provinsi': provinsi,
      if (catatan != null) 'catatan': catatan,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KartuKeluargaTableCompanion copyWith({
    Value<String>? noKk,
    Value<String>? jenisKk,
    Value<String>? alamat,
    Value<String>? rt,
    Value<String>? rw,
    Value<String>? kelurahan,
    Value<String>? kecamatan,
    Value<String>? kabupaten,
    Value<String>? provinsi,
    Value<String>? catatan,
    Value<String>? createdAt,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return KartuKeluargaTableCompanion(
      noKk: noKk ?? this.noKk,
      jenisKk: jenisKk ?? this.jenisKk,
      alamat: alamat ?? this.alamat,
      rt: rt ?? this.rt,
      rw: rw ?? this.rw,
      kelurahan: kelurahan ?? this.kelurahan,
      kecamatan: kecamatan ?? this.kecamatan,
      kabupaten: kabupaten ?? this.kabupaten,
      provinsi: provinsi ?? this.provinsi,
      catatan: catatan ?? this.catatan,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noKk.present) {
      map['no_kk'] = Variable<String>(noKk.value);
    }
    if (jenisKk.present) {
      map['jenis_kk'] = Variable<String>(jenisKk.value);
    }
    if (alamat.present) {
      map['alamat'] = Variable<String>(alamat.value);
    }
    if (rt.present) {
      map['rt'] = Variable<String>(rt.value);
    }
    if (rw.present) {
      map['rw'] = Variable<String>(rw.value);
    }
    if (kelurahan.present) {
      map['kelurahan'] = Variable<String>(kelurahan.value);
    }
    if (kecamatan.present) {
      map['kecamatan'] = Variable<String>(kecamatan.value);
    }
    if (kabupaten.present) {
      map['kabupaten'] = Variable<String>(kabupaten.value);
    }
    if (provinsi.present) {
      map['provinsi'] = Variable<String>(provinsi.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KartuKeluargaTableCompanion(')
          ..write('noKk: $noKk, ')
          ..write('jenisKk: $jenisKk, ')
          ..write('alamat: $alamat, ')
          ..write('rt: $rt, ')
          ..write('rw: $rw, ')
          ..write('kelurahan: $kelurahan, ')
          ..write('kecamatan: $kecamatan, ')
          ..write('kabupaten: $kabupaten, ')
          ..write('provinsi: $provinsi, ')
          ..write('catatan: $catatan, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WargaTableTable extends WargaTable
    with TableInfo<$WargaTableTable, WargaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WargaTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nikMeta = const VerificationMeta('nik');
  @override
  late final GeneratedColumn<String> nik = GeneratedColumn<String>(
    'nik',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 16,
      maxTextLength: 16,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _noKkMeta = const VerificationMeta('noKk');
  @override
  late final GeneratedColumn<String> noKk = GeneratedColumn<String>(
    'no_kk',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NULL REFERENCES kartu_keluarga(no_kk) ON UPDATE CASCADE ON DELETE SET NULL',
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jenisKelaminMeta = const VerificationMeta(
    'jenisKelamin',
  );
  @override
  late final GeneratedColumn<String> jenisKelamin = GeneratedColumn<String>(
    'jenis_kelamin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tempatLahirMeta = const VerificationMeta(
    'tempatLahir',
  );
  @override
  late final GeneratedColumn<String> tempatLahir = GeneratedColumn<String>(
    'tempat_lahir',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tanggalLahirMeta = const VerificationMeta(
    'tanggalLahir',
  );
  @override
  late final GeneratedColumn<String> tanggalLahir = GeneratedColumn<String>(
    'tanggal_lahir',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _golonganDarahMeta = const VerificationMeta(
    'golonganDarah',
  );
  @override
  late final GeneratedColumn<String> golonganDarah = GeneratedColumn<String>(
    'golongan_darah',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Tidak Tahu'),
  );
  static const VerificationMeta _agamaMeta = const VerificationMeta('agama');
  @override
  late final GeneratedColumn<String> agama = GeneratedColumn<String>(
    'agama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusPerkawinanMeta = const VerificationMeta(
    'statusPerkawinan',
  );
  @override
  late final GeneratedColumn<String> statusPerkawinan = GeneratedColumn<String>(
    'status_perkawinan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _hubunganKeluargaMeta = const VerificationMeta(
    'hubunganKeluarga',
  );
  @override
  late final GeneratedColumn<String> hubunganKeluarga = GeneratedColumn<String>(
    'hubungan_keluarga',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _pendidikanMeta = const VerificationMeta(
    'pendidikan',
  );
  @override
  late final GeneratedColumn<String> pendidikan = GeneratedColumn<String>(
    'pendidikan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _pekerjaanMeta = const VerificationMeta(
    'pekerjaan',
  );
  @override
  late final GeneratedColumn<String> pekerjaan = GeneratedColumn<String>(
    'pekerjaan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _kewarganegaraanMeta = const VerificationMeta(
    'kewarganegaraan',
  );
  @override
  late final GeneratedColumn<String> kewarganegaraan = GeneratedColumn<String>(
    'kewarganegaraan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('WNI'),
  );
  static const VerificationMeta _noTeleponMeta = const VerificationMeta(
    'noTelepon',
  );
  @override
  late final GeneratedColumn<String> noTelepon = GeneratedColumn<String>(
    'no_telepon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _namaAyahMeta = const VerificationMeta(
    'namaAyah',
  );
  @override
  late final GeneratedColumn<String> namaAyah = GeneratedColumn<String>(
    'nama_ayah',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _namaIbuMeta = const VerificationMeta(
    'namaIbu',
  );
  @override
  late final GeneratedColumn<String> namaIbu = GeneratedColumn<String>(
    'nama_ibu',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusKtpMeta = const VerificationMeta(
    'statusKtp',
  );
  @override
  late final GeneratedColumn<String> statusKtp = GeneratedColumn<String>(
    'status_ktp',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('setempat'),
  );
  static const VerificationMeta _statusDomisiliMeta = const VerificationMeta(
    'statusDomisili',
  );
  @override
  late final GeneratedColumn<String> statusDomisili = GeneratedColumn<String>(
    'status_domisili',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('domisili'),
  );
  static const VerificationMeta _jenisHunianMeta = const VerificationMeta(
    'jenisHunian',
  );
  @override
  late final GeneratedColumn<String> jenisHunian = GeneratedColumn<String>(
    'jenis_hunian',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('tetap'),
  );
  static const VerificationMeta _statusAktifMeta = const VerificationMeta(
    'statusAktif',
  );
  @override
  late final GeneratedColumn<String> statusAktif = GeneratedColumn<String>(
    'status_aktif',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('aktif'),
  );
  static const VerificationMeta _domisiliAlamatMeta = const VerificationMeta(
    'domisiliAlamat',
  );
  @override
  late final GeneratedColumn<String> domisiliAlamat = GeneratedColumn<String>(
    'domisili_alamat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _domisiliRtMeta = const VerificationMeta(
    'domisiliRt',
  );
  @override
  late final GeneratedColumn<String> domisiliRt = GeneratedColumn<String>(
    'domisili_rt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _domisiliRwMeta = const VerificationMeta(
    'domisiliRw',
  );
  @override
  late final GeneratedColumn<String> domisiliRw = GeneratedColumn<String>(
    'domisili_rw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _alamatLuarMeta = const VerificationMeta(
    'alamatLuar',
  );
  @override
  late final GeneratedColumn<String> alamatLuar = GeneratedColumn<String>(
    'alamat_luar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _penanggungJawabMeta = const VerificationMeta(
    'penanggungJawab',
  );
  @override
  late final GeneratedColumn<String> penanggungJawab = GeneratedColumn<String>(
    'penanggung_jawab',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _batasLaporMeta = const VerificationMeta(
    'batasLapor',
  );
  @override
  late final GeneratedColumn<String> batasLapor = GeneratedColumn<String>(
    'batas_lapor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nik,
    noKk,
    nama,
    jenisKelamin,
    tempatLahir,
    tanggalLahir,
    golonganDarah,
    agama,
    statusPerkawinan,
    hubunganKeluarga,
    pendidikan,
    pekerjaan,
    kewarganegaraan,
    noTelepon,
    namaAyah,
    namaIbu,
    statusKtp,
    statusDomisili,
    jenisHunian,
    statusAktif,
    domisiliAlamat,
    domisiliRt,
    domisiliRw,
    alamatLuar,
    penanggungJawab,
    batasLapor,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'warga';
  @override
  VerificationContext validateIntegrity(
    Insertable<WargaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nik')) {
      context.handle(
        _nikMeta,
        nik.isAcceptableOrUnknown(data['nik']!, _nikMeta),
      );
    } else if (isInserting) {
      context.missing(_nikMeta);
    }
    if (data.containsKey('no_kk')) {
      context.handle(
        _noKkMeta,
        noKk.isAcceptableOrUnknown(data['no_kk']!, _noKkMeta),
      );
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('jenis_kelamin')) {
      context.handle(
        _jenisKelaminMeta,
        jenisKelamin.isAcceptableOrUnknown(
          data['jenis_kelamin']!,
          _jenisKelaminMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jenisKelaminMeta);
    }
    if (data.containsKey('tempat_lahir')) {
      context.handle(
        _tempatLahirMeta,
        tempatLahir.isAcceptableOrUnknown(
          data['tempat_lahir']!,
          _tempatLahirMeta,
        ),
      );
    }
    if (data.containsKey('tanggal_lahir')) {
      context.handle(
        _tanggalLahirMeta,
        tanggalLahir.isAcceptableOrUnknown(
          data['tanggal_lahir']!,
          _tanggalLahirMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tanggalLahirMeta);
    }
    if (data.containsKey('golongan_darah')) {
      context.handle(
        _golonganDarahMeta,
        golonganDarah.isAcceptableOrUnknown(
          data['golongan_darah']!,
          _golonganDarahMeta,
        ),
      );
    }
    if (data.containsKey('agama')) {
      context.handle(
        _agamaMeta,
        agama.isAcceptableOrUnknown(data['agama']!, _agamaMeta),
      );
    }
    if (data.containsKey('status_perkawinan')) {
      context.handle(
        _statusPerkawinanMeta,
        statusPerkawinan.isAcceptableOrUnknown(
          data['status_perkawinan']!,
          _statusPerkawinanMeta,
        ),
      );
    }
    if (data.containsKey('hubungan_keluarga')) {
      context.handle(
        _hubunganKeluargaMeta,
        hubunganKeluarga.isAcceptableOrUnknown(
          data['hubungan_keluarga']!,
          _hubunganKeluargaMeta,
        ),
      );
    }
    if (data.containsKey('pendidikan')) {
      context.handle(
        _pendidikanMeta,
        pendidikan.isAcceptableOrUnknown(data['pendidikan']!, _pendidikanMeta),
      );
    }
    if (data.containsKey('pekerjaan')) {
      context.handle(
        _pekerjaanMeta,
        pekerjaan.isAcceptableOrUnknown(data['pekerjaan']!, _pekerjaanMeta),
      );
    }
    if (data.containsKey('kewarganegaraan')) {
      context.handle(
        _kewarganegaraanMeta,
        kewarganegaraan.isAcceptableOrUnknown(
          data['kewarganegaraan']!,
          _kewarganegaraanMeta,
        ),
      );
    }
    if (data.containsKey('no_telepon')) {
      context.handle(
        _noTeleponMeta,
        noTelepon.isAcceptableOrUnknown(data['no_telepon']!, _noTeleponMeta),
      );
    }
    if (data.containsKey('nama_ayah')) {
      context.handle(
        _namaAyahMeta,
        namaAyah.isAcceptableOrUnknown(data['nama_ayah']!, _namaAyahMeta),
      );
    }
    if (data.containsKey('nama_ibu')) {
      context.handle(
        _namaIbuMeta,
        namaIbu.isAcceptableOrUnknown(data['nama_ibu']!, _namaIbuMeta),
      );
    }
    if (data.containsKey('status_ktp')) {
      context.handle(
        _statusKtpMeta,
        statusKtp.isAcceptableOrUnknown(data['status_ktp']!, _statusKtpMeta),
      );
    }
    if (data.containsKey('status_domisili')) {
      context.handle(
        _statusDomisiliMeta,
        statusDomisili.isAcceptableOrUnknown(
          data['status_domisili']!,
          _statusDomisiliMeta,
        ),
      );
    }
    if (data.containsKey('jenis_hunian')) {
      context.handle(
        _jenisHunianMeta,
        jenisHunian.isAcceptableOrUnknown(
          data['jenis_hunian']!,
          _jenisHunianMeta,
        ),
      );
    }
    if (data.containsKey('status_aktif')) {
      context.handle(
        _statusAktifMeta,
        statusAktif.isAcceptableOrUnknown(
          data['status_aktif']!,
          _statusAktifMeta,
        ),
      );
    }
    if (data.containsKey('domisili_alamat')) {
      context.handle(
        _domisiliAlamatMeta,
        domisiliAlamat.isAcceptableOrUnknown(
          data['domisili_alamat']!,
          _domisiliAlamatMeta,
        ),
      );
    }
    if (data.containsKey('domisili_rt')) {
      context.handle(
        _domisiliRtMeta,
        domisiliRt.isAcceptableOrUnknown(data['domisili_rt']!, _domisiliRtMeta),
      );
    }
    if (data.containsKey('domisili_rw')) {
      context.handle(
        _domisiliRwMeta,
        domisiliRw.isAcceptableOrUnknown(data['domisili_rw']!, _domisiliRwMeta),
      );
    }
    if (data.containsKey('alamat_luar')) {
      context.handle(
        _alamatLuarMeta,
        alamatLuar.isAcceptableOrUnknown(data['alamat_luar']!, _alamatLuarMeta),
      );
    }
    if (data.containsKey('penanggung_jawab')) {
      context.handle(
        _penanggungJawabMeta,
        penanggungJawab.isAcceptableOrUnknown(
          data['penanggung_jawab']!,
          _penanggungJawabMeta,
        ),
      );
    }
    if (data.containsKey('batas_lapor')) {
      context.handle(
        _batasLaporMeta,
        batasLapor.isAcceptableOrUnknown(data['batas_lapor']!, _batasLaporMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WargaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WargaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nik'],
      )!,
      noKk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}no_kk'],
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      jenisKelamin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis_kelamin'],
      )!,
      tempatLahir: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tempat_lahir'],
      )!,
      tanggalLahir: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal_lahir'],
      )!,
      golonganDarah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}golongan_darah'],
      )!,
      agama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}agama'],
      )!,
      statusPerkawinan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_perkawinan'],
      )!,
      hubunganKeluarga: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hubungan_keluarga'],
      )!,
      pendidikan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pendidikan'],
      )!,
      pekerjaan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pekerjaan'],
      )!,
      kewarganegaraan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kewarganegaraan'],
      )!,
      noTelepon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}no_telepon'],
      )!,
      namaAyah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_ayah'],
      )!,
      namaIbu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_ibu'],
      )!,
      statusKtp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_ktp'],
      )!,
      statusDomisili: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_domisili'],
      )!,
      jenisHunian: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis_hunian'],
      )!,
      statusAktif: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_aktif'],
      )!,
      domisiliAlamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domisili_alamat'],
      )!,
      domisiliRt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domisili_rt'],
      )!,
      domisiliRw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domisili_rw'],
      )!,
      alamatLuar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat_luar'],
      )!,
      penanggungJawab: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}penanggung_jawab'],
      )!,
      batasLapor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batas_lapor'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WargaTableTable createAlias(String alias) {
    return $WargaTableTable(attachedDatabase, alias);
  }
}

class WargaRow extends DataClass implements Insertable<WargaRow> {
  final int id;
  final String nik;
  final String? noKk;
  final String nama;
  final String jenisKelamin;
  final String tempatLahir;
  final String tanggalLahir;
  final String golonganDarah;
  final String agama;
  final String statusPerkawinan;
  final String hubunganKeluarga;
  final String pendidikan;
  final String pekerjaan;
  final String kewarganegaraan;
  final String noTelepon;
  final String namaAyah;
  final String namaIbu;
  final String statusKtp;
  final String statusDomisili;
  final String jenisHunian;
  final String statusAktif;
  final String domisiliAlamat;
  final String domisiliRt;
  final String domisiliRw;
  final String alamatLuar;
  final String penanggungJawab;
  final String? batasLapor;
  final String createdAt;
  final String updatedAt;
  const WargaRow({
    required this.id,
    required this.nik,
    this.noKk,
    required this.nama,
    required this.jenisKelamin,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.golonganDarah,
    required this.agama,
    required this.statusPerkawinan,
    required this.hubunganKeluarga,
    required this.pendidikan,
    required this.pekerjaan,
    required this.kewarganegaraan,
    required this.noTelepon,
    required this.namaAyah,
    required this.namaIbu,
    required this.statusKtp,
    required this.statusDomisili,
    required this.jenisHunian,
    required this.statusAktif,
    required this.domisiliAlamat,
    required this.domisiliRt,
    required this.domisiliRw,
    required this.alamatLuar,
    required this.penanggungJawab,
    this.batasLapor,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nik'] = Variable<String>(nik);
    if (!nullToAbsent || noKk != null) {
      map['no_kk'] = Variable<String>(noKk);
    }
    map['nama'] = Variable<String>(nama);
    map['jenis_kelamin'] = Variable<String>(jenisKelamin);
    map['tempat_lahir'] = Variable<String>(tempatLahir);
    map['tanggal_lahir'] = Variable<String>(tanggalLahir);
    map['golongan_darah'] = Variable<String>(golonganDarah);
    map['agama'] = Variable<String>(agama);
    map['status_perkawinan'] = Variable<String>(statusPerkawinan);
    map['hubungan_keluarga'] = Variable<String>(hubunganKeluarga);
    map['pendidikan'] = Variable<String>(pendidikan);
    map['pekerjaan'] = Variable<String>(pekerjaan);
    map['kewarganegaraan'] = Variable<String>(kewarganegaraan);
    map['no_telepon'] = Variable<String>(noTelepon);
    map['nama_ayah'] = Variable<String>(namaAyah);
    map['nama_ibu'] = Variable<String>(namaIbu);
    map['status_ktp'] = Variable<String>(statusKtp);
    map['status_domisili'] = Variable<String>(statusDomisili);
    map['jenis_hunian'] = Variable<String>(jenisHunian);
    map['status_aktif'] = Variable<String>(statusAktif);
    map['domisili_alamat'] = Variable<String>(domisiliAlamat);
    map['domisili_rt'] = Variable<String>(domisiliRt);
    map['domisili_rw'] = Variable<String>(domisiliRw);
    map['alamat_luar'] = Variable<String>(alamatLuar);
    map['penanggung_jawab'] = Variable<String>(penanggungJawab);
    if (!nullToAbsent || batasLapor != null) {
      map['batas_lapor'] = Variable<String>(batasLapor);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  WargaTableCompanion toCompanion(bool nullToAbsent) {
    return WargaTableCompanion(
      id: Value(id),
      nik: Value(nik),
      noKk: noKk == null && nullToAbsent ? const Value.absent() : Value(noKk),
      nama: Value(nama),
      jenisKelamin: Value(jenisKelamin),
      tempatLahir: Value(tempatLahir),
      tanggalLahir: Value(tanggalLahir),
      golonganDarah: Value(golonganDarah),
      agama: Value(agama),
      statusPerkawinan: Value(statusPerkawinan),
      hubunganKeluarga: Value(hubunganKeluarga),
      pendidikan: Value(pendidikan),
      pekerjaan: Value(pekerjaan),
      kewarganegaraan: Value(kewarganegaraan),
      noTelepon: Value(noTelepon),
      namaAyah: Value(namaAyah),
      namaIbu: Value(namaIbu),
      statusKtp: Value(statusKtp),
      statusDomisili: Value(statusDomisili),
      jenisHunian: Value(jenisHunian),
      statusAktif: Value(statusAktif),
      domisiliAlamat: Value(domisiliAlamat),
      domisiliRt: Value(domisiliRt),
      domisiliRw: Value(domisiliRw),
      alamatLuar: Value(alamatLuar),
      penanggungJawab: Value(penanggungJawab),
      batasLapor: batasLapor == null && nullToAbsent
          ? const Value.absent()
          : Value(batasLapor),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WargaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WargaRow(
      id: serializer.fromJson<int>(json['id']),
      nik: serializer.fromJson<String>(json['nik']),
      noKk: serializer.fromJson<String?>(json['noKk']),
      nama: serializer.fromJson<String>(json['nama']),
      jenisKelamin: serializer.fromJson<String>(json['jenisKelamin']),
      tempatLahir: serializer.fromJson<String>(json['tempatLahir']),
      tanggalLahir: serializer.fromJson<String>(json['tanggalLahir']),
      golonganDarah: serializer.fromJson<String>(json['golonganDarah']),
      agama: serializer.fromJson<String>(json['agama']),
      statusPerkawinan: serializer.fromJson<String>(json['statusPerkawinan']),
      hubunganKeluarga: serializer.fromJson<String>(json['hubunganKeluarga']),
      pendidikan: serializer.fromJson<String>(json['pendidikan']),
      pekerjaan: serializer.fromJson<String>(json['pekerjaan']),
      kewarganegaraan: serializer.fromJson<String>(json['kewarganegaraan']),
      noTelepon: serializer.fromJson<String>(json['noTelepon']),
      namaAyah: serializer.fromJson<String>(json['namaAyah']),
      namaIbu: serializer.fromJson<String>(json['namaIbu']),
      statusKtp: serializer.fromJson<String>(json['statusKtp']),
      statusDomisili: serializer.fromJson<String>(json['statusDomisili']),
      jenisHunian: serializer.fromJson<String>(json['jenisHunian']),
      statusAktif: serializer.fromJson<String>(json['statusAktif']),
      domisiliAlamat: serializer.fromJson<String>(json['domisiliAlamat']),
      domisiliRt: serializer.fromJson<String>(json['domisiliRt']),
      domisiliRw: serializer.fromJson<String>(json['domisiliRw']),
      alamatLuar: serializer.fromJson<String>(json['alamatLuar']),
      penanggungJawab: serializer.fromJson<String>(json['penanggungJawab']),
      batasLapor: serializer.fromJson<String?>(json['batasLapor']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nik': serializer.toJson<String>(nik),
      'noKk': serializer.toJson<String?>(noKk),
      'nama': serializer.toJson<String>(nama),
      'jenisKelamin': serializer.toJson<String>(jenisKelamin),
      'tempatLahir': serializer.toJson<String>(tempatLahir),
      'tanggalLahir': serializer.toJson<String>(tanggalLahir),
      'golonganDarah': serializer.toJson<String>(golonganDarah),
      'agama': serializer.toJson<String>(agama),
      'statusPerkawinan': serializer.toJson<String>(statusPerkawinan),
      'hubunganKeluarga': serializer.toJson<String>(hubunganKeluarga),
      'pendidikan': serializer.toJson<String>(pendidikan),
      'pekerjaan': serializer.toJson<String>(pekerjaan),
      'kewarganegaraan': serializer.toJson<String>(kewarganegaraan),
      'noTelepon': serializer.toJson<String>(noTelepon),
      'namaAyah': serializer.toJson<String>(namaAyah),
      'namaIbu': serializer.toJson<String>(namaIbu),
      'statusKtp': serializer.toJson<String>(statusKtp),
      'statusDomisili': serializer.toJson<String>(statusDomisili),
      'jenisHunian': serializer.toJson<String>(jenisHunian),
      'statusAktif': serializer.toJson<String>(statusAktif),
      'domisiliAlamat': serializer.toJson<String>(domisiliAlamat),
      'domisiliRt': serializer.toJson<String>(domisiliRt),
      'domisiliRw': serializer.toJson<String>(domisiliRw),
      'alamatLuar': serializer.toJson<String>(alamatLuar),
      'penanggungJawab': serializer.toJson<String>(penanggungJawab),
      'batasLapor': serializer.toJson<String?>(batasLapor),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  WargaRow copyWith({
    int? id,
    String? nik,
    Value<String?> noKk = const Value.absent(),
    String? nama,
    String? jenisKelamin,
    String? tempatLahir,
    String? tanggalLahir,
    String? golonganDarah,
    String? agama,
    String? statusPerkawinan,
    String? hubunganKeluarga,
    String? pendidikan,
    String? pekerjaan,
    String? kewarganegaraan,
    String? noTelepon,
    String? namaAyah,
    String? namaIbu,
    String? statusKtp,
    String? statusDomisili,
    String? jenisHunian,
    String? statusAktif,
    String? domisiliAlamat,
    String? domisiliRt,
    String? domisiliRw,
    String? alamatLuar,
    String? penanggungJawab,
    Value<String?> batasLapor = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => WargaRow(
    id: id ?? this.id,
    nik: nik ?? this.nik,
    noKk: noKk.present ? noKk.value : this.noKk,
    nama: nama ?? this.nama,
    jenisKelamin: jenisKelamin ?? this.jenisKelamin,
    tempatLahir: tempatLahir ?? this.tempatLahir,
    tanggalLahir: tanggalLahir ?? this.tanggalLahir,
    golonganDarah: golonganDarah ?? this.golonganDarah,
    agama: agama ?? this.agama,
    statusPerkawinan: statusPerkawinan ?? this.statusPerkawinan,
    hubunganKeluarga: hubunganKeluarga ?? this.hubunganKeluarga,
    pendidikan: pendidikan ?? this.pendidikan,
    pekerjaan: pekerjaan ?? this.pekerjaan,
    kewarganegaraan: kewarganegaraan ?? this.kewarganegaraan,
    noTelepon: noTelepon ?? this.noTelepon,
    namaAyah: namaAyah ?? this.namaAyah,
    namaIbu: namaIbu ?? this.namaIbu,
    statusKtp: statusKtp ?? this.statusKtp,
    statusDomisili: statusDomisili ?? this.statusDomisili,
    jenisHunian: jenisHunian ?? this.jenisHunian,
    statusAktif: statusAktif ?? this.statusAktif,
    domisiliAlamat: domisiliAlamat ?? this.domisiliAlamat,
    domisiliRt: domisiliRt ?? this.domisiliRt,
    domisiliRw: domisiliRw ?? this.domisiliRw,
    alamatLuar: alamatLuar ?? this.alamatLuar,
    penanggungJawab: penanggungJawab ?? this.penanggungJawab,
    batasLapor: batasLapor.present ? batasLapor.value : this.batasLapor,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WargaRow copyWithCompanion(WargaTableCompanion data) {
    return WargaRow(
      id: data.id.present ? data.id.value : this.id,
      nik: data.nik.present ? data.nik.value : this.nik,
      noKk: data.noKk.present ? data.noKk.value : this.noKk,
      nama: data.nama.present ? data.nama.value : this.nama,
      jenisKelamin: data.jenisKelamin.present
          ? data.jenisKelamin.value
          : this.jenisKelamin,
      tempatLahir: data.tempatLahir.present
          ? data.tempatLahir.value
          : this.tempatLahir,
      tanggalLahir: data.tanggalLahir.present
          ? data.tanggalLahir.value
          : this.tanggalLahir,
      golonganDarah: data.golonganDarah.present
          ? data.golonganDarah.value
          : this.golonganDarah,
      agama: data.agama.present ? data.agama.value : this.agama,
      statusPerkawinan: data.statusPerkawinan.present
          ? data.statusPerkawinan.value
          : this.statusPerkawinan,
      hubunganKeluarga: data.hubunganKeluarga.present
          ? data.hubunganKeluarga.value
          : this.hubunganKeluarga,
      pendidikan: data.pendidikan.present
          ? data.pendidikan.value
          : this.pendidikan,
      pekerjaan: data.pekerjaan.present ? data.pekerjaan.value : this.pekerjaan,
      kewarganegaraan: data.kewarganegaraan.present
          ? data.kewarganegaraan.value
          : this.kewarganegaraan,
      noTelepon: data.noTelepon.present ? data.noTelepon.value : this.noTelepon,
      namaAyah: data.namaAyah.present ? data.namaAyah.value : this.namaAyah,
      namaIbu: data.namaIbu.present ? data.namaIbu.value : this.namaIbu,
      statusKtp: data.statusKtp.present ? data.statusKtp.value : this.statusKtp,
      statusDomisili: data.statusDomisili.present
          ? data.statusDomisili.value
          : this.statusDomisili,
      jenisHunian: data.jenisHunian.present
          ? data.jenisHunian.value
          : this.jenisHunian,
      statusAktif: data.statusAktif.present
          ? data.statusAktif.value
          : this.statusAktif,
      domisiliAlamat: data.domisiliAlamat.present
          ? data.domisiliAlamat.value
          : this.domisiliAlamat,
      domisiliRt: data.domisiliRt.present
          ? data.domisiliRt.value
          : this.domisiliRt,
      domisiliRw: data.domisiliRw.present
          ? data.domisiliRw.value
          : this.domisiliRw,
      alamatLuar: data.alamatLuar.present
          ? data.alamatLuar.value
          : this.alamatLuar,
      penanggungJawab: data.penanggungJawab.present
          ? data.penanggungJawab.value
          : this.penanggungJawab,
      batasLapor: data.batasLapor.present
          ? data.batasLapor.value
          : this.batasLapor,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WargaRow(')
          ..write('id: $id, ')
          ..write('nik: $nik, ')
          ..write('noKk: $noKk, ')
          ..write('nama: $nama, ')
          ..write('jenisKelamin: $jenisKelamin, ')
          ..write('tempatLahir: $tempatLahir, ')
          ..write('tanggalLahir: $tanggalLahir, ')
          ..write('golonganDarah: $golonganDarah, ')
          ..write('agama: $agama, ')
          ..write('statusPerkawinan: $statusPerkawinan, ')
          ..write('hubunganKeluarga: $hubunganKeluarga, ')
          ..write('pendidikan: $pendidikan, ')
          ..write('pekerjaan: $pekerjaan, ')
          ..write('kewarganegaraan: $kewarganegaraan, ')
          ..write('noTelepon: $noTelepon, ')
          ..write('namaAyah: $namaAyah, ')
          ..write('namaIbu: $namaIbu, ')
          ..write('statusKtp: $statusKtp, ')
          ..write('statusDomisili: $statusDomisili, ')
          ..write('jenisHunian: $jenisHunian, ')
          ..write('statusAktif: $statusAktif, ')
          ..write('domisiliAlamat: $domisiliAlamat, ')
          ..write('domisiliRt: $domisiliRt, ')
          ..write('domisiliRw: $domisiliRw, ')
          ..write('alamatLuar: $alamatLuar, ')
          ..write('penanggungJawab: $penanggungJawab, ')
          ..write('batasLapor: $batasLapor, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    nik,
    noKk,
    nama,
    jenisKelamin,
    tempatLahir,
    tanggalLahir,
    golonganDarah,
    agama,
    statusPerkawinan,
    hubunganKeluarga,
    pendidikan,
    pekerjaan,
    kewarganegaraan,
    noTelepon,
    namaAyah,
    namaIbu,
    statusKtp,
    statusDomisili,
    jenisHunian,
    statusAktif,
    domisiliAlamat,
    domisiliRt,
    domisiliRw,
    alamatLuar,
    penanggungJawab,
    batasLapor,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WargaRow &&
          other.id == this.id &&
          other.nik == this.nik &&
          other.noKk == this.noKk &&
          other.nama == this.nama &&
          other.jenisKelamin == this.jenisKelamin &&
          other.tempatLahir == this.tempatLahir &&
          other.tanggalLahir == this.tanggalLahir &&
          other.golonganDarah == this.golonganDarah &&
          other.agama == this.agama &&
          other.statusPerkawinan == this.statusPerkawinan &&
          other.hubunganKeluarga == this.hubunganKeluarga &&
          other.pendidikan == this.pendidikan &&
          other.pekerjaan == this.pekerjaan &&
          other.kewarganegaraan == this.kewarganegaraan &&
          other.noTelepon == this.noTelepon &&
          other.namaAyah == this.namaAyah &&
          other.namaIbu == this.namaIbu &&
          other.statusKtp == this.statusKtp &&
          other.statusDomisili == this.statusDomisili &&
          other.jenisHunian == this.jenisHunian &&
          other.statusAktif == this.statusAktif &&
          other.domisiliAlamat == this.domisiliAlamat &&
          other.domisiliRt == this.domisiliRt &&
          other.domisiliRw == this.domisiliRw &&
          other.alamatLuar == this.alamatLuar &&
          other.penanggungJawab == this.penanggungJawab &&
          other.batasLapor == this.batasLapor &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WargaTableCompanion extends UpdateCompanion<WargaRow> {
  final Value<int> id;
  final Value<String> nik;
  final Value<String?> noKk;
  final Value<String> nama;
  final Value<String> jenisKelamin;
  final Value<String> tempatLahir;
  final Value<String> tanggalLahir;
  final Value<String> golonganDarah;
  final Value<String> agama;
  final Value<String> statusPerkawinan;
  final Value<String> hubunganKeluarga;
  final Value<String> pendidikan;
  final Value<String> pekerjaan;
  final Value<String> kewarganegaraan;
  final Value<String> noTelepon;
  final Value<String> namaAyah;
  final Value<String> namaIbu;
  final Value<String> statusKtp;
  final Value<String> statusDomisili;
  final Value<String> jenisHunian;
  final Value<String> statusAktif;
  final Value<String> domisiliAlamat;
  final Value<String> domisiliRt;
  final Value<String> domisiliRw;
  final Value<String> alamatLuar;
  final Value<String> penanggungJawab;
  final Value<String?> batasLapor;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const WargaTableCompanion({
    this.id = const Value.absent(),
    this.nik = const Value.absent(),
    this.noKk = const Value.absent(),
    this.nama = const Value.absent(),
    this.jenisKelamin = const Value.absent(),
    this.tempatLahir = const Value.absent(),
    this.tanggalLahir = const Value.absent(),
    this.golonganDarah = const Value.absent(),
    this.agama = const Value.absent(),
    this.statusPerkawinan = const Value.absent(),
    this.hubunganKeluarga = const Value.absent(),
    this.pendidikan = const Value.absent(),
    this.pekerjaan = const Value.absent(),
    this.kewarganegaraan = const Value.absent(),
    this.noTelepon = const Value.absent(),
    this.namaAyah = const Value.absent(),
    this.namaIbu = const Value.absent(),
    this.statusKtp = const Value.absent(),
    this.statusDomisili = const Value.absent(),
    this.jenisHunian = const Value.absent(),
    this.statusAktif = const Value.absent(),
    this.domisiliAlamat = const Value.absent(),
    this.domisiliRt = const Value.absent(),
    this.domisiliRw = const Value.absent(),
    this.alamatLuar = const Value.absent(),
    this.penanggungJawab = const Value.absent(),
    this.batasLapor = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  WargaTableCompanion.insert({
    this.id = const Value.absent(),
    required String nik,
    this.noKk = const Value.absent(),
    required String nama,
    required String jenisKelamin,
    this.tempatLahir = const Value.absent(),
    required String tanggalLahir,
    this.golonganDarah = const Value.absent(),
    this.agama = const Value.absent(),
    this.statusPerkawinan = const Value.absent(),
    this.hubunganKeluarga = const Value.absent(),
    this.pendidikan = const Value.absent(),
    this.pekerjaan = const Value.absent(),
    this.kewarganegaraan = const Value.absent(),
    this.noTelepon = const Value.absent(),
    this.namaAyah = const Value.absent(),
    this.namaIbu = const Value.absent(),
    this.statusKtp = const Value.absent(),
    this.statusDomisili = const Value.absent(),
    this.jenisHunian = const Value.absent(),
    this.statusAktif = const Value.absent(),
    this.domisiliAlamat = const Value.absent(),
    this.domisiliRt = const Value.absent(),
    this.domisiliRw = const Value.absent(),
    this.alamatLuar = const Value.absent(),
    this.penanggungJawab = const Value.absent(),
    this.batasLapor = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : nik = Value(nik),
       nama = Value(nama),
       jenisKelamin = Value(jenisKelamin),
       tanggalLahir = Value(tanggalLahir);
  static Insertable<WargaRow> custom({
    Expression<int>? id,
    Expression<String>? nik,
    Expression<String>? noKk,
    Expression<String>? nama,
    Expression<String>? jenisKelamin,
    Expression<String>? tempatLahir,
    Expression<String>? tanggalLahir,
    Expression<String>? golonganDarah,
    Expression<String>? agama,
    Expression<String>? statusPerkawinan,
    Expression<String>? hubunganKeluarga,
    Expression<String>? pendidikan,
    Expression<String>? pekerjaan,
    Expression<String>? kewarganegaraan,
    Expression<String>? noTelepon,
    Expression<String>? namaAyah,
    Expression<String>? namaIbu,
    Expression<String>? statusKtp,
    Expression<String>? statusDomisili,
    Expression<String>? jenisHunian,
    Expression<String>? statusAktif,
    Expression<String>? domisiliAlamat,
    Expression<String>? domisiliRt,
    Expression<String>? domisiliRw,
    Expression<String>? alamatLuar,
    Expression<String>? penanggungJawab,
    Expression<String>? batasLapor,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nik != null) 'nik': nik,
      if (noKk != null) 'no_kk': noKk,
      if (nama != null) 'nama': nama,
      if (jenisKelamin != null) 'jenis_kelamin': jenisKelamin,
      if (tempatLahir != null) 'tempat_lahir': tempatLahir,
      if (tanggalLahir != null) 'tanggal_lahir': tanggalLahir,
      if (golonganDarah != null) 'golongan_darah': golonganDarah,
      if (agama != null) 'agama': agama,
      if (statusPerkawinan != null) 'status_perkawinan': statusPerkawinan,
      if (hubunganKeluarga != null) 'hubungan_keluarga': hubunganKeluarga,
      if (pendidikan != null) 'pendidikan': pendidikan,
      if (pekerjaan != null) 'pekerjaan': pekerjaan,
      if (kewarganegaraan != null) 'kewarganegaraan': kewarganegaraan,
      if (noTelepon != null) 'no_telepon': noTelepon,
      if (namaAyah != null) 'nama_ayah': namaAyah,
      if (namaIbu != null) 'nama_ibu': namaIbu,
      if (statusKtp != null) 'status_ktp': statusKtp,
      if (statusDomisili != null) 'status_domisili': statusDomisili,
      if (jenisHunian != null) 'jenis_hunian': jenisHunian,
      if (statusAktif != null) 'status_aktif': statusAktif,
      if (domisiliAlamat != null) 'domisili_alamat': domisiliAlamat,
      if (domisiliRt != null) 'domisili_rt': domisiliRt,
      if (domisiliRw != null) 'domisili_rw': domisiliRw,
      if (alamatLuar != null) 'alamat_luar': alamatLuar,
      if (penanggungJawab != null) 'penanggung_jawab': penanggungJawab,
      if (batasLapor != null) 'batas_lapor': batasLapor,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  WargaTableCompanion copyWith({
    Value<int>? id,
    Value<String>? nik,
    Value<String?>? noKk,
    Value<String>? nama,
    Value<String>? jenisKelamin,
    Value<String>? tempatLahir,
    Value<String>? tanggalLahir,
    Value<String>? golonganDarah,
    Value<String>? agama,
    Value<String>? statusPerkawinan,
    Value<String>? hubunganKeluarga,
    Value<String>? pendidikan,
    Value<String>? pekerjaan,
    Value<String>? kewarganegaraan,
    Value<String>? noTelepon,
    Value<String>? namaAyah,
    Value<String>? namaIbu,
    Value<String>? statusKtp,
    Value<String>? statusDomisili,
    Value<String>? jenisHunian,
    Value<String>? statusAktif,
    Value<String>? domisiliAlamat,
    Value<String>? domisiliRt,
    Value<String>? domisiliRw,
    Value<String>? alamatLuar,
    Value<String>? penanggungJawab,
    Value<String?>? batasLapor,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return WargaTableCompanion(
      id: id ?? this.id,
      nik: nik ?? this.nik,
      noKk: noKk ?? this.noKk,
      nama: nama ?? this.nama,
      jenisKelamin: jenisKelamin ?? this.jenisKelamin,
      tempatLahir: tempatLahir ?? this.tempatLahir,
      tanggalLahir: tanggalLahir ?? this.tanggalLahir,
      golonganDarah: golonganDarah ?? this.golonganDarah,
      agama: agama ?? this.agama,
      statusPerkawinan: statusPerkawinan ?? this.statusPerkawinan,
      hubunganKeluarga: hubunganKeluarga ?? this.hubunganKeluarga,
      pendidikan: pendidikan ?? this.pendidikan,
      pekerjaan: pekerjaan ?? this.pekerjaan,
      kewarganegaraan: kewarganegaraan ?? this.kewarganegaraan,
      noTelepon: noTelepon ?? this.noTelepon,
      namaAyah: namaAyah ?? this.namaAyah,
      namaIbu: namaIbu ?? this.namaIbu,
      statusKtp: statusKtp ?? this.statusKtp,
      statusDomisili: statusDomisili ?? this.statusDomisili,
      jenisHunian: jenisHunian ?? this.jenisHunian,
      statusAktif: statusAktif ?? this.statusAktif,
      domisiliAlamat: domisiliAlamat ?? this.domisiliAlamat,
      domisiliRt: domisiliRt ?? this.domisiliRt,
      domisiliRw: domisiliRw ?? this.domisiliRw,
      alamatLuar: alamatLuar ?? this.alamatLuar,
      penanggungJawab: penanggungJawab ?? this.penanggungJawab,
      batasLapor: batasLapor ?? this.batasLapor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nik.present) {
      map['nik'] = Variable<String>(nik.value);
    }
    if (noKk.present) {
      map['no_kk'] = Variable<String>(noKk.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (jenisKelamin.present) {
      map['jenis_kelamin'] = Variable<String>(jenisKelamin.value);
    }
    if (tempatLahir.present) {
      map['tempat_lahir'] = Variable<String>(tempatLahir.value);
    }
    if (tanggalLahir.present) {
      map['tanggal_lahir'] = Variable<String>(tanggalLahir.value);
    }
    if (golonganDarah.present) {
      map['golongan_darah'] = Variable<String>(golonganDarah.value);
    }
    if (agama.present) {
      map['agama'] = Variable<String>(agama.value);
    }
    if (statusPerkawinan.present) {
      map['status_perkawinan'] = Variable<String>(statusPerkawinan.value);
    }
    if (hubunganKeluarga.present) {
      map['hubungan_keluarga'] = Variable<String>(hubunganKeluarga.value);
    }
    if (pendidikan.present) {
      map['pendidikan'] = Variable<String>(pendidikan.value);
    }
    if (pekerjaan.present) {
      map['pekerjaan'] = Variable<String>(pekerjaan.value);
    }
    if (kewarganegaraan.present) {
      map['kewarganegaraan'] = Variable<String>(kewarganegaraan.value);
    }
    if (noTelepon.present) {
      map['no_telepon'] = Variable<String>(noTelepon.value);
    }
    if (namaAyah.present) {
      map['nama_ayah'] = Variable<String>(namaAyah.value);
    }
    if (namaIbu.present) {
      map['nama_ibu'] = Variable<String>(namaIbu.value);
    }
    if (statusKtp.present) {
      map['status_ktp'] = Variable<String>(statusKtp.value);
    }
    if (statusDomisili.present) {
      map['status_domisili'] = Variable<String>(statusDomisili.value);
    }
    if (jenisHunian.present) {
      map['jenis_hunian'] = Variable<String>(jenisHunian.value);
    }
    if (statusAktif.present) {
      map['status_aktif'] = Variable<String>(statusAktif.value);
    }
    if (domisiliAlamat.present) {
      map['domisili_alamat'] = Variable<String>(domisiliAlamat.value);
    }
    if (domisiliRt.present) {
      map['domisili_rt'] = Variable<String>(domisiliRt.value);
    }
    if (domisiliRw.present) {
      map['domisili_rw'] = Variable<String>(domisiliRw.value);
    }
    if (alamatLuar.present) {
      map['alamat_luar'] = Variable<String>(alamatLuar.value);
    }
    if (penanggungJawab.present) {
      map['penanggung_jawab'] = Variable<String>(penanggungJawab.value);
    }
    if (batasLapor.present) {
      map['batas_lapor'] = Variable<String>(batasLapor.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WargaTableCompanion(')
          ..write('id: $id, ')
          ..write('nik: $nik, ')
          ..write('noKk: $noKk, ')
          ..write('nama: $nama, ')
          ..write('jenisKelamin: $jenisKelamin, ')
          ..write('tempatLahir: $tempatLahir, ')
          ..write('tanggalLahir: $tanggalLahir, ')
          ..write('golonganDarah: $golonganDarah, ')
          ..write('agama: $agama, ')
          ..write('statusPerkawinan: $statusPerkawinan, ')
          ..write('hubunganKeluarga: $hubunganKeluarga, ')
          ..write('pendidikan: $pendidikan, ')
          ..write('pekerjaan: $pekerjaan, ')
          ..write('kewarganegaraan: $kewarganegaraan, ')
          ..write('noTelepon: $noTelepon, ')
          ..write('namaAyah: $namaAyah, ')
          ..write('namaIbu: $namaIbu, ')
          ..write('statusKtp: $statusKtp, ')
          ..write('statusDomisili: $statusDomisili, ')
          ..write('jenisHunian: $jenisHunian, ')
          ..write('statusAktif: $statusAktif, ')
          ..write('domisiliAlamat: $domisiliAlamat, ')
          ..write('domisiliRt: $domisiliRt, ')
          ..write('domisiliRw: $domisiliRw, ')
          ..write('alamatLuar: $alamatLuar, ')
          ..write('penanggungJawab: $penanggungJawab, ')
          ..write('batasLapor: $batasLapor, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LogMutasiTableTable extends LogMutasiTable
    with TableInfo<$LogMutasiTableTable, LogMutasiRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogMutasiTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _wargaIdMeta = const VerificationMeta(
    'wargaId',
  );
  @override
  late final GeneratedColumn<int> wargaId = GeneratedColumn<int>(
    'warga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES warga(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _jenisMutasiMeta = const VerificationMeta(
    'jenisMutasi',
  );
  @override
  late final GeneratedColumn<String> jenisMutasi = GeneratedColumn<String>(
    'jenis_mutasi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tanggalMutasiMeta = const VerificationMeta(
    'tanggalMutasi',
  );
  @override
  late final GeneratedColumn<String> tanggalMutasi = GeneratedColumn<String>(
    'tanggal_mutasi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alamatTerkaitMeta = const VerificationMeta(
    'alamatTerkait',
  );
  @override
  late final GeneratedColumn<String> alamatTerkait = GeneratedColumn<String>(
    'alamat_terkait',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _jamMeninggalMeta = const VerificationMeta(
    'jamMeninggal',
  );
  @override
  late final GeneratedColumn<String> jamMeninggal = GeneratedColumn<String>(
    'jam_meninggal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tempatMeninggalMeta = const VerificationMeta(
    'tempatMeninggal',
  );
  @override
  late final GeneratedColumn<String> tempatMeninggal = GeneratedColumn<String>(
    'tempat_meninggal',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metodePemakamanMeta = const VerificationMeta(
    'metodePemakaman',
  );
  @override
  late final GeneratedColumn<String> metodePemakaman = GeneratedColumn<String>(
    'metode_pemakaman',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tanggalPemakamanMeta = const VerificationMeta(
    'tanggalPemakaman',
  );
  @override
  late final GeneratedColumn<String> tanggalPemakaman = GeneratedColumn<String>(
    'tanggal_pemakaman',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _jamPemakamanMeta = const VerificationMeta(
    'jamPemakaman',
  );
  @override
  late final GeneratedColumn<String> jamPemakaman = GeneratedColumn<String>(
    'jam_pemakaman',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tempatPemakamanMeta = const VerificationMeta(
    'tempatPemakaman',
  );
  @override
  late final GeneratedColumn<String> tempatPemakaman = GeneratedColumn<String>(
    'tempat_pemakaman',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _snapshotSebelumMeta = const VerificationMeta(
    'snapshotSebelum',
  );
  @override
  late final GeneratedColumn<String> snapshotSebelum = GeneratedColumn<String>(
    'snapshot_sebelum',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wargaId,
    jenisMutasi,
    tanggalMutasi,
    alamatTerkait,
    keterangan,
    jamMeninggal,
    tempatMeninggal,
    metodePemakaman,
    tanggalPemakaman,
    jamPemakaman,
    tempatPemakaman,
    snapshotSebelum,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_mutasi';
  @override
  VerificationContext validateIntegrity(
    Insertable<LogMutasiRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('warga_id')) {
      context.handle(
        _wargaIdMeta,
        wargaId.isAcceptableOrUnknown(data['warga_id']!, _wargaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wargaIdMeta);
    }
    if (data.containsKey('jenis_mutasi')) {
      context.handle(
        _jenisMutasiMeta,
        jenisMutasi.isAcceptableOrUnknown(
          data['jenis_mutasi']!,
          _jenisMutasiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_jenisMutasiMeta);
    }
    if (data.containsKey('tanggal_mutasi')) {
      context.handle(
        _tanggalMutasiMeta,
        tanggalMutasi.isAcceptableOrUnknown(
          data['tanggal_mutasi']!,
          _tanggalMutasiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tanggalMutasiMeta);
    }
    if (data.containsKey('alamat_terkait')) {
      context.handle(
        _alamatTerkaitMeta,
        alamatTerkait.isAcceptableOrUnknown(
          data['alamat_terkait']!,
          _alamatTerkaitMeta,
        ),
      );
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    if (data.containsKey('jam_meninggal')) {
      context.handle(
        _jamMeninggalMeta,
        jamMeninggal.isAcceptableOrUnknown(
          data['jam_meninggal']!,
          _jamMeninggalMeta,
        ),
      );
    }
    if (data.containsKey('tempat_meninggal')) {
      context.handle(
        _tempatMeninggalMeta,
        tempatMeninggal.isAcceptableOrUnknown(
          data['tempat_meninggal']!,
          _tempatMeninggalMeta,
        ),
      );
    }
    if (data.containsKey('metode_pemakaman')) {
      context.handle(
        _metodePemakamanMeta,
        metodePemakaman.isAcceptableOrUnknown(
          data['metode_pemakaman']!,
          _metodePemakamanMeta,
        ),
      );
    }
    if (data.containsKey('tanggal_pemakaman')) {
      context.handle(
        _tanggalPemakamanMeta,
        tanggalPemakaman.isAcceptableOrUnknown(
          data['tanggal_pemakaman']!,
          _tanggalPemakamanMeta,
        ),
      );
    }
    if (data.containsKey('jam_pemakaman')) {
      context.handle(
        _jamPemakamanMeta,
        jamPemakaman.isAcceptableOrUnknown(
          data['jam_pemakaman']!,
          _jamPemakamanMeta,
        ),
      );
    }
    if (data.containsKey('tempat_pemakaman')) {
      context.handle(
        _tempatPemakamanMeta,
        tempatPemakaman.isAcceptableOrUnknown(
          data['tempat_pemakaman']!,
          _tempatPemakamanMeta,
        ),
      );
    }
    if (data.containsKey('snapshot_sebelum')) {
      context.handle(
        _snapshotSebelumMeta,
        snapshotSebelum.isAcceptableOrUnknown(
          data['snapshot_sebelum']!,
          _snapshotSebelumMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LogMutasiRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogMutasiRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      wargaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warga_id'],
      )!,
      jenisMutasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis_mutasi'],
      )!,
      tanggalMutasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal_mutasi'],
      )!,
      alamatTerkait: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat_terkait'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      )!,
      jamMeninggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jam_meninggal'],
      ),
      tempatMeninggal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tempat_meninggal'],
      ),
      metodePemakaman: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metode_pemakaman'],
      ),
      tanggalPemakaman: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal_pemakaman'],
      ),
      jamPemakaman: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jam_pemakaman'],
      ),
      tempatPemakaman: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tempat_pemakaman'],
      ),
      snapshotSebelum: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_sebelum'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LogMutasiTableTable createAlias(String alias) {
    return $LogMutasiTableTable(attachedDatabase, alias);
  }
}

class LogMutasiRow extends DataClass implements Insertable<LogMutasiRow> {
  final int id;
  final int wargaId;
  final String jenisMutasi;
  final String tanggalMutasi;
  final String alamatTerkait;
  final String keterangan;
  final String? jamMeninggal;
  final String? tempatMeninggal;
  final String? metodePemakaman;
  final String? tanggalPemakaman;
  final String? jamPemakaman;
  final String? tempatPemakaman;
  final String snapshotSebelum;
  final String createdAt;
  const LogMutasiRow({
    required this.id,
    required this.wargaId,
    required this.jenisMutasi,
    required this.tanggalMutasi,
    required this.alamatTerkait,
    required this.keterangan,
    this.jamMeninggal,
    this.tempatMeninggal,
    this.metodePemakaman,
    this.tanggalPemakaman,
    this.jamPemakaman,
    this.tempatPemakaman,
    required this.snapshotSebelum,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['warga_id'] = Variable<int>(wargaId);
    map['jenis_mutasi'] = Variable<String>(jenisMutasi);
    map['tanggal_mutasi'] = Variable<String>(tanggalMutasi);
    map['alamat_terkait'] = Variable<String>(alamatTerkait);
    map['keterangan'] = Variable<String>(keterangan);
    if (!nullToAbsent || jamMeninggal != null) {
      map['jam_meninggal'] = Variable<String>(jamMeninggal);
    }
    if (!nullToAbsent || tempatMeninggal != null) {
      map['tempat_meninggal'] = Variable<String>(tempatMeninggal);
    }
    if (!nullToAbsent || metodePemakaman != null) {
      map['metode_pemakaman'] = Variable<String>(metodePemakaman);
    }
    if (!nullToAbsent || tanggalPemakaman != null) {
      map['tanggal_pemakaman'] = Variable<String>(tanggalPemakaman);
    }
    if (!nullToAbsent || jamPemakaman != null) {
      map['jam_pemakaman'] = Variable<String>(jamPemakaman);
    }
    if (!nullToAbsent || tempatPemakaman != null) {
      map['tempat_pemakaman'] = Variable<String>(tempatPemakaman);
    }
    map['snapshot_sebelum'] = Variable<String>(snapshotSebelum);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  LogMutasiTableCompanion toCompanion(bool nullToAbsent) {
    return LogMutasiTableCompanion(
      id: Value(id),
      wargaId: Value(wargaId),
      jenisMutasi: Value(jenisMutasi),
      tanggalMutasi: Value(tanggalMutasi),
      alamatTerkait: Value(alamatTerkait),
      keterangan: Value(keterangan),
      jamMeninggal: jamMeninggal == null && nullToAbsent
          ? const Value.absent()
          : Value(jamMeninggal),
      tempatMeninggal: tempatMeninggal == null && nullToAbsent
          ? const Value.absent()
          : Value(tempatMeninggal),
      metodePemakaman: metodePemakaman == null && nullToAbsent
          ? const Value.absent()
          : Value(metodePemakaman),
      tanggalPemakaman: tanggalPemakaman == null && nullToAbsent
          ? const Value.absent()
          : Value(tanggalPemakaman),
      jamPemakaman: jamPemakaman == null && nullToAbsent
          ? const Value.absent()
          : Value(jamPemakaman),
      tempatPemakaman: tempatPemakaman == null && nullToAbsent
          ? const Value.absent()
          : Value(tempatPemakaman),
      snapshotSebelum: Value(snapshotSebelum),
      createdAt: Value(createdAt),
    );
  }

  factory LogMutasiRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogMutasiRow(
      id: serializer.fromJson<int>(json['id']),
      wargaId: serializer.fromJson<int>(json['wargaId']),
      jenisMutasi: serializer.fromJson<String>(json['jenisMutasi']),
      tanggalMutasi: serializer.fromJson<String>(json['tanggalMutasi']),
      alamatTerkait: serializer.fromJson<String>(json['alamatTerkait']),
      keterangan: serializer.fromJson<String>(json['keterangan']),
      jamMeninggal: serializer.fromJson<String?>(json['jamMeninggal']),
      tempatMeninggal: serializer.fromJson<String?>(json['tempatMeninggal']),
      metodePemakaman: serializer.fromJson<String?>(json['metodePemakaman']),
      tanggalPemakaman: serializer.fromJson<String?>(json['tanggalPemakaman']),
      jamPemakaman: serializer.fromJson<String?>(json['jamPemakaman']),
      tempatPemakaman: serializer.fromJson<String?>(json['tempatPemakaman']),
      snapshotSebelum: serializer.fromJson<String>(json['snapshotSebelum']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'wargaId': serializer.toJson<int>(wargaId),
      'jenisMutasi': serializer.toJson<String>(jenisMutasi),
      'tanggalMutasi': serializer.toJson<String>(tanggalMutasi),
      'alamatTerkait': serializer.toJson<String>(alamatTerkait),
      'keterangan': serializer.toJson<String>(keterangan),
      'jamMeninggal': serializer.toJson<String?>(jamMeninggal),
      'tempatMeninggal': serializer.toJson<String?>(tempatMeninggal),
      'metodePemakaman': serializer.toJson<String?>(metodePemakaman),
      'tanggalPemakaman': serializer.toJson<String?>(tanggalPemakaman),
      'jamPemakaman': serializer.toJson<String?>(jamPemakaman),
      'tempatPemakaman': serializer.toJson<String?>(tempatPemakaman),
      'snapshotSebelum': serializer.toJson<String>(snapshotSebelum),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  LogMutasiRow copyWith({
    int? id,
    int? wargaId,
    String? jenisMutasi,
    String? tanggalMutasi,
    String? alamatTerkait,
    String? keterangan,
    Value<String?> jamMeninggal = const Value.absent(),
    Value<String?> tempatMeninggal = const Value.absent(),
    Value<String?> metodePemakaman = const Value.absent(),
    Value<String?> tanggalPemakaman = const Value.absent(),
    Value<String?> jamPemakaman = const Value.absent(),
    Value<String?> tempatPemakaman = const Value.absent(),
    String? snapshotSebelum,
    String? createdAt,
  }) => LogMutasiRow(
    id: id ?? this.id,
    wargaId: wargaId ?? this.wargaId,
    jenisMutasi: jenisMutasi ?? this.jenisMutasi,
    tanggalMutasi: tanggalMutasi ?? this.tanggalMutasi,
    alamatTerkait: alamatTerkait ?? this.alamatTerkait,
    keterangan: keterangan ?? this.keterangan,
    jamMeninggal: jamMeninggal.present ? jamMeninggal.value : this.jamMeninggal,
    tempatMeninggal: tempatMeninggal.present
        ? tempatMeninggal.value
        : this.tempatMeninggal,
    metodePemakaman: metodePemakaman.present
        ? metodePemakaman.value
        : this.metodePemakaman,
    tanggalPemakaman: tanggalPemakaman.present
        ? tanggalPemakaman.value
        : this.tanggalPemakaman,
    jamPemakaman: jamPemakaman.present ? jamPemakaman.value : this.jamPemakaman,
    tempatPemakaman: tempatPemakaman.present
        ? tempatPemakaman.value
        : this.tempatPemakaman,
    snapshotSebelum: snapshotSebelum ?? this.snapshotSebelum,
    createdAt: createdAt ?? this.createdAt,
  );
  LogMutasiRow copyWithCompanion(LogMutasiTableCompanion data) {
    return LogMutasiRow(
      id: data.id.present ? data.id.value : this.id,
      wargaId: data.wargaId.present ? data.wargaId.value : this.wargaId,
      jenisMutasi: data.jenisMutasi.present
          ? data.jenisMutasi.value
          : this.jenisMutasi,
      tanggalMutasi: data.tanggalMutasi.present
          ? data.tanggalMutasi.value
          : this.tanggalMutasi,
      alamatTerkait: data.alamatTerkait.present
          ? data.alamatTerkait.value
          : this.alamatTerkait,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      jamMeninggal: data.jamMeninggal.present
          ? data.jamMeninggal.value
          : this.jamMeninggal,
      tempatMeninggal: data.tempatMeninggal.present
          ? data.tempatMeninggal.value
          : this.tempatMeninggal,
      metodePemakaman: data.metodePemakaman.present
          ? data.metodePemakaman.value
          : this.metodePemakaman,
      tanggalPemakaman: data.tanggalPemakaman.present
          ? data.tanggalPemakaman.value
          : this.tanggalPemakaman,
      jamPemakaman: data.jamPemakaman.present
          ? data.jamPemakaman.value
          : this.jamPemakaman,
      tempatPemakaman: data.tempatPemakaman.present
          ? data.tempatPemakaman.value
          : this.tempatPemakaman,
      snapshotSebelum: data.snapshotSebelum.present
          ? data.snapshotSebelum.value
          : this.snapshotSebelum,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogMutasiRow(')
          ..write('id: $id, ')
          ..write('wargaId: $wargaId, ')
          ..write('jenisMutasi: $jenisMutasi, ')
          ..write('tanggalMutasi: $tanggalMutasi, ')
          ..write('alamatTerkait: $alamatTerkait, ')
          ..write('keterangan: $keterangan, ')
          ..write('jamMeninggal: $jamMeninggal, ')
          ..write('tempatMeninggal: $tempatMeninggal, ')
          ..write('metodePemakaman: $metodePemakaman, ')
          ..write('tanggalPemakaman: $tanggalPemakaman, ')
          ..write('jamPemakaman: $jamPemakaman, ')
          ..write('tempatPemakaman: $tempatPemakaman, ')
          ..write('snapshotSebelum: $snapshotSebelum, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    wargaId,
    jenisMutasi,
    tanggalMutasi,
    alamatTerkait,
    keterangan,
    jamMeninggal,
    tempatMeninggal,
    metodePemakaman,
    tanggalPemakaman,
    jamPemakaman,
    tempatPemakaman,
    snapshotSebelum,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogMutasiRow &&
          other.id == this.id &&
          other.wargaId == this.wargaId &&
          other.jenisMutasi == this.jenisMutasi &&
          other.tanggalMutasi == this.tanggalMutasi &&
          other.alamatTerkait == this.alamatTerkait &&
          other.keterangan == this.keterangan &&
          other.jamMeninggal == this.jamMeninggal &&
          other.tempatMeninggal == this.tempatMeninggal &&
          other.metodePemakaman == this.metodePemakaman &&
          other.tanggalPemakaman == this.tanggalPemakaman &&
          other.jamPemakaman == this.jamPemakaman &&
          other.tempatPemakaman == this.tempatPemakaman &&
          other.snapshotSebelum == this.snapshotSebelum &&
          other.createdAt == this.createdAt);
}

class LogMutasiTableCompanion extends UpdateCompanion<LogMutasiRow> {
  final Value<int> id;
  final Value<int> wargaId;
  final Value<String> jenisMutasi;
  final Value<String> tanggalMutasi;
  final Value<String> alamatTerkait;
  final Value<String> keterangan;
  final Value<String?> jamMeninggal;
  final Value<String?> tempatMeninggal;
  final Value<String?> metodePemakaman;
  final Value<String?> tanggalPemakaman;
  final Value<String?> jamPemakaman;
  final Value<String?> tempatPemakaman;
  final Value<String> snapshotSebelum;
  final Value<String> createdAt;
  const LogMutasiTableCompanion({
    this.id = const Value.absent(),
    this.wargaId = const Value.absent(),
    this.jenisMutasi = const Value.absent(),
    this.tanggalMutasi = const Value.absent(),
    this.alamatTerkait = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.jamMeninggal = const Value.absent(),
    this.tempatMeninggal = const Value.absent(),
    this.metodePemakaman = const Value.absent(),
    this.tanggalPemakaman = const Value.absent(),
    this.jamPemakaman = const Value.absent(),
    this.tempatPemakaman = const Value.absent(),
    this.snapshotSebelum = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LogMutasiTableCompanion.insert({
    this.id = const Value.absent(),
    required int wargaId,
    required String jenisMutasi,
    required String tanggalMutasi,
    this.alamatTerkait = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.jamMeninggal = const Value.absent(),
    this.tempatMeninggal = const Value.absent(),
    this.metodePemakaman = const Value.absent(),
    this.tanggalPemakaman = const Value.absent(),
    this.jamPemakaman = const Value.absent(),
    this.tempatPemakaman = const Value.absent(),
    this.snapshotSebelum = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : wargaId = Value(wargaId),
       jenisMutasi = Value(jenisMutasi),
       tanggalMutasi = Value(tanggalMutasi);
  static Insertable<LogMutasiRow> custom({
    Expression<int>? id,
    Expression<int>? wargaId,
    Expression<String>? jenisMutasi,
    Expression<String>? tanggalMutasi,
    Expression<String>? alamatTerkait,
    Expression<String>? keterangan,
    Expression<String>? jamMeninggal,
    Expression<String>? tempatMeninggal,
    Expression<String>? metodePemakaman,
    Expression<String>? tanggalPemakaman,
    Expression<String>? jamPemakaman,
    Expression<String>? tempatPemakaman,
    Expression<String>? snapshotSebelum,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wargaId != null) 'warga_id': wargaId,
      if (jenisMutasi != null) 'jenis_mutasi': jenisMutasi,
      if (tanggalMutasi != null) 'tanggal_mutasi': tanggalMutasi,
      if (alamatTerkait != null) 'alamat_terkait': alamatTerkait,
      if (keterangan != null) 'keterangan': keterangan,
      if (jamMeninggal != null) 'jam_meninggal': jamMeninggal,
      if (tempatMeninggal != null) 'tempat_meninggal': tempatMeninggal,
      if (metodePemakaman != null) 'metode_pemakaman': metodePemakaman,
      if (tanggalPemakaman != null) 'tanggal_pemakaman': tanggalPemakaman,
      if (jamPemakaman != null) 'jam_pemakaman': jamPemakaman,
      if (tempatPemakaman != null) 'tempat_pemakaman': tempatPemakaman,
      if (snapshotSebelum != null) 'snapshot_sebelum': snapshotSebelum,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LogMutasiTableCompanion copyWith({
    Value<int>? id,
    Value<int>? wargaId,
    Value<String>? jenisMutasi,
    Value<String>? tanggalMutasi,
    Value<String>? alamatTerkait,
    Value<String>? keterangan,
    Value<String?>? jamMeninggal,
    Value<String?>? tempatMeninggal,
    Value<String?>? metodePemakaman,
    Value<String?>? tanggalPemakaman,
    Value<String?>? jamPemakaman,
    Value<String?>? tempatPemakaman,
    Value<String>? snapshotSebelum,
    Value<String>? createdAt,
  }) {
    return LogMutasiTableCompanion(
      id: id ?? this.id,
      wargaId: wargaId ?? this.wargaId,
      jenisMutasi: jenisMutasi ?? this.jenisMutasi,
      tanggalMutasi: tanggalMutasi ?? this.tanggalMutasi,
      alamatTerkait: alamatTerkait ?? this.alamatTerkait,
      keterangan: keterangan ?? this.keterangan,
      jamMeninggal: jamMeninggal ?? this.jamMeninggal,
      tempatMeninggal: tempatMeninggal ?? this.tempatMeninggal,
      metodePemakaman: metodePemakaman ?? this.metodePemakaman,
      tanggalPemakaman: tanggalPemakaman ?? this.tanggalPemakaman,
      jamPemakaman: jamPemakaman ?? this.jamPemakaman,
      tempatPemakaman: tempatPemakaman ?? this.tempatPemakaman,
      snapshotSebelum: snapshotSebelum ?? this.snapshotSebelum,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (wargaId.present) {
      map['warga_id'] = Variable<int>(wargaId.value);
    }
    if (jenisMutasi.present) {
      map['jenis_mutasi'] = Variable<String>(jenisMutasi.value);
    }
    if (tanggalMutasi.present) {
      map['tanggal_mutasi'] = Variable<String>(tanggalMutasi.value);
    }
    if (alamatTerkait.present) {
      map['alamat_terkait'] = Variable<String>(alamatTerkait.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (jamMeninggal.present) {
      map['jam_meninggal'] = Variable<String>(jamMeninggal.value);
    }
    if (tempatMeninggal.present) {
      map['tempat_meninggal'] = Variable<String>(tempatMeninggal.value);
    }
    if (metodePemakaman.present) {
      map['metode_pemakaman'] = Variable<String>(metodePemakaman.value);
    }
    if (tanggalPemakaman.present) {
      map['tanggal_pemakaman'] = Variable<String>(tanggalPemakaman.value);
    }
    if (jamPemakaman.present) {
      map['jam_pemakaman'] = Variable<String>(jamPemakaman.value);
    }
    if (tempatPemakaman.present) {
      map['tempat_pemakaman'] = Variable<String>(tempatPemakaman.value);
    }
    if (snapshotSebelum.present) {
      map['snapshot_sebelum'] = Variable<String>(snapshotSebelum.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogMutasiTableCompanion(')
          ..write('id: $id, ')
          ..write('wargaId: $wargaId, ')
          ..write('jenisMutasi: $jenisMutasi, ')
          ..write('tanggalMutasi: $tanggalMutasi, ')
          ..write('alamatTerkait: $alamatTerkait, ')
          ..write('keterangan: $keterangan, ')
          ..write('jamMeninggal: $jamMeninggal, ')
          ..write('tempatMeninggal: $tempatMeninggal, ')
          ..write('metodePemakaman: $metodePemakaman, ')
          ..write('tanggalPemakaman: $tanggalPemakaman, ')
          ..write('jamPemakaman: $jamPemakaman, ')
          ..write('tempatPemakaman: $tempatPemakaman, ')
          ..write('snapshotSebelum: $snapshotSebelum, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TagsTableTable extends TagsTable
    with TableInfo<$TagsTableTable, TagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warnaMeta = const VerificationMeta('warna');
  @override
  late final GeneratedColumn<String> warna = GeneratedColumn<String>(
    'warna',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#B85D43'),
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('warga'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, nama, warna, scope];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<TagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('warna')) {
      context.handle(
        _warnaMeta,
        warna.isAcceptableOrUnknown(data['warna']!, _warnaMeta),
      );
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      warna: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}warna'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
    );
  }

  @override
  $TagsTableTable createAlias(String alias) {
    return $TagsTableTable(attachedDatabase, alias);
  }
}

class TagRow extends DataClass implements Insertable<TagRow> {
  final int id;
  final String nama;
  final String warna;
  final String scope;
  const TagRow({
    required this.id,
    required this.nama,
    required this.warna,
    required this.scope,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama'] = Variable<String>(nama);
    map['warna'] = Variable<String>(warna);
    map['scope'] = Variable<String>(scope);
    return map;
  }

  TagsTableCompanion toCompanion(bool nullToAbsent) {
    return TagsTableCompanion(
      id: Value(id),
      nama: Value(nama),
      warna: Value(warna),
      scope: Value(scope),
    );
  }

  factory TagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagRow(
      id: serializer.fromJson<int>(json['id']),
      nama: serializer.fromJson<String>(json['nama']),
      warna: serializer.fromJson<String>(json['warna']),
      scope: serializer.fromJson<String>(json['scope']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nama': serializer.toJson<String>(nama),
      'warna': serializer.toJson<String>(warna),
      'scope': serializer.toJson<String>(scope),
    };
  }

  TagRow copyWith({int? id, String? nama, String? warna, String? scope}) =>
      TagRow(
        id: id ?? this.id,
        nama: nama ?? this.nama,
        warna: warna ?? this.warna,
        scope: scope ?? this.scope,
      );
  TagRow copyWithCompanion(TagsTableCompanion data) {
    return TagRow(
      id: data.id.present ? data.id.value : this.id,
      nama: data.nama.present ? data.nama.value : this.nama,
      warna: data.warna.present ? data.warna.value : this.warna,
      scope: data.scope.present ? data.scope.value : this.scope,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagRow(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('warna: $warna, ')
          ..write('scope: $scope')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nama, warna, scope);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagRow &&
          other.id == this.id &&
          other.nama == this.nama &&
          other.warna == this.warna &&
          other.scope == this.scope);
}

class TagsTableCompanion extends UpdateCompanion<TagRow> {
  final Value<int> id;
  final Value<String> nama;
  final Value<String> warna;
  final Value<String> scope;
  const TagsTableCompanion({
    this.id = const Value.absent(),
    this.nama = const Value.absent(),
    this.warna = const Value.absent(),
    this.scope = const Value.absent(),
  });
  TagsTableCompanion.insert({
    this.id = const Value.absent(),
    required String nama,
    this.warna = const Value.absent(),
    this.scope = const Value.absent(),
  }) : nama = Value(nama);
  static Insertable<TagRow> custom({
    Expression<int>? id,
    Expression<String>? nama,
    Expression<String>? warna,
    Expression<String>? scope,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nama != null) 'nama': nama,
      if (warna != null) 'warna': warna,
      if (scope != null) 'scope': scope,
    });
  }

  TagsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? nama,
    Value<String>? warna,
    Value<String>? scope,
  }) {
    return TagsTableCompanion(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      warna: warna ?? this.warna,
      scope: scope ?? this.scope,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (warna.present) {
      map['warna'] = Variable<String>(warna.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsTableCompanion(')
          ..write('id: $id, ')
          ..write('nama: $nama, ')
          ..write('warna: $warna, ')
          ..write('scope: $scope')
          ..write(')'))
        .toString();
  }
}

class $WargaTagsTableTable extends WargaTagsTable
    with TableInfo<$WargaTagsTableTable, WargaTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WargaTagsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wargaIdMeta = const VerificationMeta(
    'wargaId',
  );
  @override
  late final GeneratedColumn<int> wargaId = GeneratedColumn<int>(
    'warga_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES warga(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tags(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [wargaId, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'warga_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<WargaTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('warga_id')) {
      context.handle(
        _wargaIdMeta,
        wargaId.isAcceptableOrUnknown(data['warga_id']!, _wargaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wargaIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wargaId, tagId};
  @override
  WargaTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WargaTagRow(
      wargaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warga_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $WargaTagsTableTable createAlias(String alias) {
    return $WargaTagsTableTable(attachedDatabase, alias);
  }
}

class WargaTagRow extends DataClass implements Insertable<WargaTagRow> {
  final int wargaId;
  final int tagId;
  const WargaTagRow({required this.wargaId, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['warga_id'] = Variable<int>(wargaId);
    map['tag_id'] = Variable<int>(tagId);
    return map;
  }

  WargaTagsTableCompanion toCompanion(bool nullToAbsent) {
    return WargaTagsTableCompanion(
      wargaId: Value(wargaId),
      tagId: Value(tagId),
    );
  }

  factory WargaTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WargaTagRow(
      wargaId: serializer.fromJson<int>(json['wargaId']),
      tagId: serializer.fromJson<int>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wargaId': serializer.toJson<int>(wargaId),
      'tagId': serializer.toJson<int>(tagId),
    };
  }

  WargaTagRow copyWith({int? wargaId, int? tagId}) =>
      WargaTagRow(wargaId: wargaId ?? this.wargaId, tagId: tagId ?? this.tagId);
  WargaTagRow copyWithCompanion(WargaTagsTableCompanion data) {
    return WargaTagRow(
      wargaId: data.wargaId.present ? data.wargaId.value : this.wargaId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WargaTagRow(')
          ..write('wargaId: $wargaId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wargaId, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WargaTagRow &&
          other.wargaId == this.wargaId &&
          other.tagId == this.tagId);
}

class WargaTagsTableCompanion extends UpdateCompanion<WargaTagRow> {
  final Value<int> wargaId;
  final Value<int> tagId;
  final Value<int> rowid;
  const WargaTagsTableCompanion({
    this.wargaId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WargaTagsTableCompanion.insert({
    required int wargaId,
    required int tagId,
    this.rowid = const Value.absent(),
  }) : wargaId = Value(wargaId),
       tagId = Value(tagId);
  static Insertable<WargaTagRow> custom({
    Expression<int>? wargaId,
    Expression<int>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wargaId != null) 'warga_id': wargaId,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WargaTagsTableCompanion copyWith({
    Value<int>? wargaId,
    Value<int>? tagId,
    Value<int>? rowid,
  }) {
    return WargaTagsTableCompanion(
      wargaId: wargaId ?? this.wargaId,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wargaId.present) {
      map['warga_id'] = Variable<int>(wargaId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WargaTagsTableCompanion(')
          ..write('wargaId: $wargaId, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KkTagsTableTable extends KkTagsTable
    with TableInfo<$KkTagsTableTable, KkTagRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KkTagsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noKkMeta = const VerificationMeta('noKk');
  @override
  late final GeneratedColumn<String> noKk = GeneratedColumn<String>(
    'no_kk',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES kartu_keluarga(no_kk) ON UPDATE CASCADE ON DELETE CASCADE',
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES tags(id) ON DELETE CASCADE',
  );
  @override
  List<GeneratedColumn> get $columns => [noKk, tagId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kk_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<KkTagRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('no_kk')) {
      context.handle(
        _noKkMeta,
        noKk.isAcceptableOrUnknown(data['no_kk']!, _noKkMeta),
      );
    } else if (isInserting) {
      context.missing(_noKkMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noKk, tagId};
  @override
  KkTagRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KkTagRow(
      noKk: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}no_kk'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      )!,
    );
  }

  @override
  $KkTagsTableTable createAlias(String alias) {
    return $KkTagsTableTable(attachedDatabase, alias);
  }
}

class KkTagRow extends DataClass implements Insertable<KkTagRow> {
  final String noKk;
  final int tagId;
  const KkTagRow({required this.noKk, required this.tagId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['no_kk'] = Variable<String>(noKk);
    map['tag_id'] = Variable<int>(tagId);
    return map;
  }

  KkTagsTableCompanion toCompanion(bool nullToAbsent) {
    return KkTagsTableCompanion(noKk: Value(noKk), tagId: Value(tagId));
  }

  factory KkTagRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KkTagRow(
      noKk: serializer.fromJson<String>(json['noKk']),
      tagId: serializer.fromJson<int>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noKk': serializer.toJson<String>(noKk),
      'tagId': serializer.toJson<int>(tagId),
    };
  }

  KkTagRow copyWith({String? noKk, int? tagId}) =>
      KkTagRow(noKk: noKk ?? this.noKk, tagId: tagId ?? this.tagId);
  KkTagRow copyWithCompanion(KkTagsTableCompanion data) {
    return KkTagRow(
      noKk: data.noKk.present ? data.noKk.value : this.noKk,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KkTagRow(')
          ..write('noKk: $noKk, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noKk, tagId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KkTagRow &&
          other.noKk == this.noKk &&
          other.tagId == this.tagId);
}

class KkTagsTableCompanion extends UpdateCompanion<KkTagRow> {
  final Value<String> noKk;
  final Value<int> tagId;
  final Value<int> rowid;
  const KkTagsTableCompanion({
    this.noKk = const Value.absent(),
    this.tagId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KkTagsTableCompanion.insert({
    required String noKk,
    required int tagId,
    this.rowid = const Value.absent(),
  }) : noKk = Value(noKk),
       tagId = Value(tagId);
  static Insertable<KkTagRow> custom({
    Expression<String>? noKk,
    Expression<int>? tagId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noKk != null) 'no_kk': noKk,
      if (tagId != null) 'tag_id': tagId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KkTagsTableCompanion copyWith({
    Value<String>? noKk,
    Value<int>? tagId,
    Value<int>? rowid,
  }) {
    return KkTagsTableCompanion(
      noKk: noKk ?? this.noKk,
      tagId: tagId ?? this.tagId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noKk.present) {
      map['no_kk'] = Variable<String>(noKk.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KkTagsTableCompanion(')
          ..write('noKk: $noKk, ')
          ..write('tagId: $tagId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocxTemplatesTableTable extends DocxTemplatesTable
    with TableInfo<$DocxTemplatesTableTable, DocxTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocxTemplatesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _namaTemplateMeta = const VerificationMeta(
    'namaTemplate',
  );
  @override
  late final GeneratedColumn<String> namaTemplate = GeneratedColumn<String>(
    'nama_template',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kategoriMeta = const VerificationMeta(
    'kategori',
  );
  @override
  late final GeneratedColumn<String> kategori = GeneratedColumn<String>(
    'kategori',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('umum'),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placeholdersJsonMeta = const VerificationMeta(
    'placeholdersJson',
  );
  @override
  late final GeneratedColumn<String> placeholdersJson = GeneratedColumn<String>(
    'placeholders_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    namaTemplate,
    kategori,
    filePath,
    placeholdersJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'docx_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocxTemplateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nama_template')) {
      context.handle(
        _namaTemplateMeta,
        namaTemplate.isAcceptableOrUnknown(
          data['nama_template']!,
          _namaTemplateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaTemplateMeta);
    }
    if (data.containsKey('kategori')) {
      context.handle(
        _kategoriMeta,
        kategori.isAcceptableOrUnknown(data['kategori']!, _kategoriMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('placeholders_json')) {
      context.handle(
        _placeholdersJsonMeta,
        placeholdersJson.isAcceptableOrUnknown(
          data['placeholders_json']!,
          _placeholdersJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocxTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocxTemplateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      namaTemplate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_template'],
      )!,
      kategori: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      placeholdersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}placeholders_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DocxTemplatesTableTable createAlias(String alias) {
    return $DocxTemplatesTableTable(attachedDatabase, alias);
  }
}

class DocxTemplateRow extends DataClass implements Insertable<DocxTemplateRow> {
  final int id;
  final String namaTemplate;
  final String kategori;
  final String filePath;
  final String placeholdersJson;
  final String updatedAt;
  const DocxTemplateRow({
    required this.id,
    required this.namaTemplate,
    required this.kategori,
    required this.filePath,
    required this.placeholdersJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nama_template'] = Variable<String>(namaTemplate);
    map['kategori'] = Variable<String>(kategori);
    map['file_path'] = Variable<String>(filePath);
    map['placeholders_json'] = Variable<String>(placeholdersJson);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  DocxTemplatesTableCompanion toCompanion(bool nullToAbsent) {
    return DocxTemplatesTableCompanion(
      id: Value(id),
      namaTemplate: Value(namaTemplate),
      kategori: Value(kategori),
      filePath: Value(filePath),
      placeholdersJson: Value(placeholdersJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory DocxTemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocxTemplateRow(
      id: serializer.fromJson<int>(json['id']),
      namaTemplate: serializer.fromJson<String>(json['namaTemplate']),
      kategori: serializer.fromJson<String>(json['kategori']),
      filePath: serializer.fromJson<String>(json['filePath']),
      placeholdersJson: serializer.fromJson<String>(json['placeholdersJson']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'namaTemplate': serializer.toJson<String>(namaTemplate),
      'kategori': serializer.toJson<String>(kategori),
      'filePath': serializer.toJson<String>(filePath),
      'placeholdersJson': serializer.toJson<String>(placeholdersJson),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  DocxTemplateRow copyWith({
    int? id,
    String? namaTemplate,
    String? kategori,
    String? filePath,
    String? placeholdersJson,
    String? updatedAt,
  }) => DocxTemplateRow(
    id: id ?? this.id,
    namaTemplate: namaTemplate ?? this.namaTemplate,
    kategori: kategori ?? this.kategori,
    filePath: filePath ?? this.filePath,
    placeholdersJson: placeholdersJson ?? this.placeholdersJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DocxTemplateRow copyWithCompanion(DocxTemplatesTableCompanion data) {
    return DocxTemplateRow(
      id: data.id.present ? data.id.value : this.id,
      namaTemplate: data.namaTemplate.present
          ? data.namaTemplate.value
          : this.namaTemplate,
      kategori: data.kategori.present ? data.kategori.value : this.kategori,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      placeholdersJson: data.placeholdersJson.present
          ? data.placeholdersJson.value
          : this.placeholdersJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocxTemplateRow(')
          ..write('id: $id, ')
          ..write('namaTemplate: $namaTemplate, ')
          ..write('kategori: $kategori, ')
          ..write('filePath: $filePath, ')
          ..write('placeholdersJson: $placeholdersJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    namaTemplate,
    kategori,
    filePath,
    placeholdersJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocxTemplateRow &&
          other.id == this.id &&
          other.namaTemplate == this.namaTemplate &&
          other.kategori == this.kategori &&
          other.filePath == this.filePath &&
          other.placeholdersJson == this.placeholdersJson &&
          other.updatedAt == this.updatedAt);
}

class DocxTemplatesTableCompanion extends UpdateCompanion<DocxTemplateRow> {
  final Value<int> id;
  final Value<String> namaTemplate;
  final Value<String> kategori;
  final Value<String> filePath;
  final Value<String> placeholdersJson;
  final Value<String> updatedAt;
  const DocxTemplatesTableCompanion({
    this.id = const Value.absent(),
    this.namaTemplate = const Value.absent(),
    this.kategori = const Value.absent(),
    this.filePath = const Value.absent(),
    this.placeholdersJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DocxTemplatesTableCompanion.insert({
    this.id = const Value.absent(),
    required String namaTemplate,
    this.kategori = const Value.absent(),
    required String filePath,
    this.placeholdersJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : namaTemplate = Value(namaTemplate),
       filePath = Value(filePath);
  static Insertable<DocxTemplateRow> custom({
    Expression<int>? id,
    Expression<String>? namaTemplate,
    Expression<String>? kategori,
    Expression<String>? filePath,
    Expression<String>? placeholdersJson,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (namaTemplate != null) 'nama_template': namaTemplate,
      if (kategori != null) 'kategori': kategori,
      if (filePath != null) 'file_path': filePath,
      if (placeholdersJson != null) 'placeholders_json': placeholdersJson,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DocxTemplatesTableCompanion copyWith({
    Value<int>? id,
    Value<String>? namaTemplate,
    Value<String>? kategori,
    Value<String>? filePath,
    Value<String>? placeholdersJson,
    Value<String>? updatedAt,
  }) {
    return DocxTemplatesTableCompanion(
      id: id ?? this.id,
      namaTemplate: namaTemplate ?? this.namaTemplate,
      kategori: kategori ?? this.kategori,
      filePath: filePath ?? this.filePath,
      placeholdersJson: placeholdersJson ?? this.placeholdersJson,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (namaTemplate.present) {
      map['nama_template'] = Variable<String>(namaTemplate.value);
    }
    if (kategori.present) {
      map['kategori'] = Variable<String>(kategori.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (placeholdersJson.present) {
      map['placeholders_json'] = Variable<String>(placeholdersJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocxTemplatesTableCompanion(')
          ..write('id: $id, ')
          ..write('namaTemplate: $namaTemplate, ')
          ..write('kategori: $kategori, ')
          ..write('filePath: $filePath, ')
          ..write('placeholdersJson: $placeholdersJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LogSuratTableTable extends LogSuratTable
    with TableInfo<$LogSuratTableTable, LogSuratRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogSuratTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomorSuratMeta = const VerificationMeta(
    'nomorSurat',
  );
  @override
  late final GeneratedColumn<String> nomorSurat = GeneratedColumn<String>(
    'nomor_surat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noUrutMeta = const VerificationMeta('noUrut');
  @override
  late final GeneratedColumn<int> noUrut = GeneratedColumn<int>(
    'no_urut',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tahunBukuMeta = const VerificationMeta(
    'tahunBuku',
  );
  @override
  late final GeneratedColumn<int> tahunBuku = GeneratedColumn<int>(
    'tahun_buku',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL REFERENCES docx_templates(id) ON DELETE SET NULL',
  );
  static const VerificationMeta _namaJenisSuratMeta = const VerificationMeta(
    'namaJenisSurat',
  );
  @override
  late final GeneratedColumn<String> namaJenisSurat = GeneratedColumn<String>(
    'nama_jenis_surat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wargaIdMeta = const VerificationMeta(
    'wargaId',
  );
  @override
  late final GeneratedColumn<int> wargaId = GeneratedColumn<int>(
    'warga_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL REFERENCES warga(id) ON DELETE SET NULL',
  );
  static const VerificationMeta _namaWargaSnapshotMeta = const VerificationMeta(
    'namaWargaSnapshot',
  );
  @override
  late final GeneratedColumn<String> namaWargaSnapshot =
      GeneratedColumn<String>(
        'nama_warga_snapshot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _nikWargaSnapshotMeta = const VerificationMeta(
    'nikWargaSnapshot',
  );
  @override
  late final GeneratedColumn<String> nikWargaSnapshot = GeneratedColumn<String>(
    'nik_warga_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _keperluanMeta = const VerificationMeta(
    'keperluan',
  );
  @override
  late final GeneratedColumn<String> keperluan = GeneratedColumn<String>(
    'keperluan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tanggalTerbitMeta = const VerificationMeta(
    'tanggalTerbit',
  );
  @override
  late final GeneratedColumn<String> tanggalTerbit = GeneratedColumn<String>(
    'tanggal_terbit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nomorSurat,
    noUrut,
    tahunBuku,
    templateId,
    namaJenisSurat,
    wargaId,
    namaWargaSnapshot,
    nikWargaSnapshot,
    keperluan,
    tanggalTerbit,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_surat';
  @override
  VerificationContext validateIntegrity(
    Insertable<LogSuratRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nomor_surat')) {
      context.handle(
        _nomorSuratMeta,
        nomorSurat.isAcceptableOrUnknown(data['nomor_surat']!, _nomorSuratMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorSuratMeta);
    }
    if (data.containsKey('no_urut')) {
      context.handle(
        _noUrutMeta,
        noUrut.isAcceptableOrUnknown(data['no_urut']!, _noUrutMeta),
      );
    } else if (isInserting) {
      context.missing(_noUrutMeta);
    }
    if (data.containsKey('tahun_buku')) {
      context.handle(
        _tahunBukuMeta,
        tahunBuku.isAcceptableOrUnknown(data['tahun_buku']!, _tahunBukuMeta),
      );
    } else if (isInserting) {
      context.missing(_tahunBukuMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('nama_jenis_surat')) {
      context.handle(
        _namaJenisSuratMeta,
        namaJenisSurat.isAcceptableOrUnknown(
          data['nama_jenis_surat']!,
          _namaJenisSuratMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaJenisSuratMeta);
    }
    if (data.containsKey('warga_id')) {
      context.handle(
        _wargaIdMeta,
        wargaId.isAcceptableOrUnknown(data['warga_id']!, _wargaIdMeta),
      );
    }
    if (data.containsKey('nama_warga_snapshot')) {
      context.handle(
        _namaWargaSnapshotMeta,
        namaWargaSnapshot.isAcceptableOrUnknown(
          data['nama_warga_snapshot']!,
          _namaWargaSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaWargaSnapshotMeta);
    }
    if (data.containsKey('nik_warga_snapshot')) {
      context.handle(
        _nikWargaSnapshotMeta,
        nikWargaSnapshot.isAcceptableOrUnknown(
          data['nik_warga_snapshot']!,
          _nikWargaSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('keperluan')) {
      context.handle(
        _keperluanMeta,
        keperluan.isAcceptableOrUnknown(data['keperluan']!, _keperluanMeta),
      );
    }
    if (data.containsKey('tanggal_terbit')) {
      context.handle(
        _tanggalTerbitMeta,
        tanggalTerbit.isAcceptableOrUnknown(
          data['tanggal_terbit']!,
          _tanggalTerbitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tanggalTerbitMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LogSuratRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogSuratRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nomorSurat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nomor_surat'],
      )!,
      noUrut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}no_urut'],
      )!,
      tahunBuku: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tahun_buku'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      ),
      namaJenisSurat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_jenis_surat'],
      )!,
      wargaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warga_id'],
      ),
      namaWargaSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_warga_snapshot'],
      )!,
      nikWargaSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nik_warga_snapshot'],
      )!,
      keperluan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keperluan'],
      )!,
      tanggalTerbit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal_terbit'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LogSuratTableTable createAlias(String alias) {
    return $LogSuratTableTable(attachedDatabase, alias);
  }
}

class LogSuratRow extends DataClass implements Insertable<LogSuratRow> {
  final int id;
  final String nomorSurat;
  final int noUrut;
  final int tahunBuku;
  final int? templateId;
  final String namaJenisSurat;
  final int? wargaId;
  final String namaWargaSnapshot;
  final String nikWargaSnapshot;
  final String keperluan;
  final String tanggalTerbit;
  final String createdAt;
  const LogSuratRow({
    required this.id,
    required this.nomorSurat,
    required this.noUrut,
    required this.tahunBuku,
    this.templateId,
    required this.namaJenisSurat,
    this.wargaId,
    required this.namaWargaSnapshot,
    required this.nikWargaSnapshot,
    required this.keperluan,
    required this.tanggalTerbit,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nomor_surat'] = Variable<String>(nomorSurat);
    map['no_urut'] = Variable<int>(noUrut);
    map['tahun_buku'] = Variable<int>(tahunBuku);
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<int>(templateId);
    }
    map['nama_jenis_surat'] = Variable<String>(namaJenisSurat);
    if (!nullToAbsent || wargaId != null) {
      map['warga_id'] = Variable<int>(wargaId);
    }
    map['nama_warga_snapshot'] = Variable<String>(namaWargaSnapshot);
    map['nik_warga_snapshot'] = Variable<String>(nikWargaSnapshot);
    map['keperluan'] = Variable<String>(keperluan);
    map['tanggal_terbit'] = Variable<String>(tanggalTerbit);
    map['created_at'] = Variable<String>(createdAt);
    return map;
  }

  LogSuratTableCompanion toCompanion(bool nullToAbsent) {
    return LogSuratTableCompanion(
      id: Value(id),
      nomorSurat: Value(nomorSurat),
      noUrut: Value(noUrut),
      tahunBuku: Value(tahunBuku),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      namaJenisSurat: Value(namaJenisSurat),
      wargaId: wargaId == null && nullToAbsent
          ? const Value.absent()
          : Value(wargaId),
      namaWargaSnapshot: Value(namaWargaSnapshot),
      nikWargaSnapshot: Value(nikWargaSnapshot),
      keperluan: Value(keperluan),
      tanggalTerbit: Value(tanggalTerbit),
      createdAt: Value(createdAt),
    );
  }

  factory LogSuratRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogSuratRow(
      id: serializer.fromJson<int>(json['id']),
      nomorSurat: serializer.fromJson<String>(json['nomorSurat']),
      noUrut: serializer.fromJson<int>(json['noUrut']),
      tahunBuku: serializer.fromJson<int>(json['tahunBuku']),
      templateId: serializer.fromJson<int?>(json['templateId']),
      namaJenisSurat: serializer.fromJson<String>(json['namaJenisSurat']),
      wargaId: serializer.fromJson<int?>(json['wargaId']),
      namaWargaSnapshot: serializer.fromJson<String>(json['namaWargaSnapshot']),
      nikWargaSnapshot: serializer.fromJson<String>(json['nikWargaSnapshot']),
      keperluan: serializer.fromJson<String>(json['keperluan']),
      tanggalTerbit: serializer.fromJson<String>(json['tanggalTerbit']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nomorSurat': serializer.toJson<String>(nomorSurat),
      'noUrut': serializer.toJson<int>(noUrut),
      'tahunBuku': serializer.toJson<int>(tahunBuku),
      'templateId': serializer.toJson<int?>(templateId),
      'namaJenisSurat': serializer.toJson<String>(namaJenisSurat),
      'wargaId': serializer.toJson<int?>(wargaId),
      'namaWargaSnapshot': serializer.toJson<String>(namaWargaSnapshot),
      'nikWargaSnapshot': serializer.toJson<String>(nikWargaSnapshot),
      'keperluan': serializer.toJson<String>(keperluan),
      'tanggalTerbit': serializer.toJson<String>(tanggalTerbit),
      'createdAt': serializer.toJson<String>(createdAt),
    };
  }

  LogSuratRow copyWith({
    int? id,
    String? nomorSurat,
    int? noUrut,
    int? tahunBuku,
    Value<int?> templateId = const Value.absent(),
    String? namaJenisSurat,
    Value<int?> wargaId = const Value.absent(),
    String? namaWargaSnapshot,
    String? nikWargaSnapshot,
    String? keperluan,
    String? tanggalTerbit,
    String? createdAt,
  }) => LogSuratRow(
    id: id ?? this.id,
    nomorSurat: nomorSurat ?? this.nomorSurat,
    noUrut: noUrut ?? this.noUrut,
    tahunBuku: tahunBuku ?? this.tahunBuku,
    templateId: templateId.present ? templateId.value : this.templateId,
    namaJenisSurat: namaJenisSurat ?? this.namaJenisSurat,
    wargaId: wargaId.present ? wargaId.value : this.wargaId,
    namaWargaSnapshot: namaWargaSnapshot ?? this.namaWargaSnapshot,
    nikWargaSnapshot: nikWargaSnapshot ?? this.nikWargaSnapshot,
    keperluan: keperluan ?? this.keperluan,
    tanggalTerbit: tanggalTerbit ?? this.tanggalTerbit,
    createdAt: createdAt ?? this.createdAt,
  );
  LogSuratRow copyWithCompanion(LogSuratTableCompanion data) {
    return LogSuratRow(
      id: data.id.present ? data.id.value : this.id,
      nomorSurat: data.nomorSurat.present
          ? data.nomorSurat.value
          : this.nomorSurat,
      noUrut: data.noUrut.present ? data.noUrut.value : this.noUrut,
      tahunBuku: data.tahunBuku.present ? data.tahunBuku.value : this.tahunBuku,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      namaJenisSurat: data.namaJenisSurat.present
          ? data.namaJenisSurat.value
          : this.namaJenisSurat,
      wargaId: data.wargaId.present ? data.wargaId.value : this.wargaId,
      namaWargaSnapshot: data.namaWargaSnapshot.present
          ? data.namaWargaSnapshot.value
          : this.namaWargaSnapshot,
      nikWargaSnapshot: data.nikWargaSnapshot.present
          ? data.nikWargaSnapshot.value
          : this.nikWargaSnapshot,
      keperluan: data.keperluan.present ? data.keperluan.value : this.keperluan,
      tanggalTerbit: data.tanggalTerbit.present
          ? data.tanggalTerbit.value
          : this.tanggalTerbit,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogSuratRow(')
          ..write('id: $id, ')
          ..write('nomorSurat: $nomorSurat, ')
          ..write('noUrut: $noUrut, ')
          ..write('tahunBuku: $tahunBuku, ')
          ..write('templateId: $templateId, ')
          ..write('namaJenisSurat: $namaJenisSurat, ')
          ..write('wargaId: $wargaId, ')
          ..write('namaWargaSnapshot: $namaWargaSnapshot, ')
          ..write('nikWargaSnapshot: $nikWargaSnapshot, ')
          ..write('keperluan: $keperluan, ')
          ..write('tanggalTerbit: $tanggalTerbit, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nomorSurat,
    noUrut,
    tahunBuku,
    templateId,
    namaJenisSurat,
    wargaId,
    namaWargaSnapshot,
    nikWargaSnapshot,
    keperluan,
    tanggalTerbit,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogSuratRow &&
          other.id == this.id &&
          other.nomorSurat == this.nomorSurat &&
          other.noUrut == this.noUrut &&
          other.tahunBuku == this.tahunBuku &&
          other.templateId == this.templateId &&
          other.namaJenisSurat == this.namaJenisSurat &&
          other.wargaId == this.wargaId &&
          other.namaWargaSnapshot == this.namaWargaSnapshot &&
          other.nikWargaSnapshot == this.nikWargaSnapshot &&
          other.keperluan == this.keperluan &&
          other.tanggalTerbit == this.tanggalTerbit &&
          other.createdAt == this.createdAt);
}

class LogSuratTableCompanion extends UpdateCompanion<LogSuratRow> {
  final Value<int> id;
  final Value<String> nomorSurat;
  final Value<int> noUrut;
  final Value<int> tahunBuku;
  final Value<int?> templateId;
  final Value<String> namaJenisSurat;
  final Value<int?> wargaId;
  final Value<String> namaWargaSnapshot;
  final Value<String> nikWargaSnapshot;
  final Value<String> keperluan;
  final Value<String> tanggalTerbit;
  final Value<String> createdAt;
  const LogSuratTableCompanion({
    this.id = const Value.absent(),
    this.nomorSurat = const Value.absent(),
    this.noUrut = const Value.absent(),
    this.tahunBuku = const Value.absent(),
    this.templateId = const Value.absent(),
    this.namaJenisSurat = const Value.absent(),
    this.wargaId = const Value.absent(),
    this.namaWargaSnapshot = const Value.absent(),
    this.nikWargaSnapshot = const Value.absent(),
    this.keperluan = const Value.absent(),
    this.tanggalTerbit = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LogSuratTableCompanion.insert({
    this.id = const Value.absent(),
    required String nomorSurat,
    required int noUrut,
    required int tahunBuku,
    this.templateId = const Value.absent(),
    required String namaJenisSurat,
    this.wargaId = const Value.absent(),
    required String namaWargaSnapshot,
    this.nikWargaSnapshot = const Value.absent(),
    this.keperluan = const Value.absent(),
    required String tanggalTerbit,
    this.createdAt = const Value.absent(),
  }) : nomorSurat = Value(nomorSurat),
       noUrut = Value(noUrut),
       tahunBuku = Value(tahunBuku),
       namaJenisSurat = Value(namaJenisSurat),
       namaWargaSnapshot = Value(namaWargaSnapshot),
       tanggalTerbit = Value(tanggalTerbit);
  static Insertable<LogSuratRow> custom({
    Expression<int>? id,
    Expression<String>? nomorSurat,
    Expression<int>? noUrut,
    Expression<int>? tahunBuku,
    Expression<int>? templateId,
    Expression<String>? namaJenisSurat,
    Expression<int>? wargaId,
    Expression<String>? namaWargaSnapshot,
    Expression<String>? nikWargaSnapshot,
    Expression<String>? keperluan,
    Expression<String>? tanggalTerbit,
    Expression<String>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nomorSurat != null) 'nomor_surat': nomorSurat,
      if (noUrut != null) 'no_urut': noUrut,
      if (tahunBuku != null) 'tahun_buku': tahunBuku,
      if (templateId != null) 'template_id': templateId,
      if (namaJenisSurat != null) 'nama_jenis_surat': namaJenisSurat,
      if (wargaId != null) 'warga_id': wargaId,
      if (namaWargaSnapshot != null) 'nama_warga_snapshot': namaWargaSnapshot,
      if (nikWargaSnapshot != null) 'nik_warga_snapshot': nikWargaSnapshot,
      if (keperluan != null) 'keperluan': keperluan,
      if (tanggalTerbit != null) 'tanggal_terbit': tanggalTerbit,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LogSuratTableCompanion copyWith({
    Value<int>? id,
    Value<String>? nomorSurat,
    Value<int>? noUrut,
    Value<int>? tahunBuku,
    Value<int?>? templateId,
    Value<String>? namaJenisSurat,
    Value<int?>? wargaId,
    Value<String>? namaWargaSnapshot,
    Value<String>? nikWargaSnapshot,
    Value<String>? keperluan,
    Value<String>? tanggalTerbit,
    Value<String>? createdAt,
  }) {
    return LogSuratTableCompanion(
      id: id ?? this.id,
      nomorSurat: nomorSurat ?? this.nomorSurat,
      noUrut: noUrut ?? this.noUrut,
      tahunBuku: tahunBuku ?? this.tahunBuku,
      templateId: templateId ?? this.templateId,
      namaJenisSurat: namaJenisSurat ?? this.namaJenisSurat,
      wargaId: wargaId ?? this.wargaId,
      namaWargaSnapshot: namaWargaSnapshot ?? this.namaWargaSnapshot,
      nikWargaSnapshot: nikWargaSnapshot ?? this.nikWargaSnapshot,
      keperluan: keperluan ?? this.keperluan,
      tanggalTerbit: tanggalTerbit ?? this.tanggalTerbit,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nomorSurat.present) {
      map['nomor_surat'] = Variable<String>(nomorSurat.value);
    }
    if (noUrut.present) {
      map['no_urut'] = Variable<int>(noUrut.value);
    }
    if (tahunBuku.present) {
      map['tahun_buku'] = Variable<int>(tahunBuku.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (namaJenisSurat.present) {
      map['nama_jenis_surat'] = Variable<String>(namaJenisSurat.value);
    }
    if (wargaId.present) {
      map['warga_id'] = Variable<int>(wargaId.value);
    }
    if (namaWargaSnapshot.present) {
      map['nama_warga_snapshot'] = Variable<String>(namaWargaSnapshot.value);
    }
    if (nikWargaSnapshot.present) {
      map['nik_warga_snapshot'] = Variable<String>(nikWargaSnapshot.value);
    }
    if (keperluan.present) {
      map['keperluan'] = Variable<String>(keperluan.value);
    }
    if (tanggalTerbit.present) {
      map['tanggal_terbit'] = Variable<String>(tanggalTerbit.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogSuratTableCompanion(')
          ..write('id: $id, ')
          ..write('nomorSurat: $nomorSurat, ')
          ..write('noUrut: $noUrut, ')
          ..write('tahunBuku: $tahunBuku, ')
          ..write('templateId: $templateId, ')
          ..write('namaJenisSurat: $namaJenisSurat, ')
          ..write('wargaId: $wargaId, ')
          ..write('namaWargaSnapshot: $namaWargaSnapshot, ')
          ..write('nikWargaSnapshot: $nikWargaSnapshot, ')
          ..write('keperluan: $keperluan, ')
          ..write('tanggalTerbit: $tanggalTerbit, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ObjekPbbTableTable extends ObjekPbbTable
    with TableInfo<$ObjekPbbTableTable, ObjekPbbRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObjekPbbTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nopMeta = const VerificationMeta('nop');
  @override
  late final GeneratedColumn<String> nop = GeneratedColumn<String>(
    'nop',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 18,
      maxTextLength: 18,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nibMeta = const VerificationMeta('nib');
  @override
  late final GeneratedColumn<String> nib = GeneratedColumn<String>(
    'nib',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _alamatObjekMeta = const VerificationMeta(
    'alamatObjek',
  );
  @override
  late final GeneratedColumn<String> alamatObjek = GeneratedColumn<String>(
    'alamat_objek',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rtMeta = const VerificationMeta('rt');
  @override
  late final GeneratedColumn<String> rt = GeneratedColumn<String>(
    'rt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rwMeta = const VerificationMeta('rw');
  @override
  late final GeneratedColumn<String> rw = GeneratedColumn<String>(
    'rw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _luasTanahMeta = const VerificationMeta(
    'luasTanah',
  );
  @override
  late final GeneratedColumn<double> luasTanah = GeneratedColumn<double>(
    'luas_tanah',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _luasBangunanMeta = const VerificationMeta(
    'luasBangunan',
  );
  @override
  late final GeneratedColumn<double> luasBangunan = GeneratedColumn<double>(
    'luas_bangunan',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _jenisTanahMeta = const VerificationMeta(
    'jenisTanah',
  );
  @override
  late final GeneratedColumn<String> jenisTanah = GeneratedColumn<String>(
    'jenis_tanah',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Pekarangan'),
  );
  static const VerificationMeta _pemilikWargaIdMeta = const VerificationMeta(
    'pemilikWargaId',
  );
  @override
  late final GeneratedColumn<int> pemilikWargaId = GeneratedColumn<int>(
    'pemilik_warga_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL REFERENCES warga(id) ON DELETE SET NULL',
  );
  static const VerificationMeta _namaPemilikMeta = const VerificationMeta(
    'namaPemilik',
  );
  @override
  late final GeneratedColumn<String> namaPemilik = GeneratedColumn<String>(
    'nama_pemilik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _alamatPemilikMeta = const VerificationMeta(
    'alamatPemilik',
  );
  @override
  late final GeneratedColumn<String> alamatPemilik = GeneratedColumn<String>(
    'alamat_pemilik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _penerimaWargaIdMeta = const VerificationMeta(
    'penerimaWargaId',
  );
  @override
  late final GeneratedColumn<int> penerimaWargaId = GeneratedColumn<int>(
    'penerima_warga_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NULL REFERENCES warga(id) ON DELETE SET NULL',
  );
  static const VerificationMeta _namaPenerimaMeta = const VerificationMeta(
    'namaPenerima',
  );
  @override
  late final GeneratedColumn<String> namaPenerima = GeneratedColumn<String>(
    'nama_penerima',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _alamatPenerimaMeta = const VerificationMeta(
    'alamatPenerima',
  );
  @override
  late final GeneratedColumn<String> alamatPenerima = GeneratedColumn<String>(
    'alamat_penerima',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noTeleponPenerimaMeta = const VerificationMeta(
    'noTeleponPenerima',
  );
  @override
  late final GeneratedColumn<String> noTeleponPenerima =
      GeneratedColumn<String>(
        'no_telepon_penerima',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _statusObjekMeta = const VerificationMeta(
    'statusObjek',
  );
  @override
  late final GeneratedColumn<String> statusObjek = GeneratedColumn<String>(
    'status_objek',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('aktif'),
  );
  static const VerificationMeta _indukNopMeta = const VerificationMeta(
    'indukNop',
  );
  @override
  late final GeneratedColumn<String> indukNop = GeneratedColumn<String>(
    'induk_nop',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nop,
    nib,
    alamatObjek,
    rt,
    rw,
    luasTanah,
    luasBangunan,
    jenisTanah,
    pemilikWargaId,
    namaPemilik,
    alamatPemilik,
    penerimaWargaId,
    namaPenerima,
    alamatPenerima,
    noTeleponPenerima,
    statusObjek,
    indukNop,
    catatan,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'objek_pbb';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObjekPbbRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nop')) {
      context.handle(
        _nopMeta,
        nop.isAcceptableOrUnknown(data['nop']!, _nopMeta),
      );
    } else if (isInserting) {
      context.missing(_nopMeta);
    }
    if (data.containsKey('nib')) {
      context.handle(
        _nibMeta,
        nib.isAcceptableOrUnknown(data['nib']!, _nibMeta),
      );
    }
    if (data.containsKey('alamat_objek')) {
      context.handle(
        _alamatObjekMeta,
        alamatObjek.isAcceptableOrUnknown(
          data['alamat_objek']!,
          _alamatObjekMeta,
        ),
      );
    }
    if (data.containsKey('rt')) {
      context.handle(_rtMeta, rt.isAcceptableOrUnknown(data['rt']!, _rtMeta));
    }
    if (data.containsKey('rw')) {
      context.handle(_rwMeta, rw.isAcceptableOrUnknown(data['rw']!, _rwMeta));
    }
    if (data.containsKey('luas_tanah')) {
      context.handle(
        _luasTanahMeta,
        luasTanah.isAcceptableOrUnknown(data['luas_tanah']!, _luasTanahMeta),
      );
    }
    if (data.containsKey('luas_bangunan')) {
      context.handle(
        _luasBangunanMeta,
        luasBangunan.isAcceptableOrUnknown(
          data['luas_bangunan']!,
          _luasBangunanMeta,
        ),
      );
    }
    if (data.containsKey('jenis_tanah')) {
      context.handle(
        _jenisTanahMeta,
        jenisTanah.isAcceptableOrUnknown(data['jenis_tanah']!, _jenisTanahMeta),
      );
    }
    if (data.containsKey('pemilik_warga_id')) {
      context.handle(
        _pemilikWargaIdMeta,
        pemilikWargaId.isAcceptableOrUnknown(
          data['pemilik_warga_id']!,
          _pemilikWargaIdMeta,
        ),
      );
    }
    if (data.containsKey('nama_pemilik')) {
      context.handle(
        _namaPemilikMeta,
        namaPemilik.isAcceptableOrUnknown(
          data['nama_pemilik']!,
          _namaPemilikMeta,
        ),
      );
    }
    if (data.containsKey('alamat_pemilik')) {
      context.handle(
        _alamatPemilikMeta,
        alamatPemilik.isAcceptableOrUnknown(
          data['alamat_pemilik']!,
          _alamatPemilikMeta,
        ),
      );
    }
    if (data.containsKey('penerima_warga_id')) {
      context.handle(
        _penerimaWargaIdMeta,
        penerimaWargaId.isAcceptableOrUnknown(
          data['penerima_warga_id']!,
          _penerimaWargaIdMeta,
        ),
      );
    }
    if (data.containsKey('nama_penerima')) {
      context.handle(
        _namaPenerimaMeta,
        namaPenerima.isAcceptableOrUnknown(
          data['nama_penerima']!,
          _namaPenerimaMeta,
        ),
      );
    }
    if (data.containsKey('alamat_penerima')) {
      context.handle(
        _alamatPenerimaMeta,
        alamatPenerima.isAcceptableOrUnknown(
          data['alamat_penerima']!,
          _alamatPenerimaMeta,
        ),
      );
    }
    if (data.containsKey('no_telepon_penerima')) {
      context.handle(
        _noTeleponPenerimaMeta,
        noTeleponPenerima.isAcceptableOrUnknown(
          data['no_telepon_penerima']!,
          _noTeleponPenerimaMeta,
        ),
      );
    }
    if (data.containsKey('status_objek')) {
      context.handle(
        _statusObjekMeta,
        statusObjek.isAcceptableOrUnknown(
          data['status_objek']!,
          _statusObjekMeta,
        ),
      );
    }
    if (data.containsKey('induk_nop')) {
      context.handle(
        _indukNopMeta,
        indukNop.isAcceptableOrUnknown(data['induk_nop']!, _indukNopMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObjekPbbRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObjekPbbRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nop'],
      )!,
      nib: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nib'],
      )!,
      alamatObjek: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat_objek'],
      )!,
      rt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rt'],
      )!,
      rw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rw'],
      )!,
      luasTanah: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}luas_tanah'],
      )!,
      luasBangunan: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}luas_bangunan'],
      )!,
      jenisTanah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jenis_tanah'],
      )!,
      pemilikWargaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pemilik_warga_id'],
      ),
      namaPemilik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_pemilik'],
      )!,
      alamatPemilik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat_pemilik'],
      )!,
      penerimaWargaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}penerima_warga_id'],
      ),
      namaPenerima: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_penerima'],
      )!,
      alamatPenerima: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat_penerima'],
      )!,
      noTeleponPenerima: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}no_telepon_penerima'],
      )!,
      statusObjek: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_objek'],
      )!,
      indukNop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}induk_nop'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ObjekPbbTableTable createAlias(String alias) {
    return $ObjekPbbTableTable(attachedDatabase, alias);
  }
}

class ObjekPbbRow extends DataClass implements Insertable<ObjekPbbRow> {
  final int id;
  final String nop;
  final String nib;
  final String alamatObjek;
  final String rt;
  final String rw;
  final double luasTanah;
  final double luasBangunan;
  final String jenisTanah;
  final int? pemilikWargaId;
  final String namaPemilik;
  final String alamatPemilik;
  final int? penerimaWargaId;
  final String namaPenerima;
  final String alamatPenerima;
  final String noTeleponPenerima;
  final String statusObjek;
  final String? indukNop;
  final String catatan;
  final String createdAt;
  final String updatedAt;
  const ObjekPbbRow({
    required this.id,
    required this.nop,
    required this.nib,
    required this.alamatObjek,
    required this.rt,
    required this.rw,
    required this.luasTanah,
    required this.luasBangunan,
    required this.jenisTanah,
    this.pemilikWargaId,
    required this.namaPemilik,
    required this.alamatPemilik,
    this.penerimaWargaId,
    required this.namaPenerima,
    required this.alamatPenerima,
    required this.noTeleponPenerima,
    required this.statusObjek,
    this.indukNop,
    required this.catatan,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nop'] = Variable<String>(nop);
    map['nib'] = Variable<String>(nib);
    map['alamat_objek'] = Variable<String>(alamatObjek);
    map['rt'] = Variable<String>(rt);
    map['rw'] = Variable<String>(rw);
    map['luas_tanah'] = Variable<double>(luasTanah);
    map['luas_bangunan'] = Variable<double>(luasBangunan);
    map['jenis_tanah'] = Variable<String>(jenisTanah);
    if (!nullToAbsent || pemilikWargaId != null) {
      map['pemilik_warga_id'] = Variable<int>(pemilikWargaId);
    }
    map['nama_pemilik'] = Variable<String>(namaPemilik);
    map['alamat_pemilik'] = Variable<String>(alamatPemilik);
    if (!nullToAbsent || penerimaWargaId != null) {
      map['penerima_warga_id'] = Variable<int>(penerimaWargaId);
    }
    map['nama_penerima'] = Variable<String>(namaPenerima);
    map['alamat_penerima'] = Variable<String>(alamatPenerima);
    map['no_telepon_penerima'] = Variable<String>(noTeleponPenerima);
    map['status_objek'] = Variable<String>(statusObjek);
    if (!nullToAbsent || indukNop != null) {
      map['induk_nop'] = Variable<String>(indukNop);
    }
    map['catatan'] = Variable<String>(catatan);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  ObjekPbbTableCompanion toCompanion(bool nullToAbsent) {
    return ObjekPbbTableCompanion(
      id: Value(id),
      nop: Value(nop),
      nib: Value(nib),
      alamatObjek: Value(alamatObjek),
      rt: Value(rt),
      rw: Value(rw),
      luasTanah: Value(luasTanah),
      luasBangunan: Value(luasBangunan),
      jenisTanah: Value(jenisTanah),
      pemilikWargaId: pemilikWargaId == null && nullToAbsent
          ? const Value.absent()
          : Value(pemilikWargaId),
      namaPemilik: Value(namaPemilik),
      alamatPemilik: Value(alamatPemilik),
      penerimaWargaId: penerimaWargaId == null && nullToAbsent
          ? const Value.absent()
          : Value(penerimaWargaId),
      namaPenerima: Value(namaPenerima),
      alamatPenerima: Value(alamatPenerima),
      noTeleponPenerima: Value(noTeleponPenerima),
      statusObjek: Value(statusObjek),
      indukNop: indukNop == null && nullToAbsent
          ? const Value.absent()
          : Value(indukNop),
      catatan: Value(catatan),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ObjekPbbRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObjekPbbRow(
      id: serializer.fromJson<int>(json['id']),
      nop: serializer.fromJson<String>(json['nop']),
      nib: serializer.fromJson<String>(json['nib']),
      alamatObjek: serializer.fromJson<String>(json['alamatObjek']),
      rt: serializer.fromJson<String>(json['rt']),
      rw: serializer.fromJson<String>(json['rw']),
      luasTanah: serializer.fromJson<double>(json['luasTanah']),
      luasBangunan: serializer.fromJson<double>(json['luasBangunan']),
      jenisTanah: serializer.fromJson<String>(json['jenisTanah']),
      pemilikWargaId: serializer.fromJson<int?>(json['pemilikWargaId']),
      namaPemilik: serializer.fromJson<String>(json['namaPemilik']),
      alamatPemilik: serializer.fromJson<String>(json['alamatPemilik']),
      penerimaWargaId: serializer.fromJson<int?>(json['penerimaWargaId']),
      namaPenerima: serializer.fromJson<String>(json['namaPenerima']),
      alamatPenerima: serializer.fromJson<String>(json['alamatPenerima']),
      noTeleponPenerima: serializer.fromJson<String>(json['noTeleponPenerima']),
      statusObjek: serializer.fromJson<String>(json['statusObjek']),
      indukNop: serializer.fromJson<String?>(json['indukNop']),
      catatan: serializer.fromJson<String>(json['catatan']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nop': serializer.toJson<String>(nop),
      'nib': serializer.toJson<String>(nib),
      'alamatObjek': serializer.toJson<String>(alamatObjek),
      'rt': serializer.toJson<String>(rt),
      'rw': serializer.toJson<String>(rw),
      'luasTanah': serializer.toJson<double>(luasTanah),
      'luasBangunan': serializer.toJson<double>(luasBangunan),
      'jenisTanah': serializer.toJson<String>(jenisTanah),
      'pemilikWargaId': serializer.toJson<int?>(pemilikWargaId),
      'namaPemilik': serializer.toJson<String>(namaPemilik),
      'alamatPemilik': serializer.toJson<String>(alamatPemilik),
      'penerimaWargaId': serializer.toJson<int?>(penerimaWargaId),
      'namaPenerima': serializer.toJson<String>(namaPenerima),
      'alamatPenerima': serializer.toJson<String>(alamatPenerima),
      'noTeleponPenerima': serializer.toJson<String>(noTeleponPenerima),
      'statusObjek': serializer.toJson<String>(statusObjek),
      'indukNop': serializer.toJson<String?>(indukNop),
      'catatan': serializer.toJson<String>(catatan),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  ObjekPbbRow copyWith({
    int? id,
    String? nop,
    String? nib,
    String? alamatObjek,
    String? rt,
    String? rw,
    double? luasTanah,
    double? luasBangunan,
    String? jenisTanah,
    Value<int?> pemilikWargaId = const Value.absent(),
    String? namaPemilik,
    String? alamatPemilik,
    Value<int?> penerimaWargaId = const Value.absent(),
    String? namaPenerima,
    String? alamatPenerima,
    String? noTeleponPenerima,
    String? statusObjek,
    Value<String?> indukNop = const Value.absent(),
    String? catatan,
    String? createdAt,
    String? updatedAt,
  }) => ObjekPbbRow(
    id: id ?? this.id,
    nop: nop ?? this.nop,
    nib: nib ?? this.nib,
    alamatObjek: alamatObjek ?? this.alamatObjek,
    rt: rt ?? this.rt,
    rw: rw ?? this.rw,
    luasTanah: luasTanah ?? this.luasTanah,
    luasBangunan: luasBangunan ?? this.luasBangunan,
    jenisTanah: jenisTanah ?? this.jenisTanah,
    pemilikWargaId: pemilikWargaId.present
        ? pemilikWargaId.value
        : this.pemilikWargaId,
    namaPemilik: namaPemilik ?? this.namaPemilik,
    alamatPemilik: alamatPemilik ?? this.alamatPemilik,
    penerimaWargaId: penerimaWargaId.present
        ? penerimaWargaId.value
        : this.penerimaWargaId,
    namaPenerima: namaPenerima ?? this.namaPenerima,
    alamatPenerima: alamatPenerima ?? this.alamatPenerima,
    noTeleponPenerima: noTeleponPenerima ?? this.noTeleponPenerima,
    statusObjek: statusObjek ?? this.statusObjek,
    indukNop: indukNop.present ? indukNop.value : this.indukNop,
    catatan: catatan ?? this.catatan,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ObjekPbbRow copyWithCompanion(ObjekPbbTableCompanion data) {
    return ObjekPbbRow(
      id: data.id.present ? data.id.value : this.id,
      nop: data.nop.present ? data.nop.value : this.nop,
      nib: data.nib.present ? data.nib.value : this.nib,
      alamatObjek: data.alamatObjek.present
          ? data.alamatObjek.value
          : this.alamatObjek,
      rt: data.rt.present ? data.rt.value : this.rt,
      rw: data.rw.present ? data.rw.value : this.rw,
      luasTanah: data.luasTanah.present ? data.luasTanah.value : this.luasTanah,
      luasBangunan: data.luasBangunan.present
          ? data.luasBangunan.value
          : this.luasBangunan,
      jenisTanah: data.jenisTanah.present
          ? data.jenisTanah.value
          : this.jenisTanah,
      pemilikWargaId: data.pemilikWargaId.present
          ? data.pemilikWargaId.value
          : this.pemilikWargaId,
      namaPemilik: data.namaPemilik.present
          ? data.namaPemilik.value
          : this.namaPemilik,
      alamatPemilik: data.alamatPemilik.present
          ? data.alamatPemilik.value
          : this.alamatPemilik,
      penerimaWargaId: data.penerimaWargaId.present
          ? data.penerimaWargaId.value
          : this.penerimaWargaId,
      namaPenerima: data.namaPenerima.present
          ? data.namaPenerima.value
          : this.namaPenerima,
      alamatPenerima: data.alamatPenerima.present
          ? data.alamatPenerima.value
          : this.alamatPenerima,
      noTeleponPenerima: data.noTeleponPenerima.present
          ? data.noTeleponPenerima.value
          : this.noTeleponPenerima,
      statusObjek: data.statusObjek.present
          ? data.statusObjek.value
          : this.statusObjek,
      indukNop: data.indukNop.present ? data.indukNop.value : this.indukNop,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObjekPbbRow(')
          ..write('id: $id, ')
          ..write('nop: $nop, ')
          ..write('nib: $nib, ')
          ..write('alamatObjek: $alamatObjek, ')
          ..write('rt: $rt, ')
          ..write('rw: $rw, ')
          ..write('luasTanah: $luasTanah, ')
          ..write('luasBangunan: $luasBangunan, ')
          ..write('jenisTanah: $jenisTanah, ')
          ..write('pemilikWargaId: $pemilikWargaId, ')
          ..write('namaPemilik: $namaPemilik, ')
          ..write('alamatPemilik: $alamatPemilik, ')
          ..write('penerimaWargaId: $penerimaWargaId, ')
          ..write('namaPenerima: $namaPenerima, ')
          ..write('alamatPenerima: $alamatPenerima, ')
          ..write('noTeleponPenerima: $noTeleponPenerima, ')
          ..write('statusObjek: $statusObjek, ')
          ..write('indukNop: $indukNop, ')
          ..write('catatan: $catatan, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    nop,
    nib,
    alamatObjek,
    rt,
    rw,
    luasTanah,
    luasBangunan,
    jenisTanah,
    pemilikWargaId,
    namaPemilik,
    alamatPemilik,
    penerimaWargaId,
    namaPenerima,
    alamatPenerima,
    noTeleponPenerima,
    statusObjek,
    indukNop,
    catatan,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObjekPbbRow &&
          other.id == this.id &&
          other.nop == this.nop &&
          other.nib == this.nib &&
          other.alamatObjek == this.alamatObjek &&
          other.rt == this.rt &&
          other.rw == this.rw &&
          other.luasTanah == this.luasTanah &&
          other.luasBangunan == this.luasBangunan &&
          other.jenisTanah == this.jenisTanah &&
          other.pemilikWargaId == this.pemilikWargaId &&
          other.namaPemilik == this.namaPemilik &&
          other.alamatPemilik == this.alamatPemilik &&
          other.penerimaWargaId == this.penerimaWargaId &&
          other.namaPenerima == this.namaPenerima &&
          other.alamatPenerima == this.alamatPenerima &&
          other.noTeleponPenerima == this.noTeleponPenerima &&
          other.statusObjek == this.statusObjek &&
          other.indukNop == this.indukNop &&
          other.catatan == this.catatan &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ObjekPbbTableCompanion extends UpdateCompanion<ObjekPbbRow> {
  final Value<int> id;
  final Value<String> nop;
  final Value<String> nib;
  final Value<String> alamatObjek;
  final Value<String> rt;
  final Value<String> rw;
  final Value<double> luasTanah;
  final Value<double> luasBangunan;
  final Value<String> jenisTanah;
  final Value<int?> pemilikWargaId;
  final Value<String> namaPemilik;
  final Value<String> alamatPemilik;
  final Value<int?> penerimaWargaId;
  final Value<String> namaPenerima;
  final Value<String> alamatPenerima;
  final Value<String> noTeleponPenerima;
  final Value<String> statusObjek;
  final Value<String?> indukNop;
  final Value<String> catatan;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const ObjekPbbTableCompanion({
    this.id = const Value.absent(),
    this.nop = const Value.absent(),
    this.nib = const Value.absent(),
    this.alamatObjek = const Value.absent(),
    this.rt = const Value.absent(),
    this.rw = const Value.absent(),
    this.luasTanah = const Value.absent(),
    this.luasBangunan = const Value.absent(),
    this.jenisTanah = const Value.absent(),
    this.pemilikWargaId = const Value.absent(),
    this.namaPemilik = const Value.absent(),
    this.alamatPemilik = const Value.absent(),
    this.penerimaWargaId = const Value.absent(),
    this.namaPenerima = const Value.absent(),
    this.alamatPenerima = const Value.absent(),
    this.noTeleponPenerima = const Value.absent(),
    this.statusObjek = const Value.absent(),
    this.indukNop = const Value.absent(),
    this.catatan = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ObjekPbbTableCompanion.insert({
    this.id = const Value.absent(),
    required String nop,
    this.nib = const Value.absent(),
    this.alamatObjek = const Value.absent(),
    this.rt = const Value.absent(),
    this.rw = const Value.absent(),
    this.luasTanah = const Value.absent(),
    this.luasBangunan = const Value.absent(),
    this.jenisTanah = const Value.absent(),
    this.pemilikWargaId = const Value.absent(),
    this.namaPemilik = const Value.absent(),
    this.alamatPemilik = const Value.absent(),
    this.penerimaWargaId = const Value.absent(),
    this.namaPenerima = const Value.absent(),
    this.alamatPenerima = const Value.absent(),
    this.noTeleponPenerima = const Value.absent(),
    this.statusObjek = const Value.absent(),
    this.indukNop = const Value.absent(),
    this.catatan = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : nop = Value(nop);
  static Insertable<ObjekPbbRow> custom({
    Expression<int>? id,
    Expression<String>? nop,
    Expression<String>? nib,
    Expression<String>? alamatObjek,
    Expression<String>? rt,
    Expression<String>? rw,
    Expression<double>? luasTanah,
    Expression<double>? luasBangunan,
    Expression<String>? jenisTanah,
    Expression<int>? pemilikWargaId,
    Expression<String>? namaPemilik,
    Expression<String>? alamatPemilik,
    Expression<int>? penerimaWargaId,
    Expression<String>? namaPenerima,
    Expression<String>? alamatPenerima,
    Expression<String>? noTeleponPenerima,
    Expression<String>? statusObjek,
    Expression<String>? indukNop,
    Expression<String>? catatan,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nop != null) 'nop': nop,
      if (nib != null) 'nib': nib,
      if (alamatObjek != null) 'alamat_objek': alamatObjek,
      if (rt != null) 'rt': rt,
      if (rw != null) 'rw': rw,
      if (luasTanah != null) 'luas_tanah': luasTanah,
      if (luasBangunan != null) 'luas_bangunan': luasBangunan,
      if (jenisTanah != null) 'jenis_tanah': jenisTanah,
      if (pemilikWargaId != null) 'pemilik_warga_id': pemilikWargaId,
      if (namaPemilik != null) 'nama_pemilik': namaPemilik,
      if (alamatPemilik != null) 'alamat_pemilik': alamatPemilik,
      if (penerimaWargaId != null) 'penerima_warga_id': penerimaWargaId,
      if (namaPenerima != null) 'nama_penerima': namaPenerima,
      if (alamatPenerima != null) 'alamat_penerima': alamatPenerima,
      if (noTeleponPenerima != null) 'no_telepon_penerima': noTeleponPenerima,
      if (statusObjek != null) 'status_objek': statusObjek,
      if (indukNop != null) 'induk_nop': indukNop,
      if (catatan != null) 'catatan': catatan,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ObjekPbbTableCompanion copyWith({
    Value<int>? id,
    Value<String>? nop,
    Value<String>? nib,
    Value<String>? alamatObjek,
    Value<String>? rt,
    Value<String>? rw,
    Value<double>? luasTanah,
    Value<double>? luasBangunan,
    Value<String>? jenisTanah,
    Value<int?>? pemilikWargaId,
    Value<String>? namaPemilik,
    Value<String>? alamatPemilik,
    Value<int?>? penerimaWargaId,
    Value<String>? namaPenerima,
    Value<String>? alamatPenerima,
    Value<String>? noTeleponPenerima,
    Value<String>? statusObjek,
    Value<String?>? indukNop,
    Value<String>? catatan,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return ObjekPbbTableCompanion(
      id: id ?? this.id,
      nop: nop ?? this.nop,
      nib: nib ?? this.nib,
      alamatObjek: alamatObjek ?? this.alamatObjek,
      rt: rt ?? this.rt,
      rw: rw ?? this.rw,
      luasTanah: luasTanah ?? this.luasTanah,
      luasBangunan: luasBangunan ?? this.luasBangunan,
      jenisTanah: jenisTanah ?? this.jenisTanah,
      pemilikWargaId: pemilikWargaId ?? this.pemilikWargaId,
      namaPemilik: namaPemilik ?? this.namaPemilik,
      alamatPemilik: alamatPemilik ?? this.alamatPemilik,
      penerimaWargaId: penerimaWargaId ?? this.penerimaWargaId,
      namaPenerima: namaPenerima ?? this.namaPenerima,
      alamatPenerima: alamatPenerima ?? this.alamatPenerima,
      noTeleponPenerima: noTeleponPenerima ?? this.noTeleponPenerima,
      statusObjek: statusObjek ?? this.statusObjek,
      indukNop: indukNop ?? this.indukNop,
      catatan: catatan ?? this.catatan,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nop.present) {
      map['nop'] = Variable<String>(nop.value);
    }
    if (nib.present) {
      map['nib'] = Variable<String>(nib.value);
    }
    if (alamatObjek.present) {
      map['alamat_objek'] = Variable<String>(alamatObjek.value);
    }
    if (rt.present) {
      map['rt'] = Variable<String>(rt.value);
    }
    if (rw.present) {
      map['rw'] = Variable<String>(rw.value);
    }
    if (luasTanah.present) {
      map['luas_tanah'] = Variable<double>(luasTanah.value);
    }
    if (luasBangunan.present) {
      map['luas_bangunan'] = Variable<double>(luasBangunan.value);
    }
    if (jenisTanah.present) {
      map['jenis_tanah'] = Variable<String>(jenisTanah.value);
    }
    if (pemilikWargaId.present) {
      map['pemilik_warga_id'] = Variable<int>(pemilikWargaId.value);
    }
    if (namaPemilik.present) {
      map['nama_pemilik'] = Variable<String>(namaPemilik.value);
    }
    if (alamatPemilik.present) {
      map['alamat_pemilik'] = Variable<String>(alamatPemilik.value);
    }
    if (penerimaWargaId.present) {
      map['penerima_warga_id'] = Variable<int>(penerimaWargaId.value);
    }
    if (namaPenerima.present) {
      map['nama_penerima'] = Variable<String>(namaPenerima.value);
    }
    if (alamatPenerima.present) {
      map['alamat_penerima'] = Variable<String>(alamatPenerima.value);
    }
    if (noTeleponPenerima.present) {
      map['no_telepon_penerima'] = Variable<String>(noTeleponPenerima.value);
    }
    if (statusObjek.present) {
      map['status_objek'] = Variable<String>(statusObjek.value);
    }
    if (indukNop.present) {
      map['induk_nop'] = Variable<String>(indukNop.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObjekPbbTableCompanion(')
          ..write('id: $id, ')
          ..write('nop: $nop, ')
          ..write('nib: $nib, ')
          ..write('alamatObjek: $alamatObjek, ')
          ..write('rt: $rt, ')
          ..write('rw: $rw, ')
          ..write('luasTanah: $luasTanah, ')
          ..write('luasBangunan: $luasBangunan, ')
          ..write('jenisTanah: $jenisTanah, ')
          ..write('pemilikWargaId: $pemilikWargaId, ')
          ..write('namaPemilik: $namaPemilik, ')
          ..write('alamatPemilik: $alamatPemilik, ')
          ..write('penerimaWargaId: $penerimaWargaId, ')
          ..write('namaPenerima: $namaPenerima, ')
          ..write('alamatPenerima: $alamatPenerima, ')
          ..write('noTeleponPenerima: $noTeleponPenerima, ')
          ..write('statusObjek: $statusObjek, ')
          ..write('indukNop: $indukNop, ')
          ..write('catatan: $catatan, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SpptTahunanTableTable extends SpptTahunanTable
    with TableInfo<$SpptTahunanTableTable, SpptTahunanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpptTahunanTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _objekIdMeta = const VerificationMeta(
    'objekId',
  );
  @override
  late final GeneratedColumn<int> objekId = GeneratedColumn<int>(
    'objek_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES objek_pbb(id) ON DELETE CASCADE',
  );
  static const VerificationMeta _tahunPajakMeta = const VerificationMeta(
    'tahunPajak',
  );
  @override
  late final GeneratedColumn<int> tahunPajak = GeneratedColumn<int>(
    'tahun_pajak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusDistribusiMeta = const VerificationMeta(
    'statusDistribusi',
  );
  @override
  late final GeneratedColumn<String> statusDistribusi = GeneratedColumn<String>(
    'status_distribusi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('belum'),
  );
  static const VerificationMeta _tanggalDibagikanMeta = const VerificationMeta(
    'tanggalDibagikan',
  );
  @override
  late final GeneratedColumn<String> tanggalDibagikan = GeneratedColumn<String>(
    'tanggal_dibagikan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diterimaOlehMeta = const VerificationMeta(
    'diterimaOleh',
  );
  @override
  late final GeneratedColumn<String> diterimaOleh = GeneratedColumn<String>(
    'diterima_oleh',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const CustomExpression<String>('CURRENT_TIMESTAMP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    objekId,
    tahunPajak,
    statusDistribusi,
    tanggalDibagikan,
    diterimaOleh,
    keterangan,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sppt_tahunan';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpptTahunanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('objek_id')) {
      context.handle(
        _objekIdMeta,
        objekId.isAcceptableOrUnknown(data['objek_id']!, _objekIdMeta),
      );
    } else if (isInserting) {
      context.missing(_objekIdMeta);
    }
    if (data.containsKey('tahun_pajak')) {
      context.handle(
        _tahunPajakMeta,
        tahunPajak.isAcceptableOrUnknown(data['tahun_pajak']!, _tahunPajakMeta),
      );
    } else if (isInserting) {
      context.missing(_tahunPajakMeta);
    }
    if (data.containsKey('status_distribusi')) {
      context.handle(
        _statusDistribusiMeta,
        statusDistribusi.isAcceptableOrUnknown(
          data['status_distribusi']!,
          _statusDistribusiMeta,
        ),
      );
    }
    if (data.containsKey('tanggal_dibagikan')) {
      context.handle(
        _tanggalDibagikanMeta,
        tanggalDibagikan.isAcceptableOrUnknown(
          data['tanggal_dibagikan']!,
          _tanggalDibagikanMeta,
        ),
      );
    }
    if (data.containsKey('diterima_oleh')) {
      context.handle(
        _diterimaOlehMeta,
        diterimaOleh.isAcceptableOrUnknown(
          data['diterima_oleh']!,
          _diterimaOlehMeta,
        ),
      );
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpptTahunanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpptTahunanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      objekId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}objek_id'],
      )!,
      tahunPajak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tahun_pajak'],
      )!,
      statusDistribusi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_distribusi'],
      )!,
      tanggalDibagikan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tanggal_dibagikan'],
      ),
      diterimaOleh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diterima_oleh'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SpptTahunanTableTable createAlias(String alias) {
    return $SpptTahunanTableTable(attachedDatabase, alias);
  }
}

class SpptTahunanRow extends DataClass implements Insertable<SpptTahunanRow> {
  final int id;
  final int objekId;
  final int tahunPajak;
  final String statusDistribusi;
  final String? tanggalDibagikan;
  final String diterimaOleh;
  final String keterangan;
  final String updatedAt;
  const SpptTahunanRow({
    required this.id,
    required this.objekId,
    required this.tahunPajak,
    required this.statusDistribusi,
    this.tanggalDibagikan,
    required this.diterimaOleh,
    required this.keterangan,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['objek_id'] = Variable<int>(objekId);
    map['tahun_pajak'] = Variable<int>(tahunPajak);
    map['status_distribusi'] = Variable<String>(statusDistribusi);
    if (!nullToAbsent || tanggalDibagikan != null) {
      map['tanggal_dibagikan'] = Variable<String>(tanggalDibagikan);
    }
    map['diterima_oleh'] = Variable<String>(diterimaOleh);
    map['keterangan'] = Variable<String>(keterangan);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  SpptTahunanTableCompanion toCompanion(bool nullToAbsent) {
    return SpptTahunanTableCompanion(
      id: Value(id),
      objekId: Value(objekId),
      tahunPajak: Value(tahunPajak),
      statusDistribusi: Value(statusDistribusi),
      tanggalDibagikan: tanggalDibagikan == null && nullToAbsent
          ? const Value.absent()
          : Value(tanggalDibagikan),
      diterimaOleh: Value(diterimaOleh),
      keterangan: Value(keterangan),
      updatedAt: Value(updatedAt),
    );
  }

  factory SpptTahunanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpptTahunanRow(
      id: serializer.fromJson<int>(json['id']),
      objekId: serializer.fromJson<int>(json['objekId']),
      tahunPajak: serializer.fromJson<int>(json['tahunPajak']),
      statusDistribusi: serializer.fromJson<String>(json['statusDistribusi']),
      tanggalDibagikan: serializer.fromJson<String?>(json['tanggalDibagikan']),
      diterimaOleh: serializer.fromJson<String>(json['diterimaOleh']),
      keterangan: serializer.fromJson<String>(json['keterangan']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'objekId': serializer.toJson<int>(objekId),
      'tahunPajak': serializer.toJson<int>(tahunPajak),
      'statusDistribusi': serializer.toJson<String>(statusDistribusi),
      'tanggalDibagikan': serializer.toJson<String?>(tanggalDibagikan),
      'diterimaOleh': serializer.toJson<String>(diterimaOleh),
      'keterangan': serializer.toJson<String>(keterangan),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  SpptTahunanRow copyWith({
    int? id,
    int? objekId,
    int? tahunPajak,
    String? statusDistribusi,
    Value<String?> tanggalDibagikan = const Value.absent(),
    String? diterimaOleh,
    String? keterangan,
    String? updatedAt,
  }) => SpptTahunanRow(
    id: id ?? this.id,
    objekId: objekId ?? this.objekId,
    tahunPajak: tahunPajak ?? this.tahunPajak,
    statusDistribusi: statusDistribusi ?? this.statusDistribusi,
    tanggalDibagikan: tanggalDibagikan.present
        ? tanggalDibagikan.value
        : this.tanggalDibagikan,
    diterimaOleh: diterimaOleh ?? this.diterimaOleh,
    keterangan: keterangan ?? this.keterangan,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SpptTahunanRow copyWithCompanion(SpptTahunanTableCompanion data) {
    return SpptTahunanRow(
      id: data.id.present ? data.id.value : this.id,
      objekId: data.objekId.present ? data.objekId.value : this.objekId,
      tahunPajak: data.tahunPajak.present
          ? data.tahunPajak.value
          : this.tahunPajak,
      statusDistribusi: data.statusDistribusi.present
          ? data.statusDistribusi.value
          : this.statusDistribusi,
      tanggalDibagikan: data.tanggalDibagikan.present
          ? data.tanggalDibagikan.value
          : this.tanggalDibagikan,
      diterimaOleh: data.diterimaOleh.present
          ? data.diterimaOleh.value
          : this.diterimaOleh,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpptTahunanRow(')
          ..write('id: $id, ')
          ..write('objekId: $objekId, ')
          ..write('tahunPajak: $tahunPajak, ')
          ..write('statusDistribusi: $statusDistribusi, ')
          ..write('tanggalDibagikan: $tanggalDibagikan, ')
          ..write('diterimaOleh: $diterimaOleh, ')
          ..write('keterangan: $keterangan, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    objekId,
    tahunPajak,
    statusDistribusi,
    tanggalDibagikan,
    diterimaOleh,
    keterangan,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpptTahunanRow &&
          other.id == this.id &&
          other.objekId == this.objekId &&
          other.tahunPajak == this.tahunPajak &&
          other.statusDistribusi == this.statusDistribusi &&
          other.tanggalDibagikan == this.tanggalDibagikan &&
          other.diterimaOleh == this.diterimaOleh &&
          other.keterangan == this.keterangan &&
          other.updatedAt == this.updatedAt);
}

class SpptTahunanTableCompanion extends UpdateCompanion<SpptTahunanRow> {
  final Value<int> id;
  final Value<int> objekId;
  final Value<int> tahunPajak;
  final Value<String> statusDistribusi;
  final Value<String?> tanggalDibagikan;
  final Value<String> diterimaOleh;
  final Value<String> keterangan;
  final Value<String> updatedAt;
  const SpptTahunanTableCompanion({
    this.id = const Value.absent(),
    this.objekId = const Value.absent(),
    this.tahunPajak = const Value.absent(),
    this.statusDistribusi = const Value.absent(),
    this.tanggalDibagikan = const Value.absent(),
    this.diterimaOleh = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SpptTahunanTableCompanion.insert({
    this.id = const Value.absent(),
    required int objekId,
    required int tahunPajak,
    this.statusDistribusi = const Value.absent(),
    this.tanggalDibagikan = const Value.absent(),
    this.diterimaOleh = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : objekId = Value(objekId),
       tahunPajak = Value(tahunPajak);
  static Insertable<SpptTahunanRow> custom({
    Expression<int>? id,
    Expression<int>? objekId,
    Expression<int>? tahunPajak,
    Expression<String>? statusDistribusi,
    Expression<String>? tanggalDibagikan,
    Expression<String>? diterimaOleh,
    Expression<String>? keterangan,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (objekId != null) 'objek_id': objekId,
      if (tahunPajak != null) 'tahun_pajak': tahunPajak,
      if (statusDistribusi != null) 'status_distribusi': statusDistribusi,
      if (tanggalDibagikan != null) 'tanggal_dibagikan': tanggalDibagikan,
      if (diterimaOleh != null) 'diterima_oleh': diterimaOleh,
      if (keterangan != null) 'keterangan': keterangan,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SpptTahunanTableCompanion copyWith({
    Value<int>? id,
    Value<int>? objekId,
    Value<int>? tahunPajak,
    Value<String>? statusDistribusi,
    Value<String?>? tanggalDibagikan,
    Value<String>? diterimaOleh,
    Value<String>? keterangan,
    Value<String>? updatedAt,
  }) {
    return SpptTahunanTableCompanion(
      id: id ?? this.id,
      objekId: objekId ?? this.objekId,
      tahunPajak: tahunPajak ?? this.tahunPajak,
      statusDistribusi: statusDistribusi ?? this.statusDistribusi,
      tanggalDibagikan: tanggalDibagikan ?? this.tanggalDibagikan,
      diterimaOleh: diterimaOleh ?? this.diterimaOleh,
      keterangan: keterangan ?? this.keterangan,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (objekId.present) {
      map['objek_id'] = Variable<int>(objekId.value);
    }
    if (tahunPajak.present) {
      map['tahun_pajak'] = Variable<int>(tahunPajak.value);
    }
    if (statusDistribusi.present) {
      map['status_distribusi'] = Variable<String>(statusDistribusi.value);
    }
    if (tanggalDibagikan.present) {
      map['tanggal_dibagikan'] = Variable<String>(tanggalDibagikan.value);
    }
    if (diterimaOleh.present) {
      map['diterima_oleh'] = Variable<String>(diterimaOleh.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpptTahunanTableCompanion(')
          ..write('id: $id, ')
          ..write('objekId: $objekId, ')
          ..write('tahunPajak: $tahunPajak, ')
          ..write('statusDistribusi: $statusDistribusi, ')
          ..write('tanggalDibagikan: $tanggalDibagikan, ')
          ..write('diterimaOleh: $diterimaOleh, ')
          ..write('keterangan: $keterangan, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $KartuKeluargaTableTable kartuKeluargaTable =
      $KartuKeluargaTableTable(this);
  late final $WargaTableTable wargaTable = $WargaTableTable(this);
  late final $LogMutasiTableTable logMutasiTable = $LogMutasiTableTable(this);
  late final $TagsTableTable tagsTable = $TagsTableTable(this);
  late final $WargaTagsTableTable wargaTagsTable = $WargaTagsTableTable(this);
  late final $KkTagsTableTable kkTagsTable = $KkTagsTableTable(this);
  late final $DocxTemplatesTableTable docxTemplatesTable =
      $DocxTemplatesTableTable(this);
  late final $LogSuratTableTable logSuratTable = $LogSuratTableTable(this);
  late final $ObjekPbbTableTable objekPbbTable = $ObjekPbbTableTable(this);
  late final $SpptTahunanTableTable spptTahunanTable = $SpptTahunanTableTable(
    this,
  );
  late final WargaDao wargaDao = WargaDao(this as AppDatabase);
  late final KkDao kkDao = KkDao(this as AppDatabase);
  late final MutasiDao mutasiDao = MutasiDao(this as AppDatabase);
  late final TagDao tagDao = TagDao(this as AppDatabase);
  late final StatistikDao statistikDao = StatistikDao(this as AppDatabase);
  late final SuratDao suratDao = SuratDao(this as AppDatabase);
  late final PbbDao pbbDao = PbbDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    kartuKeluargaTable,
    wargaTable,
    logMutasiTable,
    tagsTable,
    wargaTagsTable,
    kkTagsTable,
    docxTemplatesTable,
    logSuratTable,
    objekPbbTable,
    spptTahunanTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kartu_keluarga',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('warga', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kartu_keluarga',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('warga', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'warga',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('log_mutasi', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'warga',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('warga_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('warga_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kartu_keluarga',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('kk_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kartu_keluarga',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('kk_tags', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'tags',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('kk_tags', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'docx_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('log_surat', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'warga',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('log_surat', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'warga',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('objek_pbb', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'warga',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('objek_pbb', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'objek_pbb',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('sppt_tahunan', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$KartuKeluargaTableTableCreateCompanionBuilder =
    KartuKeluargaTableCompanion Function({
      required String noKk,
      Value<String> jenisKk,
      Value<String> alamat,
      Value<String> rt,
      Value<String> rw,
      Value<String> kelurahan,
      Value<String> kecamatan,
      Value<String> kabupaten,
      Value<String> provinsi,
      Value<String> catatan,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });
typedef $$KartuKeluargaTableTableUpdateCompanionBuilder =
    KartuKeluargaTableCompanion Function({
      Value<String> noKk,
      Value<String> jenisKk,
      Value<String> alamat,
      Value<String> rt,
      Value<String> rw,
      Value<String> kelurahan,
      Value<String> kecamatan,
      Value<String> kabupaten,
      Value<String> provinsi,
      Value<String> catatan,
      Value<String> createdAt,
      Value<String> updatedAt,
      Value<int> rowid,
    });

final class $$KartuKeluargaTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $KartuKeluargaTableTable,
          KartuKeluargaRow
        > {
  $$KartuKeluargaTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$WargaTableTable, List<WargaRow>>
  _wargaTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wargaTable,
    aliasName: 'kartu_keluarga__no_kk__warga__no_kk',
  );

  $$WargaTableTableProcessedTableManager get wargaTableRefs {
    final manager = $$WargaTableTableTableManager(
      $_db,
      $_db.wargaTable,
    ).filter((f) => f.noKk.noKk.sqlEquals($_itemColumn<String>('no_kk')!));

    final cache = $_typedResult.readTableOrNull(_wargaTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$KkTagsTableTable, List<KkTagRow>>
  _kkTagsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kkTagsTable,
    aliasName: 'kartu_keluarga__no_kk__kk_tags__no_kk',
  );

  $$KkTagsTableTableProcessedTableManager get kkTagsTableRefs {
    final manager = $$KkTagsTableTableTableManager(
      $_db,
      $_db.kkTagsTable,
    ).filter((f) => f.noKk.noKk.sqlEquals($_itemColumn<String>('no_kk')!));

    final cache = $_typedResult.readTableOrNull(_kkTagsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$KartuKeluargaTableTableFilterComposer
    extends Composer<_$AppDatabase, $KartuKeluargaTableTable> {
  $$KartuKeluargaTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get noKk => $composableBuilder(
    column: $table.noKk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenisKk => $composableBuilder(
    column: $table.jenisKk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rt => $composableBuilder(
    column: $table.rt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rw => $composableBuilder(
    column: $table.rw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kelurahan => $composableBuilder(
    column: $table.kelurahan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kecamatan => $composableBuilder(
    column: $table.kecamatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kabupaten => $composableBuilder(
    column: $table.kabupaten,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provinsi => $composableBuilder(
    column: $table.provinsi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wargaTableRefs(
    Expression<bool> Function($$WargaTableTableFilterComposer f) f,
  ) {
    final $$WargaTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noKk,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.noKk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableFilterComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> kkTagsTableRefs(
    Expression<bool> Function($$KkTagsTableTableFilterComposer f) f,
  ) {
    final $$KkTagsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noKk,
      referencedTable: $db.kkTagsTable,
      getReferencedColumn: (t) => t.noKk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KkTagsTableTableFilterComposer(
            $db: $db,
            $table: $db.kkTagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KartuKeluargaTableTableOrderingComposer
    extends Composer<_$AppDatabase, $KartuKeluargaTableTable> {
  $$KartuKeluargaTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get noKk => $composableBuilder(
    column: $table.noKk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenisKk => $composableBuilder(
    column: $table.jenisKk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamat => $composableBuilder(
    column: $table.alamat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rt => $composableBuilder(
    column: $table.rt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rw => $composableBuilder(
    column: $table.rw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kelurahan => $composableBuilder(
    column: $table.kelurahan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kecamatan => $composableBuilder(
    column: $table.kecamatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kabupaten => $composableBuilder(
    column: $table.kabupaten,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provinsi => $composableBuilder(
    column: $table.provinsi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KartuKeluargaTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $KartuKeluargaTableTable> {
  $$KartuKeluargaTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get noKk =>
      $composableBuilder(column: $table.noKk, builder: (column) => column);

  GeneratedColumn<String> get jenisKk =>
      $composableBuilder(column: $table.jenisKk, builder: (column) => column);

  GeneratedColumn<String> get alamat =>
      $composableBuilder(column: $table.alamat, builder: (column) => column);

  GeneratedColumn<String> get rt =>
      $composableBuilder(column: $table.rt, builder: (column) => column);

  GeneratedColumn<String> get rw =>
      $composableBuilder(column: $table.rw, builder: (column) => column);

  GeneratedColumn<String> get kelurahan =>
      $composableBuilder(column: $table.kelurahan, builder: (column) => column);

  GeneratedColumn<String> get kecamatan =>
      $composableBuilder(column: $table.kecamatan, builder: (column) => column);

  GeneratedColumn<String> get kabupaten =>
      $composableBuilder(column: $table.kabupaten, builder: (column) => column);

  GeneratedColumn<String> get provinsi =>
      $composableBuilder(column: $table.provinsi, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> wargaTableRefs<T extends Object>(
    Expression<T> Function($$WargaTableTableAnnotationComposer a) f,
  ) {
    final $$WargaTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noKk,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.noKk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableAnnotationComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> kkTagsTableRefs<T extends Object>(
    Expression<T> Function($$KkTagsTableTableAnnotationComposer a) f,
  ) {
    final $$KkTagsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noKk,
      referencedTable: $db.kkTagsTable,
      getReferencedColumn: (t) => t.noKk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KkTagsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.kkTagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$KartuKeluargaTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KartuKeluargaTableTable,
          KartuKeluargaRow,
          $$KartuKeluargaTableTableFilterComposer,
          $$KartuKeluargaTableTableOrderingComposer,
          $$KartuKeluargaTableTableAnnotationComposer,
          $$KartuKeluargaTableTableCreateCompanionBuilder,
          $$KartuKeluargaTableTableUpdateCompanionBuilder,
          (KartuKeluargaRow, $$KartuKeluargaTableTableReferences),
          KartuKeluargaRow,
          PrefetchHooks Function({bool wargaTableRefs, bool kkTagsTableRefs})
        > {
  $$KartuKeluargaTableTableTableManager(
    _$AppDatabase db,
    $KartuKeluargaTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KartuKeluargaTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KartuKeluargaTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KartuKeluargaTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> noKk = const Value.absent(),
                Value<String> jenisKk = const Value.absent(),
                Value<String> alamat = const Value.absent(),
                Value<String> rt = const Value.absent(),
                Value<String> rw = const Value.absent(),
                Value<String> kelurahan = const Value.absent(),
                Value<String> kecamatan = const Value.absent(),
                Value<String> kabupaten = const Value.absent(),
                Value<String> provinsi = const Value.absent(),
                Value<String> catatan = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KartuKeluargaTableCompanion(
                noKk: noKk,
                jenisKk: jenisKk,
                alamat: alamat,
                rt: rt,
                rw: rw,
                kelurahan: kelurahan,
                kecamatan: kecamatan,
                kabupaten: kabupaten,
                provinsi: provinsi,
                catatan: catatan,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noKk,
                Value<String> jenisKk = const Value.absent(),
                Value<String> alamat = const Value.absent(),
                Value<String> rt = const Value.absent(),
                Value<String> rw = const Value.absent(),
                Value<String> kelurahan = const Value.absent(),
                Value<String> kecamatan = const Value.absent(),
                Value<String> kabupaten = const Value.absent(),
                Value<String> provinsi = const Value.absent(),
                Value<String> catatan = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KartuKeluargaTableCompanion.insert(
                noKk: noKk,
                jenisKk: jenisKk,
                alamat: alamat,
                rt: rt,
                rw: rw,
                kelurahan: kelurahan,
                kecamatan: kecamatan,
                kabupaten: kabupaten,
                provinsi: provinsi,
                catatan: catatan,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KartuKeluargaTableTable, KartuKeluargaRow>(
                    table,
                  ),
                  $$KartuKeluargaTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({wargaTableRefs = false, kkTagsTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (wargaTableRefs) db.wargaTable,
                    if (kkTagsTableRefs) db.kkTagsTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (wargaTableRefs)
                        await $_getPrefetchedDataByColumns<
                          KartuKeluargaRow,
                          $KartuKeluargaTableTable,
                          WargaRow,
                          $WargaTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$KartuKeluargaTableTableReferences
                              ._wargaTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$KartuKeluargaTableTableReferences(
                                db,
                                table,
                                p0,
                              ).wargaTableRefs,
                          currentColumn: 'no_kk',
                          referencedColumn: 'no_kk',
                          typedResults: items,
                        ),
                      if (kkTagsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          KartuKeluargaRow,
                          $KartuKeluargaTableTable,
                          KkTagRow,
                          $KkTagsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$KartuKeluargaTableTableReferences
                              ._kkTagsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$KartuKeluargaTableTableReferences(
                                db,
                                table,
                                p0,
                              ).kkTagsTableRefs,
                          currentColumn: 'no_kk',
                          referencedColumn: 'no_kk',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$KartuKeluargaTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KartuKeluargaTableTable,
      KartuKeluargaRow,
      $$KartuKeluargaTableTableFilterComposer,
      $$KartuKeluargaTableTableOrderingComposer,
      $$KartuKeluargaTableTableAnnotationComposer,
      $$KartuKeluargaTableTableCreateCompanionBuilder,
      $$KartuKeluargaTableTableUpdateCompanionBuilder,
      (KartuKeluargaRow, $$KartuKeluargaTableTableReferences),
      KartuKeluargaRow,
      PrefetchHooks Function({bool wargaTableRefs, bool kkTagsTableRefs})
    >;
typedef $$WargaTableTableCreateCompanionBuilder = WargaTableCompanion Function({
  Value<int> id,
  required String nik,
  Value<String?> noKk,
  required String nama,
  required String jenisKelamin,
  Value<String> tempatLahir,
  required String tanggalLahir,
  Value<String> golonganDarah,
  Value<String> agama,
  Value<String> statusPerkawinan,
  Value<String> hubunganKeluarga,
  Value<String> pendidikan,
  Value<String> pekerjaan,
  Value<String> kewarganegaraan,
  Value<String> noTelepon,
  Value<String> namaAyah,
  Value<String> namaIbu,
  Value<String> statusKtp,
  Value<String> statusDomisili,
  Value<String> jenisHunian,
  Value<String> statusAktif,
  Value<String> domisiliAlamat,
  Value<String> domisiliRt,
  Value<String> domisiliRw,
  Value<String> alamatLuar,
  Value<String> penanggungJawab,
  Value<String?> batasLapor,
  Value<String> createdAt,
  Value<String> updatedAt,
});
typedef $$WargaTableTableUpdateCompanionBuilder = WargaTableCompanion Function({
  Value<int> id,
  Value<String> nik,
  Value<String?> noKk,
  Value<String> nama,
  Value<String> jenisKelamin,
  Value<String> tempatLahir,
  Value<String> tanggalLahir,
  Value<String> golonganDarah,
  Value<String> agama,
  Value<String> statusPerkawinan,
  Value<String> hubunganKeluarga,
  Value<String> pendidikan,
  Value<String> pekerjaan,
  Value<String> kewarganegaraan,
  Value<String> noTelepon,
  Value<String> namaAyah,
  Value<String> namaIbu,
  Value<String> statusKtp,
  Value<String> statusDomisili,
  Value<String> jenisHunian,
  Value<String> statusAktif,
  Value<String> domisiliAlamat,
  Value<String> domisiliRt,
  Value<String> domisiliRw,
  Value<String> alamatLuar,
  Value<String> penanggungJawab,
  Value<String?> batasLapor,
  Value<String> createdAt,
  Value<String> updatedAt,
});

final class $$WargaTableTableReferences
    extends BaseReferences<_$AppDatabase, $WargaTableTable, WargaRow> {
  $$WargaTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KartuKeluargaTableTable _noKkTable(_$AppDatabase db) =>
      db.kartuKeluargaTable.createAlias('warga__no_kk__kartu_keluarga__no_kk');

  $$KartuKeluargaTableTableProcessedTableManager? get noKk {
    final $_column = $_itemColumn<String>('no_kk');
    if ($_column == null) return null;
    final manager = $$KartuKeluargaTableTableTableManager(
      $_db,
      $_db.kartuKeluargaTable,
    ).filter((f) => f.noKk.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noKkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LogMutasiTableTable, List<LogMutasiRow>>
  _logMutasiTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.logMutasiTable,
    aliasName: 'warga__id__log_mutasi__warga_id',
  );

  $$LogMutasiTableTableProcessedTableManager get logMutasiTableRefs {
    final manager = $$LogMutasiTableTableTableManager(
      $_db,
      $_db.logMutasiTable,
    ).filter((f) => f.wargaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_logMutasiTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WargaTagsTableTable, List<WargaTagRow>>
  _wargaTagsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wargaTagsTable,
    aliasName: 'warga__id__warga_tags__warga_id',
  );

  $$WargaTagsTableTableProcessedTableManager get wargaTagsTableRefs {
    final manager = $$WargaTagsTableTableTableManager(
      $_db,
      $_db.wargaTagsTable,
    ).filter((f) => f.wargaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_wargaTagsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LogSuratTableTable, List<LogSuratRow>>
  _logSuratTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.logSuratTable,
    aliasName: 'warga__id__log_surat__warga_id',
  );

  $$LogSuratTableTableProcessedTableManager get logSuratTableRefs {
    final manager = $$LogSuratTableTableTableManager(
      $_db,
      $_db.logSuratTable,
    ).filter((f) => f.wargaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_logSuratTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WargaTableTableFilterComposer
    extends Composer<_$AppDatabase, $WargaTableTable> {
  $$WargaTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nik => $composableBuilder(
    column: $table.nik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenisKelamin => $composableBuilder(
    column: $table.jenisKelamin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tempatLahir => $composableBuilder(
    column: $table.tempatLahir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggalLahir => $composableBuilder(
    column: $table.tanggalLahir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get golonganDarah => $composableBuilder(
    column: $table.golonganDarah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get agama => $composableBuilder(
    column: $table.agama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusPerkawinan => $composableBuilder(
    column: $table.statusPerkawinan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hubunganKeluarga => $composableBuilder(
    column: $table.hubunganKeluarga,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pendidikan => $composableBuilder(
    column: $table.pendidikan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pekerjaan => $composableBuilder(
    column: $table.pekerjaan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kewarganegaraan => $composableBuilder(
    column: $table.kewarganegaraan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noTelepon => $composableBuilder(
    column: $table.noTelepon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaAyah => $composableBuilder(
    column: $table.namaAyah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaIbu => $composableBuilder(
    column: $table.namaIbu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusKtp => $composableBuilder(
    column: $table.statusKtp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusDomisili => $composableBuilder(
    column: $table.statusDomisili,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenisHunian => $composableBuilder(
    column: $table.jenisHunian,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusAktif => $composableBuilder(
    column: $table.statusAktif,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domisiliAlamat => $composableBuilder(
    column: $table.domisiliAlamat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domisiliRt => $composableBuilder(
    column: $table.domisiliRt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domisiliRw => $composableBuilder(
    column: $table.domisiliRw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamatLuar => $composableBuilder(
    column: $table.alamatLuar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get penanggungJawab => $composableBuilder(
    column: $table.penanggungJawab,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batasLapor => $composableBuilder(
    column: $table.batasLapor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$KartuKeluargaTableTableFilterComposer get noKk {
    final $$KartuKeluargaTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noKk,
      referencedTable: $db.kartuKeluargaTable,
      getReferencedColumn: (t) => t.noKk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KartuKeluargaTableTableFilterComposer(
            $db: $db,
            $table: $db.kartuKeluargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> logMutasiTableRefs(
    Expression<bool> Function($$LogMutasiTableTableFilterComposer f) f,
  ) {
    final $$LogMutasiTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logMutasiTable,
      getReferencedColumn: (t) => t.wargaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogMutasiTableTableFilterComposer(
            $db: $db,
            $table: $db.logMutasiTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wargaTagsTableRefs(
    Expression<bool> Function($$WargaTagsTableTableFilterComposer f) f,
  ) {
    final $$WargaTagsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wargaTagsTable,
      getReferencedColumn: (t) => t.wargaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTagsTableTableFilterComposer(
            $db: $db,
            $table: $db.wargaTagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> logSuratTableRefs(
    Expression<bool> Function($$LogSuratTableTableFilterComposer f) f,
  ) {
    final $$LogSuratTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logSuratTable,
      getReferencedColumn: (t) => t.wargaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSuratTableTableFilterComposer(
            $db: $db,
            $table: $db.logSuratTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WargaTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WargaTableTable> {
  $$WargaTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nik => $composableBuilder(
    column: $table.nik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenisKelamin => $composableBuilder(
    column: $table.jenisKelamin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tempatLahir => $composableBuilder(
    column: $table.tempatLahir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggalLahir => $composableBuilder(
    column: $table.tanggalLahir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get golonganDarah => $composableBuilder(
    column: $table.golonganDarah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get agama => $composableBuilder(
    column: $table.agama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusPerkawinan => $composableBuilder(
    column: $table.statusPerkawinan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hubunganKeluarga => $composableBuilder(
    column: $table.hubunganKeluarga,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pendidikan => $composableBuilder(
    column: $table.pendidikan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pekerjaan => $composableBuilder(
    column: $table.pekerjaan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kewarganegaraan => $composableBuilder(
    column: $table.kewarganegaraan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noTelepon => $composableBuilder(
    column: $table.noTelepon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaAyah => $composableBuilder(
    column: $table.namaAyah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaIbu => $composableBuilder(
    column: $table.namaIbu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusKtp => $composableBuilder(
    column: $table.statusKtp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusDomisili => $composableBuilder(
    column: $table.statusDomisili,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenisHunian => $composableBuilder(
    column: $table.jenisHunian,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusAktif => $composableBuilder(
    column: $table.statusAktif,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domisiliAlamat => $composableBuilder(
    column: $table.domisiliAlamat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domisiliRt => $composableBuilder(
    column: $table.domisiliRt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domisiliRw => $composableBuilder(
    column: $table.domisiliRw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamatLuar => $composableBuilder(
    column: $table.alamatLuar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get penanggungJawab => $composableBuilder(
    column: $table.penanggungJawab,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batasLapor => $composableBuilder(
    column: $table.batasLapor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$KartuKeluargaTableTableOrderingComposer get noKk {
    final $$KartuKeluargaTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noKk,
      referencedTable: $db.kartuKeluargaTable,
      getReferencedColumn: (t) => t.noKk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KartuKeluargaTableTableOrderingComposer(
            $db: $db,
            $table: $db.kartuKeluargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WargaTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WargaTableTable> {
  $$WargaTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nik =>
      $composableBuilder(column: $table.nik, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get jenisKelamin => $composableBuilder(
    column: $table.jenisKelamin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tempatLahir => $composableBuilder(
    column: $table.tempatLahir,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tanggalLahir => $composableBuilder(
    column: $table.tanggalLahir,
    builder: (column) => column,
  );

  GeneratedColumn<String> get golonganDarah => $composableBuilder(
    column: $table.golonganDarah,
    builder: (column) => column,
  );

  GeneratedColumn<String> get agama =>
      $composableBuilder(column: $table.agama, builder: (column) => column);

  GeneratedColumn<String> get statusPerkawinan => $composableBuilder(
    column: $table.statusPerkawinan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hubunganKeluarga => $composableBuilder(
    column: $table.hubunganKeluarga,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pendidikan => $composableBuilder(
    column: $table.pendidikan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pekerjaan =>
      $composableBuilder(column: $table.pekerjaan, builder: (column) => column);

  GeneratedColumn<String> get kewarganegaraan => $composableBuilder(
    column: $table.kewarganegaraan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get noTelepon =>
      $composableBuilder(column: $table.noTelepon, builder: (column) => column);

  GeneratedColumn<String> get namaAyah =>
      $composableBuilder(column: $table.namaAyah, builder: (column) => column);

  GeneratedColumn<String> get namaIbu =>
      $composableBuilder(column: $table.namaIbu, builder: (column) => column);

  GeneratedColumn<String> get statusKtp =>
      $composableBuilder(column: $table.statusKtp, builder: (column) => column);

  GeneratedColumn<String> get statusDomisili => $composableBuilder(
    column: $table.statusDomisili,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jenisHunian => $composableBuilder(
    column: $table.jenisHunian,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusAktif => $composableBuilder(
    column: $table.statusAktif,
    builder: (column) => column,
  );

  GeneratedColumn<String> get domisiliAlamat => $composableBuilder(
    column: $table.domisiliAlamat,
    builder: (column) => column,
  );

  GeneratedColumn<String> get domisiliRt => $composableBuilder(
    column: $table.domisiliRt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get domisiliRw => $composableBuilder(
    column: $table.domisiliRw,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alamatLuar => $composableBuilder(
    column: $table.alamatLuar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get penanggungJawab => $composableBuilder(
    column: $table.penanggungJawab,
    builder: (column) => column,
  );

  GeneratedColumn<String> get batasLapor => $composableBuilder(
    column: $table.batasLapor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$KartuKeluargaTableTableAnnotationComposer get noKk {
    final $$KartuKeluargaTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.noKk,
          referencedTable: $db.kartuKeluargaTable,
          getReferencedColumn: (t) => t.noKk,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$KartuKeluargaTableTableAnnotationComposer(
                $db: $db,
                $table: $db.kartuKeluargaTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> logMutasiTableRefs<T extends Object>(
    Expression<T> Function($$LogMutasiTableTableAnnotationComposer a) f,
  ) {
    final $$LogMutasiTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logMutasiTable,
      getReferencedColumn: (t) => t.wargaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogMutasiTableTableAnnotationComposer(
            $db: $db,
            $table: $db.logMutasiTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> wargaTagsTableRefs<T extends Object>(
    Expression<T> Function($$WargaTagsTableTableAnnotationComposer a) f,
  ) {
    final $$WargaTagsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wargaTagsTable,
      getReferencedColumn: (t) => t.wargaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTagsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.wargaTagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> logSuratTableRefs<T extends Object>(
    Expression<T> Function($$LogSuratTableTableAnnotationComposer a) f,
  ) {
    final $$LogSuratTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logSuratTable,
      getReferencedColumn: (t) => t.wargaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSuratTableTableAnnotationComposer(
            $db: $db,
            $table: $db.logSuratTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WargaTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WargaTableTable,
          WargaRow,
          $$WargaTableTableFilterComposer,
          $$WargaTableTableOrderingComposer,
          $$WargaTableTableAnnotationComposer,
          $$WargaTableTableCreateCompanionBuilder,
          $$WargaTableTableUpdateCompanionBuilder,
          (WargaRow, $$WargaTableTableReferences),
          WargaRow,
          PrefetchHooks Function({
            bool noKk,
            bool logMutasiTableRefs,
            bool wargaTagsTableRefs,
            bool logSuratTableRefs,
          })
        > {
  $$WargaTableTableTableManager(_$AppDatabase db, $WargaTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WargaTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WargaTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WargaTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nik = const Value.absent(),
                Value<String?> noKk = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> jenisKelamin = const Value.absent(),
                Value<String> tempatLahir = const Value.absent(),
                Value<String> tanggalLahir = const Value.absent(),
                Value<String> golonganDarah = const Value.absent(),
                Value<String> agama = const Value.absent(),
                Value<String> statusPerkawinan = const Value.absent(),
                Value<String> hubunganKeluarga = const Value.absent(),
                Value<String> pendidikan = const Value.absent(),
                Value<String> pekerjaan = const Value.absent(),
                Value<String> kewarganegaraan = const Value.absent(),
                Value<String> noTelepon = const Value.absent(),
                Value<String> namaAyah = const Value.absent(),
                Value<String> namaIbu = const Value.absent(),
                Value<String> statusKtp = const Value.absent(),
                Value<String> statusDomisili = const Value.absent(),
                Value<String> jenisHunian = const Value.absent(),
                Value<String> statusAktif = const Value.absent(),
                Value<String> domisiliAlamat = const Value.absent(),
                Value<String> domisiliRt = const Value.absent(),
                Value<String> domisiliRw = const Value.absent(),
                Value<String> alamatLuar = const Value.absent(),
                Value<String> penanggungJawab = const Value.absent(),
                Value<String?> batasLapor = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => WargaTableCompanion(
                id: id,
                nik: nik,
                noKk: noKk,
                nama: nama,
                jenisKelamin: jenisKelamin,
                tempatLahir: tempatLahir,
                tanggalLahir: tanggalLahir,
                golonganDarah: golonganDarah,
                agama: agama,
                statusPerkawinan: statusPerkawinan,
                hubunganKeluarga: hubunganKeluarga,
                pendidikan: pendidikan,
                pekerjaan: pekerjaan,
                kewarganegaraan: kewarganegaraan,
                noTelepon: noTelepon,
                namaAyah: namaAyah,
                namaIbu: namaIbu,
                statusKtp: statusKtp,
                statusDomisili: statusDomisili,
                jenisHunian: jenisHunian,
                statusAktif: statusAktif,
                domisiliAlamat: domisiliAlamat,
                domisiliRt: domisiliRt,
                domisiliRw: domisiliRw,
                alamatLuar: alamatLuar,
                penanggungJawab: penanggungJawab,
                batasLapor: batasLapor,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nik,
                Value<String?> noKk = const Value.absent(),
                required String nama,
                required String jenisKelamin,
                Value<String> tempatLahir = const Value.absent(),
                required String tanggalLahir,
                Value<String> golonganDarah = const Value.absent(),
                Value<String> agama = const Value.absent(),
                Value<String> statusPerkawinan = const Value.absent(),
                Value<String> hubunganKeluarga = const Value.absent(),
                Value<String> pendidikan = const Value.absent(),
                Value<String> pekerjaan = const Value.absent(),
                Value<String> kewarganegaraan = const Value.absent(),
                Value<String> noTelepon = const Value.absent(),
                Value<String> namaAyah = const Value.absent(),
                Value<String> namaIbu = const Value.absent(),
                Value<String> statusKtp = const Value.absent(),
                Value<String> statusDomisili = const Value.absent(),
                Value<String> jenisHunian = const Value.absent(),
                Value<String> statusAktif = const Value.absent(),
                Value<String> domisiliAlamat = const Value.absent(),
                Value<String> domisiliRt = const Value.absent(),
                Value<String> domisiliRw = const Value.absent(),
                Value<String> alamatLuar = const Value.absent(),
                Value<String> penanggungJawab = const Value.absent(),
                Value<String?> batasLapor = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => WargaTableCompanion.insert(
                id: id,
                nik: nik,
                noKk: noKk,
                nama: nama,
                jenisKelamin: jenisKelamin,
                tempatLahir: tempatLahir,
                tanggalLahir: tanggalLahir,
                golonganDarah: golonganDarah,
                agama: agama,
                statusPerkawinan: statusPerkawinan,
                hubunganKeluarga: hubunganKeluarga,
                pendidikan: pendidikan,
                pekerjaan: pekerjaan,
                kewarganegaraan: kewarganegaraan,
                noTelepon: noTelepon,
                namaAyah: namaAyah,
                namaIbu: namaIbu,
                statusKtp: statusKtp,
                statusDomisili: statusDomisili,
                jenisHunian: jenisHunian,
                statusAktif: statusAktif,
                domisiliAlamat: domisiliAlamat,
                domisiliRt: domisiliRt,
                domisiliRw: domisiliRw,
                alamatLuar: alamatLuar,
                penanggungJawab: penanggungJawab,
                batasLapor: batasLapor,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WargaTableTable, WargaRow>(table),
                  $$WargaTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                noKk = false,
                logMutasiTableRefs = false,
                wargaTagsTableRefs = false,
                logSuratTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (logMutasiTableRefs) db.logMutasiTable,
                    if (wargaTagsTableRefs) db.wargaTagsTable,
                    if (logSuratTableRefs) db.logSuratTable,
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
                        if (noKk) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.noKk,
                            referencedTable: $$WargaTableTableReferences
                                ._noKkTable(db),
                            referencedColumn: $$WargaTableTableReferences
                                ._noKkTable(db)
                                .noKk,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (logMutasiTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WargaRow,
                          $WargaTableTable,
                          LogMutasiRow,
                          $LogMutasiTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WargaTableTableReferences
                              ._logMutasiTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WargaTableTableReferences(
                                db,
                                table,
                                p0,
                              ).logMutasiTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'warga_id',
                          typedResults: items,
                        ),
                      if (wargaTagsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WargaRow,
                          $WargaTableTable,
                          WargaTagRow,
                          $WargaTagsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WargaTableTableReferences
                              ._wargaTagsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WargaTableTableReferences(
                                db,
                                table,
                                p0,
                              ).wargaTagsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'warga_id',
                          typedResults: items,
                        ),
                      if (logSuratTableRefs)
                        await $_getPrefetchedDataByColumns<
                          WargaRow,
                          $WargaTableTable,
                          LogSuratRow,
                          $LogSuratTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$WargaTableTableReferences
                              ._logSuratTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WargaTableTableReferences(
                                db,
                                table,
                                p0,
                              ).logSuratTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'warga_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WargaTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WargaTableTable,
      WargaRow,
      $$WargaTableTableFilterComposer,
      $$WargaTableTableOrderingComposer,
      $$WargaTableTableAnnotationComposer,
      $$WargaTableTableCreateCompanionBuilder,
      $$WargaTableTableUpdateCompanionBuilder,
      (WargaRow, $$WargaTableTableReferences),
      WargaRow,
      PrefetchHooks Function({
        bool noKk,
        bool logMutasiTableRefs,
        bool wargaTagsTableRefs,
        bool logSuratTableRefs,
      })
    >;
typedef $$LogMutasiTableTableCreateCompanionBuilder =
    LogMutasiTableCompanion Function({
      Value<int> id,
      required int wargaId,
      required String jenisMutasi,
      required String tanggalMutasi,
      Value<String> alamatTerkait,
      Value<String> keterangan,
      Value<String?> jamMeninggal,
      Value<String?> tempatMeninggal,
      Value<String?> metodePemakaman,
      Value<String?> tanggalPemakaman,
      Value<String?> jamPemakaman,
      Value<String?> tempatPemakaman,
      Value<String> snapshotSebelum,
      Value<String> createdAt,
    });
typedef $$LogMutasiTableTableUpdateCompanionBuilder =
    LogMutasiTableCompanion Function({
      Value<int> id,
      Value<int> wargaId,
      Value<String> jenisMutasi,
      Value<String> tanggalMutasi,
      Value<String> alamatTerkait,
      Value<String> keterangan,
      Value<String?> jamMeninggal,
      Value<String?> tempatMeninggal,
      Value<String?> metodePemakaman,
      Value<String?> tanggalPemakaman,
      Value<String?> jamPemakaman,
      Value<String?> tempatPemakaman,
      Value<String> snapshotSebelum,
      Value<String> createdAt,
    });

final class $$LogMutasiTableTableReferences
    extends BaseReferences<_$AppDatabase, $LogMutasiTableTable, LogMutasiRow> {
  $$LogMutasiTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WargaTableTable _wargaIdTable(_$AppDatabase db) =>
      db.wargaTable.createAlias('log_mutasi__warga_id__warga__id');

  $$WargaTableTableProcessedTableManager get wargaId {
    final $_column = $_itemColumn<int>('warga_id')!;

    final manager = $$WargaTableTableTableManager(
      $_db,
      $_db.wargaTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wargaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LogMutasiTableTableFilterComposer
    extends Composer<_$AppDatabase, $LogMutasiTableTable> {
  $$LogMutasiTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenisMutasi => $composableBuilder(
    column: $table.jenisMutasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggalMutasi => $composableBuilder(
    column: $table.tanggalMutasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamatTerkait => $composableBuilder(
    column: $table.alamatTerkait,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jamMeninggal => $composableBuilder(
    column: $table.jamMeninggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tempatMeninggal => $composableBuilder(
    column: $table.tempatMeninggal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metodePemakaman => $composableBuilder(
    column: $table.metodePemakaman,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggalPemakaman => $composableBuilder(
    column: $table.tanggalPemakaman,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jamPemakaman => $composableBuilder(
    column: $table.jamPemakaman,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tempatPemakaman => $composableBuilder(
    column: $table.tempatPemakaman,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotSebelum => $composableBuilder(
    column: $table.snapshotSebelum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WargaTableTableFilterComposer get wargaId {
    final $$WargaTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableFilterComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogMutasiTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LogMutasiTableTable> {
  $$LogMutasiTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenisMutasi => $composableBuilder(
    column: $table.jenisMutasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggalMutasi => $composableBuilder(
    column: $table.tanggalMutasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamatTerkait => $composableBuilder(
    column: $table.alamatTerkait,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jamMeninggal => $composableBuilder(
    column: $table.jamMeninggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tempatMeninggal => $composableBuilder(
    column: $table.tempatMeninggal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metodePemakaman => $composableBuilder(
    column: $table.metodePemakaman,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggalPemakaman => $composableBuilder(
    column: $table.tanggalPemakaman,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jamPemakaman => $composableBuilder(
    column: $table.jamPemakaman,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tempatPemakaman => $composableBuilder(
    column: $table.tempatPemakaman,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotSebelum => $composableBuilder(
    column: $table.snapshotSebelum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WargaTableTableOrderingComposer get wargaId {
    final $$WargaTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableOrderingComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogMutasiTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LogMutasiTableTable> {
  $$LogMutasiTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get jenisMutasi => $composableBuilder(
    column: $table.jenisMutasi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tanggalMutasi => $composableBuilder(
    column: $table.tanggalMutasi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alamatTerkait => $composableBuilder(
    column: $table.alamatTerkait,
    builder: (column) => column,
  );

  GeneratedColumn<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jamMeninggal => $composableBuilder(
    column: $table.jamMeninggal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tempatMeninggal => $composableBuilder(
    column: $table.tempatMeninggal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metodePemakaman => $composableBuilder(
    column: $table.metodePemakaman,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tanggalPemakaman => $composableBuilder(
    column: $table.tanggalPemakaman,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jamPemakaman => $composableBuilder(
    column: $table.jamPemakaman,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tempatPemakaman => $composableBuilder(
    column: $table.tempatPemakaman,
    builder: (column) => column,
  );

  GeneratedColumn<String> get snapshotSebelum => $composableBuilder(
    column: $table.snapshotSebelum,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$WargaTableTableAnnotationComposer get wargaId {
    final $$WargaTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableAnnotationComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogMutasiTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LogMutasiTableTable,
          LogMutasiRow,
          $$LogMutasiTableTableFilterComposer,
          $$LogMutasiTableTableOrderingComposer,
          $$LogMutasiTableTableAnnotationComposer,
          $$LogMutasiTableTableCreateCompanionBuilder,
          $$LogMutasiTableTableUpdateCompanionBuilder,
          (LogMutasiRow, $$LogMutasiTableTableReferences),
          LogMutasiRow,
          PrefetchHooks Function({bool wargaId})
        > {
  $$LogMutasiTableTableTableManager(
    _$AppDatabase db,
    $LogMutasiTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogMutasiTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogMutasiTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogMutasiTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> wargaId = const Value.absent(),
                Value<String> jenisMutasi = const Value.absent(),
                Value<String> tanggalMutasi = const Value.absent(),
                Value<String> alamatTerkait = const Value.absent(),
                Value<String> keterangan = const Value.absent(),
                Value<String?> jamMeninggal = const Value.absent(),
                Value<String?> tempatMeninggal = const Value.absent(),
                Value<String?> metodePemakaman = const Value.absent(),
                Value<String?> tanggalPemakaman = const Value.absent(),
                Value<String?> jamPemakaman = const Value.absent(),
                Value<String?> tempatPemakaman = const Value.absent(),
                Value<String> snapshotSebelum = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => LogMutasiTableCompanion(
                id: id,
                wargaId: wargaId,
                jenisMutasi: jenisMutasi,
                tanggalMutasi: tanggalMutasi,
                alamatTerkait: alamatTerkait,
                keterangan: keterangan,
                jamMeninggal: jamMeninggal,
                tempatMeninggal: tempatMeninggal,
                metodePemakaman: metodePemakaman,
                tanggalPemakaman: tanggalPemakaman,
                jamPemakaman: jamPemakaman,
                tempatPemakaman: tempatPemakaman,
                snapshotSebelum: snapshotSebelum,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int wargaId,
                required String jenisMutasi,
                required String tanggalMutasi,
                Value<String> alamatTerkait = const Value.absent(),
                Value<String> keterangan = const Value.absent(),
                Value<String?> jamMeninggal = const Value.absent(),
                Value<String?> tempatMeninggal = const Value.absent(),
                Value<String?> metodePemakaman = const Value.absent(),
                Value<String?> tanggalPemakaman = const Value.absent(),
                Value<String?> jamPemakaman = const Value.absent(),
                Value<String?> tempatPemakaman = const Value.absent(),
                Value<String> snapshotSebelum = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => LogMutasiTableCompanion.insert(
                id: id,
                wargaId: wargaId,
                jenisMutasi: jenisMutasi,
                tanggalMutasi: tanggalMutasi,
                alamatTerkait: alamatTerkait,
                keterangan: keterangan,
                jamMeninggal: jamMeninggal,
                tempatMeninggal: tempatMeninggal,
                metodePemakaman: metodePemakaman,
                tanggalPemakaman: tanggalPemakaman,
                jamPemakaman: jamPemakaman,
                tempatPemakaman: tempatPemakaman,
                snapshotSebelum: snapshotSebelum,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogMutasiTableTable, LogMutasiRow>(table),
                  $$LogMutasiTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wargaId = false}) {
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
                    if (wargaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wargaId,
                        referencedTable: $$LogMutasiTableTableReferences
                            ._wargaIdTable(db),
                        referencedColumn: $$LogMutasiTableTableReferences
                            ._wargaIdTable(db)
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

typedef $$LogMutasiTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LogMutasiTableTable,
      LogMutasiRow,
      $$LogMutasiTableTableFilterComposer,
      $$LogMutasiTableTableOrderingComposer,
      $$LogMutasiTableTableAnnotationComposer,
      $$LogMutasiTableTableCreateCompanionBuilder,
      $$LogMutasiTableTableUpdateCompanionBuilder,
      (LogMutasiRow, $$LogMutasiTableTableReferences),
      LogMutasiRow,
      PrefetchHooks Function({bool wargaId})
    >;
typedef $$TagsTableTableCreateCompanionBuilder = TagsTableCompanion Function({
  Value<int> id,
  required String nama,
  Value<String> warna,
  Value<String> scope,
});
typedef $$TagsTableTableUpdateCompanionBuilder = TagsTableCompanion Function({
  Value<int> id,
  Value<String> nama,
  Value<String> warna,
  Value<String> scope,
});

final class $$TagsTableTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTableTable, TagRow> {
  $$TagsTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$WargaTagsTableTable, List<WargaTagRow>>
  _wargaTagsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wargaTagsTable,
    aliasName: 'tags__id__warga_tags__tag_id',
  );

  $$WargaTagsTableTableProcessedTableManager get wargaTagsTableRefs {
    final manager = $$WargaTagsTableTableTableManager(
      $_db,
      $_db.wargaTagsTable,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_wargaTagsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$KkTagsTableTable, List<KkTagRow>>
  _kkTagsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.kkTagsTable,
    aliasName: 'tags__id__kk_tags__tag_id',
  );

  $$KkTagsTableTableProcessedTableManager get kkTagsTableRefs {
    final manager = $$KkTagsTableTableTableManager(
      $_db,
      $_db.kkTagsTable,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_kkTagsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableTableFilterComposer
    extends Composer<_$AppDatabase, $TagsTableTable> {
  $$TagsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wargaTagsTableRefs(
    Expression<bool> Function($$WargaTagsTableTableFilterComposer f) f,
  ) {
    final $$WargaTagsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wargaTagsTable,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTagsTableTableFilterComposer(
            $db: $db,
            $table: $db.wargaTagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> kkTagsTableRefs(
    Expression<bool> Function($$KkTagsTableTableFilterComposer f) f,
  ) {
    final $$KkTagsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kkTagsTable,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KkTagsTableTableFilterComposer(
            $db: $db,
            $table: $db.kkTagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $TagsTableTable> {
  $$TagsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nama => $composableBuilder(
    column: $table.nama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get warna => $composableBuilder(
    column: $table.warna,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTableTable> {
  $$TagsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nama =>
      $composableBuilder(column: $table.nama, builder: (column) => column);

  GeneratedColumn<String> get warna =>
      $composableBuilder(column: $table.warna, builder: (column) => column);

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  Expression<T> wargaTagsTableRefs<T extends Object>(
    Expression<T> Function($$WargaTagsTableTableAnnotationComposer a) f,
  ) {
    final $$WargaTagsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wargaTagsTable,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTagsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.wargaTagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> kkTagsTableRefs<T extends Object>(
    Expression<T> Function($$KkTagsTableTableAnnotationComposer a) f,
  ) {
    final $$KkTagsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.kkTagsTable,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KkTagsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.kkTagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTableTable,
          TagRow,
          $$TagsTableTableFilterComposer,
          $$TagsTableTableOrderingComposer,
          $$TagsTableTableAnnotationComposer,
          $$TagsTableTableCreateCompanionBuilder,
          $$TagsTableTableUpdateCompanionBuilder,
          (TagRow, $$TagsTableTableReferences),
          TagRow,
          PrefetchHooks Function({
            bool wargaTagsTableRefs,
            bool kkTagsTableRefs,
          })
        > {
  $$TagsTableTableTableManager(_$AppDatabase db, $TagsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nama = const Value.absent(),
                Value<String> warna = const Value.absent(),
                Value<String> scope = const Value.absent(),
              }) => TagsTableCompanion(
                id: id,
                nama: nama,
                warna: warna,
                scope: scope,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nama,
                Value<String> warna = const Value.absent(),
                Value<String> scope = const Value.absent(),
              }) => TagsTableCompanion.insert(
                id: id,
                nama: nama,
                warna: warna,
                scope: scope,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTableTable, TagRow>(table),
                  $$TagsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({wargaTagsTableRefs = false, kkTagsTableRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (wargaTagsTableRefs) db.wargaTagsTable,
                    if (kkTagsTableRefs) db.kkTagsTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (wargaTagsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          TagRow,
                          $TagsTableTable,
                          WargaTagRow,
                          $WargaTagsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$TagsTableTableReferences
                              ._wargaTagsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TagsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).wargaTagsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tag_id',
                          typedResults: items,
                        ),
                      if (kkTagsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          TagRow,
                          $TagsTableTable,
                          KkTagRow,
                          $KkTagsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$TagsTableTableReferences
                              ._kkTagsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TagsTableTableReferences(
                                db,
                                table,
                                p0,
                              ).kkTagsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'tag_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TagsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTableTable,
      TagRow,
      $$TagsTableTableFilterComposer,
      $$TagsTableTableOrderingComposer,
      $$TagsTableTableAnnotationComposer,
      $$TagsTableTableCreateCompanionBuilder,
      $$TagsTableTableUpdateCompanionBuilder,
      (TagRow, $$TagsTableTableReferences),
      TagRow,
      PrefetchHooks Function({bool wargaTagsTableRefs, bool kkTagsTableRefs})
    >;
typedef $$WargaTagsTableTableCreateCompanionBuilder =
    WargaTagsTableCompanion Function({
      required int wargaId,
      required int tagId,
      Value<int> rowid,
    });
typedef $$WargaTagsTableTableUpdateCompanionBuilder =
    WargaTagsTableCompanion Function({
      Value<int> wargaId,
      Value<int> tagId,
      Value<int> rowid,
    });

final class $$WargaTagsTableTableReferences
    extends BaseReferences<_$AppDatabase, $WargaTagsTableTable, WargaTagRow> {
  $$WargaTagsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WargaTableTable _wargaIdTable(_$AppDatabase db) =>
      db.wargaTable.createAlias('warga_tags__warga_id__warga__id');

  $$WargaTableTableProcessedTableManager get wargaId {
    final $_column = $_itemColumn<int>('warga_id')!;

    final manager = $$WargaTableTableTableManager(
      $_db,
      $_db.wargaTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wargaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTableTable _tagIdTable(_$AppDatabase db) =>
      db.tagsTable.createAlias('warga_tags__tag_id__tags__id');

  $$TagsTableTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TagsTableTableTableManager(
      $_db,
      $_db.tagsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WargaTagsTableTableFilterComposer
    extends Composer<_$AppDatabase, $WargaTagsTableTable> {
  $$WargaTagsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$WargaTableTableFilterComposer get wargaId {
    final $$WargaTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableFilterComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableTableFilterComposer get tagId {
    final $$TagsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableTableFilterComposer(
            $db: $db,
            $table: $db.tagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WargaTagsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WargaTagsTableTable> {
  $$WargaTagsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$WargaTableTableOrderingComposer get wargaId {
    final $$WargaTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableOrderingComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableTableOrderingComposer get tagId {
    final $$TagsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableTableOrderingComposer(
            $db: $db,
            $table: $db.tagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WargaTagsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WargaTagsTableTable> {
  $$WargaTagsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$WargaTableTableAnnotationComposer get wargaId {
    final $$WargaTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableAnnotationComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableTableAnnotationComposer get tagId {
    final $$TagsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.tagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WargaTagsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WargaTagsTableTable,
          WargaTagRow,
          $$WargaTagsTableTableFilterComposer,
          $$WargaTagsTableTableOrderingComposer,
          $$WargaTagsTableTableAnnotationComposer,
          $$WargaTagsTableTableCreateCompanionBuilder,
          $$WargaTagsTableTableUpdateCompanionBuilder,
          (WargaTagRow, $$WargaTagsTableTableReferences),
          WargaTagRow,
          PrefetchHooks Function({bool wargaId, bool tagId})
        > {
  $$WargaTagsTableTableTableManager(
    _$AppDatabase db,
    $WargaTagsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WargaTagsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WargaTagsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WargaTagsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> wargaId = const Value.absent(),
                Value<int> tagId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WargaTagsTableCompanion(
                wargaId: wargaId,
                tagId: tagId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int wargaId,
                required int tagId,
                Value<int> rowid = const Value.absent(),
              }) => WargaTagsTableCompanion.insert(
                wargaId: wargaId,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WargaTagsTableTable, WargaTagRow>(table),
                  $$WargaTagsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wargaId = false, tagId = false}) {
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
                    if (wargaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wargaId,
                        referencedTable: $$WargaTagsTableTableReferences
                            ._wargaIdTable(db),
                        referencedColumn: $$WargaTagsTableTableReferences
                            ._wargaIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$WargaTagsTableTableReferences
                            ._tagIdTable(db),
                        referencedColumn: $$WargaTagsTableTableReferences
                            ._tagIdTable(db)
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

typedef $$WargaTagsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WargaTagsTableTable,
      WargaTagRow,
      $$WargaTagsTableTableFilterComposer,
      $$WargaTagsTableTableOrderingComposer,
      $$WargaTagsTableTableAnnotationComposer,
      $$WargaTagsTableTableCreateCompanionBuilder,
      $$WargaTagsTableTableUpdateCompanionBuilder,
      (WargaTagRow, $$WargaTagsTableTableReferences),
      WargaTagRow,
      PrefetchHooks Function({bool wargaId, bool tagId})
    >;
typedef $$KkTagsTableTableCreateCompanionBuilder =
    KkTagsTableCompanion Function({
      required String noKk,
      required int tagId,
      Value<int> rowid,
    });
typedef $$KkTagsTableTableUpdateCompanionBuilder =
    KkTagsTableCompanion Function({
      Value<String> noKk,
      Value<int> tagId,
      Value<int> rowid,
    });

final class $$KkTagsTableTableReferences
    extends BaseReferences<_$AppDatabase, $KkTagsTableTable, KkTagRow> {
  $$KkTagsTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $KartuKeluargaTableTable _noKkTable(_$AppDatabase db) => db
      .kartuKeluargaTable
      .createAlias('kk_tags__no_kk__kartu_keluarga__no_kk');

  $$KartuKeluargaTableTableProcessedTableManager get noKk {
    final $_column = $_itemColumn<String>('no_kk')!;

    final manager = $$KartuKeluargaTableTableTableManager(
      $_db,
      $_db.kartuKeluargaTable,
    ).filter((f) => f.noKk.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_noKkTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTableTable _tagIdTable(_$AppDatabase db) =>
      db.tagsTable.createAlias('kk_tags__tag_id__tags__id');

  $$TagsTableTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TagsTableTableTableManager(
      $_db,
      $_db.tagsTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$KkTagsTableTableFilterComposer
    extends Composer<_$AppDatabase, $KkTagsTableTable> {
  $$KkTagsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$KartuKeluargaTableTableFilterComposer get noKk {
    final $$KartuKeluargaTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noKk,
      referencedTable: $db.kartuKeluargaTable,
      getReferencedColumn: (t) => t.noKk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KartuKeluargaTableTableFilterComposer(
            $db: $db,
            $table: $db.kartuKeluargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableTableFilterComposer get tagId {
    final $$TagsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableTableFilterComposer(
            $db: $db,
            $table: $db.tagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KkTagsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $KkTagsTableTable> {
  $$KkTagsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$KartuKeluargaTableTableOrderingComposer get noKk {
    final $$KartuKeluargaTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.noKk,
      referencedTable: $db.kartuKeluargaTable,
      getReferencedColumn: (t) => t.noKk,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KartuKeluargaTableTableOrderingComposer(
            $db: $db,
            $table: $db.kartuKeluargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableTableOrderingComposer get tagId {
    final $$TagsTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableTableOrderingComposer(
            $db: $db,
            $table: $db.tagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KkTagsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $KkTagsTableTable> {
  $$KkTagsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$KartuKeluargaTableTableAnnotationComposer get noKk {
    final $$KartuKeluargaTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.noKk,
          referencedTable: $db.kartuKeluargaTable,
          getReferencedColumn: (t) => t.noKk,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$KartuKeluargaTableTableAnnotationComposer(
                $db: $db,
                $table: $db.kartuKeluargaTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$TagsTableTableAnnotationComposer get tagId {
    final $$TagsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tagsTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.tagsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KkTagsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KkTagsTableTable,
          KkTagRow,
          $$KkTagsTableTableFilterComposer,
          $$KkTagsTableTableOrderingComposer,
          $$KkTagsTableTableAnnotationComposer,
          $$KkTagsTableTableCreateCompanionBuilder,
          $$KkTagsTableTableUpdateCompanionBuilder,
          (KkTagRow, $$KkTagsTableTableReferences),
          KkTagRow,
          PrefetchHooks Function({bool noKk, bool tagId})
        > {
  $$KkTagsTableTableTableManager(_$AppDatabase db, $KkTagsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KkTagsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KkTagsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KkTagsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> noKk = const Value.absent(),
            Value<int> tagId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => KkTagsTableCompanion(noKk: noKk, tagId: tagId, rowid: rowid),
          createCompanionCallback:
              ({
                required String noKk,
                required int tagId,
                Value<int> rowid = const Value.absent(),
              }) => KkTagsTableCompanion.insert(
                noKk: noKk,
                tagId: tagId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KkTagsTableTable, KkTagRow>(table),
                  $$KkTagsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({noKk = false, tagId = false}) {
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
                    if (noKk) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.noKk,
                        referencedTable: $$KkTagsTableTableReferences
                            ._noKkTable(db),
                        referencedColumn: $$KkTagsTableTableReferences
                            ._noKkTable(db)
                            .noKk,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$KkTagsTableTableReferences
                            ._tagIdTable(db),
                        referencedColumn: $$KkTagsTableTableReferences
                            ._tagIdTable(db)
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

typedef $$KkTagsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KkTagsTableTable,
      KkTagRow,
      $$KkTagsTableTableFilterComposer,
      $$KkTagsTableTableOrderingComposer,
      $$KkTagsTableTableAnnotationComposer,
      $$KkTagsTableTableCreateCompanionBuilder,
      $$KkTagsTableTableUpdateCompanionBuilder,
      (KkTagRow, $$KkTagsTableTableReferences),
      KkTagRow,
      PrefetchHooks Function({bool noKk, bool tagId})
    >;
typedef $$DocxTemplatesTableTableCreateCompanionBuilder =
    DocxTemplatesTableCompanion Function({
      Value<int> id,
      required String namaTemplate,
      Value<String> kategori,
      required String filePath,
      Value<String> placeholdersJson,
      Value<String> updatedAt,
    });
typedef $$DocxTemplatesTableTableUpdateCompanionBuilder =
    DocxTemplatesTableCompanion Function({
      Value<int> id,
      Value<String> namaTemplate,
      Value<String> kategori,
      Value<String> filePath,
      Value<String> placeholdersJson,
      Value<String> updatedAt,
    });

final class $$DocxTemplatesTableTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DocxTemplatesTableTable,
          DocxTemplateRow
        > {
  $$DocxTemplatesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$LogSuratTableTable, List<LogSuratRow>>
  _logSuratTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.logSuratTable,
    aliasName: 'docx_templates__id__log_surat__template_id',
  );

  $$LogSuratTableTableProcessedTableManager get logSuratTableRefs {
    final manager = $$LogSuratTableTableTableManager(
      $_db,
      $_db.logSuratTable,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_logSuratTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocxTemplatesTableTableFilterComposer
    extends Composer<_$AppDatabase, $DocxTemplatesTableTable> {
  $$DocxTemplatesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaTemplate => $composableBuilder(
    column: $table.namaTemplate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeholdersJson => $composableBuilder(
    column: $table.placeholdersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> logSuratTableRefs(
    Expression<bool> Function($$LogSuratTableTableFilterComposer f) f,
  ) {
    final $$LogSuratTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logSuratTable,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSuratTableTableFilterComposer(
            $db: $db,
            $table: $db.logSuratTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocxTemplatesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $DocxTemplatesTableTable> {
  $$DocxTemplatesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaTemplate => $composableBuilder(
    column: $table.namaTemplate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kategori => $composableBuilder(
    column: $table.kategori,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeholdersJson => $composableBuilder(
    column: $table.placeholdersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocxTemplatesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocxTemplatesTableTable> {
  $$DocxTemplatesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get namaTemplate => $composableBuilder(
    column: $table.namaTemplate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kategori =>
      $composableBuilder(column: $table.kategori, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get placeholdersJson => $composableBuilder(
    column: $table.placeholdersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> logSuratTableRefs<T extends Object>(
    Expression<T> Function($$LogSuratTableTableAnnotationComposer a) f,
  ) {
    final $$LogSuratTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.logSuratTable,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LogSuratTableTableAnnotationComposer(
            $db: $db,
            $table: $db.logSuratTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocxTemplatesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocxTemplatesTableTable,
          DocxTemplateRow,
          $$DocxTemplatesTableTableFilterComposer,
          $$DocxTemplatesTableTableOrderingComposer,
          $$DocxTemplatesTableTableAnnotationComposer,
          $$DocxTemplatesTableTableCreateCompanionBuilder,
          $$DocxTemplatesTableTableUpdateCompanionBuilder,
          (DocxTemplateRow, $$DocxTemplatesTableTableReferences),
          DocxTemplateRow,
          PrefetchHooks Function({bool logSuratTableRefs})
        > {
  $$DocxTemplatesTableTableTableManager(
    _$AppDatabase db,
    $DocxTemplatesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocxTemplatesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocxTemplatesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocxTemplatesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> namaTemplate = const Value.absent(),
                Value<String> kategori = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> placeholdersJson = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => DocxTemplatesTableCompanion(
                id: id,
                namaTemplate: namaTemplate,
                kategori: kategori,
                filePath: filePath,
                placeholdersJson: placeholdersJson,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String namaTemplate,
                Value<String> kategori = const Value.absent(),
                required String filePath,
                Value<String> placeholdersJson = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => DocxTemplatesTableCompanion.insert(
                id: id,
                namaTemplate: namaTemplate,
                kategori: kategori,
                filePath: filePath,
                placeholdersJson: placeholdersJson,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocxTemplatesTableTable, DocxTemplateRow>(table),
                  $$DocxTemplatesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({logSuratTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (logSuratTableRefs) db.logSuratTable,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (logSuratTableRefs)
                    await $_getPrefetchedDataByColumns<
                      DocxTemplateRow,
                      $DocxTemplatesTableTable,
                      LogSuratRow,
                      $LogSuratTableTable
                    >(
                      currentTable: table,
                      referencedTable: $$DocxTemplatesTableTableReferences
                          ._logSuratTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DocxTemplatesTableTableReferences(
                            db,
                            table,
                            p0,
                          ).logSuratTableRefs,
                      currentColumn: 'id',
                      referencedColumn: 'template_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DocxTemplatesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocxTemplatesTableTable,
      DocxTemplateRow,
      $$DocxTemplatesTableTableFilterComposer,
      $$DocxTemplatesTableTableOrderingComposer,
      $$DocxTemplatesTableTableAnnotationComposer,
      $$DocxTemplatesTableTableCreateCompanionBuilder,
      $$DocxTemplatesTableTableUpdateCompanionBuilder,
      (DocxTemplateRow, $$DocxTemplatesTableTableReferences),
      DocxTemplateRow,
      PrefetchHooks Function({bool logSuratTableRefs})
    >;
typedef $$LogSuratTableTableCreateCompanionBuilder =
    LogSuratTableCompanion Function({
      Value<int> id,
      required String nomorSurat,
      required int noUrut,
      required int tahunBuku,
      Value<int?> templateId,
      required String namaJenisSurat,
      Value<int?> wargaId,
      required String namaWargaSnapshot,
      Value<String> nikWargaSnapshot,
      Value<String> keperluan,
      required String tanggalTerbit,
      Value<String> createdAt,
    });
typedef $$LogSuratTableTableUpdateCompanionBuilder =
    LogSuratTableCompanion Function({
      Value<int> id,
      Value<String> nomorSurat,
      Value<int> noUrut,
      Value<int> tahunBuku,
      Value<int?> templateId,
      Value<String> namaJenisSurat,
      Value<int?> wargaId,
      Value<String> namaWargaSnapshot,
      Value<String> nikWargaSnapshot,
      Value<String> keperluan,
      Value<String> tanggalTerbit,
      Value<String> createdAt,
    });

final class $$LogSuratTableTableReferences
    extends BaseReferences<_$AppDatabase, $LogSuratTableTable, LogSuratRow> {
  $$LogSuratTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocxTemplatesTableTable _templateIdTable(_$AppDatabase db) => db
      .docxTemplatesTable
      .createAlias('log_surat__template_id__docx_templates__id');

  $$DocxTemplatesTableTableProcessedTableManager? get templateId {
    final $_column = $_itemColumn<int>('template_id');
    if ($_column == null) return null;
    final manager = $$DocxTemplatesTableTableTableManager(
      $_db,
      $_db.docxTemplatesTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WargaTableTable _wargaIdTable(_$AppDatabase db) =>
      db.wargaTable.createAlias('log_surat__warga_id__warga__id');

  $$WargaTableTableProcessedTableManager? get wargaId {
    final $_column = $_itemColumn<int>('warga_id');
    if ($_column == null) return null;
    final manager = $$WargaTableTableTableManager(
      $_db,
      $_db.wargaTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wargaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LogSuratTableTableFilterComposer
    extends Composer<_$AppDatabase, $LogSuratTableTable> {
  $$LogSuratTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nomorSurat => $composableBuilder(
    column: $table.nomorSurat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noUrut => $composableBuilder(
    column: $table.noUrut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tahunBuku => $composableBuilder(
    column: $table.tahunBuku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaJenisSurat => $composableBuilder(
    column: $table.namaJenisSurat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaWargaSnapshot => $composableBuilder(
    column: $table.namaWargaSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nikWargaSnapshot => $composableBuilder(
    column: $table.nikWargaSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keperluan => $composableBuilder(
    column: $table.keperluan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggalTerbit => $composableBuilder(
    column: $table.tanggalTerbit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocxTemplatesTableTableFilterComposer get templateId {
    final $$DocxTemplatesTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.docxTemplatesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocxTemplatesTableTableFilterComposer(
            $db: $db,
            $table: $db.docxTemplatesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WargaTableTableFilterComposer get wargaId {
    final $$WargaTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableFilterComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogSuratTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LogSuratTableTable> {
  $$LogSuratTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nomorSurat => $composableBuilder(
    column: $table.nomorSurat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noUrut => $composableBuilder(
    column: $table.noUrut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tahunBuku => $composableBuilder(
    column: $table.tahunBuku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaJenisSurat => $composableBuilder(
    column: $table.namaJenisSurat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaWargaSnapshot => $composableBuilder(
    column: $table.namaWargaSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nikWargaSnapshot => $composableBuilder(
    column: $table.nikWargaSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keperluan => $composableBuilder(
    column: $table.keperluan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggalTerbit => $composableBuilder(
    column: $table.tanggalTerbit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocxTemplatesTableTableOrderingComposer get templateId {
    final $$DocxTemplatesTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.docxTemplatesTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocxTemplatesTableTableOrderingComposer(
            $db: $db,
            $table: $db.docxTemplatesTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WargaTableTableOrderingComposer get wargaId {
    final $$WargaTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableOrderingComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogSuratTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LogSuratTableTable> {
  $$LogSuratTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nomorSurat => $composableBuilder(
    column: $table.nomorSurat,
    builder: (column) => column,
  );

  GeneratedColumn<int> get noUrut =>
      $composableBuilder(column: $table.noUrut, builder: (column) => column);

  GeneratedColumn<int> get tahunBuku =>
      $composableBuilder(column: $table.tahunBuku, builder: (column) => column);

  GeneratedColumn<String> get namaJenisSurat => $composableBuilder(
    column: $table.namaJenisSurat,
    builder: (column) => column,
  );

  GeneratedColumn<String> get namaWargaSnapshot => $composableBuilder(
    column: $table.namaWargaSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nikWargaSnapshot => $composableBuilder(
    column: $table.nikWargaSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get keperluan =>
      $composableBuilder(column: $table.keperluan, builder: (column) => column);

  GeneratedColumn<String> get tanggalTerbit => $composableBuilder(
    column: $table.tanggalTerbit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DocxTemplatesTableTableAnnotationComposer get templateId {
    final $$DocxTemplatesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.templateId,
          referencedTable: $db.docxTemplatesTable,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DocxTemplatesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.docxTemplatesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$WargaTableTableAnnotationComposer get wargaId {
    final $$WargaTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableAnnotationComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LogSuratTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LogSuratTableTable,
          LogSuratRow,
          $$LogSuratTableTableFilterComposer,
          $$LogSuratTableTableOrderingComposer,
          $$LogSuratTableTableAnnotationComposer,
          $$LogSuratTableTableCreateCompanionBuilder,
          $$LogSuratTableTableUpdateCompanionBuilder,
          (LogSuratRow, $$LogSuratTableTableReferences),
          LogSuratRow,
          PrefetchHooks Function({bool templateId, bool wargaId})
        > {
  $$LogSuratTableTableTableManager(_$AppDatabase db, $LogSuratTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LogSuratTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LogSuratTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LogSuratTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nomorSurat = const Value.absent(),
                Value<int> noUrut = const Value.absent(),
                Value<int> tahunBuku = const Value.absent(),
                Value<int?> templateId = const Value.absent(),
                Value<String> namaJenisSurat = const Value.absent(),
                Value<int?> wargaId = const Value.absent(),
                Value<String> namaWargaSnapshot = const Value.absent(),
                Value<String> nikWargaSnapshot = const Value.absent(),
                Value<String> keperluan = const Value.absent(),
                Value<String> tanggalTerbit = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
              }) => LogSuratTableCompanion(
                id: id,
                nomorSurat: nomorSurat,
                noUrut: noUrut,
                tahunBuku: tahunBuku,
                templateId: templateId,
                namaJenisSurat: namaJenisSurat,
                wargaId: wargaId,
                namaWargaSnapshot: namaWargaSnapshot,
                nikWargaSnapshot: nikWargaSnapshot,
                keperluan: keperluan,
                tanggalTerbit: tanggalTerbit,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nomorSurat,
                required int noUrut,
                required int tahunBuku,
                Value<int?> templateId = const Value.absent(),
                required String namaJenisSurat,
                Value<int?> wargaId = const Value.absent(),
                required String namaWargaSnapshot,
                Value<String> nikWargaSnapshot = const Value.absent(),
                Value<String> keperluan = const Value.absent(),
                required String tanggalTerbit,
                Value<String> createdAt = const Value.absent(),
              }) => LogSuratTableCompanion.insert(
                id: id,
                nomorSurat: nomorSurat,
                noUrut: noUrut,
                tahunBuku: tahunBuku,
                templateId: templateId,
                namaJenisSurat: namaJenisSurat,
                wargaId: wargaId,
                namaWargaSnapshot: namaWargaSnapshot,
                nikWargaSnapshot: nikWargaSnapshot,
                keperluan: keperluan,
                tanggalTerbit: tanggalTerbit,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LogSuratTableTable, LogSuratRow>(table),
                  $$LogSuratTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({templateId = false, wargaId = false}) {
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
                    if (templateId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.templateId,
                        referencedTable: $$LogSuratTableTableReferences
                            ._templateIdTable(db),
                        referencedColumn: $$LogSuratTableTableReferences
                            ._templateIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (wargaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wargaId,
                        referencedTable: $$LogSuratTableTableReferences
                            ._wargaIdTable(db),
                        referencedColumn: $$LogSuratTableTableReferences
                            ._wargaIdTable(db)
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

typedef $$LogSuratTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LogSuratTableTable,
      LogSuratRow,
      $$LogSuratTableTableFilterComposer,
      $$LogSuratTableTableOrderingComposer,
      $$LogSuratTableTableAnnotationComposer,
      $$LogSuratTableTableCreateCompanionBuilder,
      $$LogSuratTableTableUpdateCompanionBuilder,
      (LogSuratRow, $$LogSuratTableTableReferences),
      LogSuratRow,
      PrefetchHooks Function({bool templateId, bool wargaId})
    >;
typedef $$ObjekPbbTableTableCreateCompanionBuilder =
    ObjekPbbTableCompanion Function({
      Value<int> id,
      required String nop,
      Value<String> nib,
      Value<String> alamatObjek,
      Value<String> rt,
      Value<String> rw,
      Value<double> luasTanah,
      Value<double> luasBangunan,
      Value<String> jenisTanah,
      Value<int?> pemilikWargaId,
      Value<String> namaPemilik,
      Value<String> alamatPemilik,
      Value<int?> penerimaWargaId,
      Value<String> namaPenerima,
      Value<String> alamatPenerima,
      Value<String> noTeleponPenerima,
      Value<String> statusObjek,
      Value<String?> indukNop,
      Value<String> catatan,
      Value<String> createdAt,
      Value<String> updatedAt,
    });
typedef $$ObjekPbbTableTableUpdateCompanionBuilder =
    ObjekPbbTableCompanion Function({
      Value<int> id,
      Value<String> nop,
      Value<String> nib,
      Value<String> alamatObjek,
      Value<String> rt,
      Value<String> rw,
      Value<double> luasTanah,
      Value<double> luasBangunan,
      Value<String> jenisTanah,
      Value<int?> pemilikWargaId,
      Value<String> namaPemilik,
      Value<String> alamatPemilik,
      Value<int?> penerimaWargaId,
      Value<String> namaPenerima,
      Value<String> alamatPenerima,
      Value<String> noTeleponPenerima,
      Value<String> statusObjek,
      Value<String?> indukNop,
      Value<String> catatan,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

final class $$ObjekPbbTableTableReferences
    extends BaseReferences<_$AppDatabase, $ObjekPbbTableTable, ObjekPbbRow> {
  $$ObjekPbbTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WargaTableTable _pemilikWargaIdTable(_$AppDatabase db) =>
      db.wargaTable.createAlias('objek_pbb__pemilik_warga_id__warga__id');

  $$WargaTableTableProcessedTableManager? get pemilikWargaId {
    final $_column = $_itemColumn<int>('pemilik_warga_id');
    if ($_column == null) return null;
    final manager = $$WargaTableTableTableManager(
      $_db,
      $_db.wargaTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pemilikWargaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WargaTableTable _penerimaWargaIdTable(_$AppDatabase db) =>
      db.wargaTable.createAlias('objek_pbb__penerima_warga_id__warga__id');

  $$WargaTableTableProcessedTableManager? get penerimaWargaId {
    final $_column = $_itemColumn<int>('penerima_warga_id');
    if ($_column == null) return null;
    final manager = $$WargaTableTableTableManager(
      $_db,
      $_db.wargaTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_penerimaWargaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SpptTahunanTableTable, List<SpptTahunanRow>>
  _spptTahunanTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.spptTahunanTable,
    aliasName: 'objek_pbb__id__sppt_tahunan__objek_id',
  );

  $$SpptTahunanTableTableProcessedTableManager get spptTahunanTableRefs {
    final manager = $$SpptTahunanTableTableTableManager(
      $_db,
      $_db.spptTahunanTable,
    ).filter((f) => f.objekId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _spptTahunanTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ObjekPbbTableTableFilterComposer
    extends Composer<_$AppDatabase, $ObjekPbbTableTable> {
  $$ObjekPbbTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nop => $composableBuilder(
    column: $table.nop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nib => $composableBuilder(
    column: $table.nib,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamatObjek => $composableBuilder(
    column: $table.alamatObjek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rt => $composableBuilder(
    column: $table.rt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rw => $composableBuilder(
    column: $table.rw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get luasTanah => $composableBuilder(
    column: $table.luasTanah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get luasBangunan => $composableBuilder(
    column: $table.luasBangunan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jenisTanah => $composableBuilder(
    column: $table.jenisTanah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaPemilik => $composableBuilder(
    column: $table.namaPemilik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamatPemilik => $composableBuilder(
    column: $table.alamatPemilik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaPenerima => $composableBuilder(
    column: $table.namaPenerima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alamatPenerima => $composableBuilder(
    column: $table.alamatPenerima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get noTeleponPenerima => $composableBuilder(
    column: $table.noTeleponPenerima,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusObjek => $composableBuilder(
    column: $table.statusObjek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get indukNop => $composableBuilder(
    column: $table.indukNop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WargaTableTableFilterComposer get pemilikWargaId {
    final $$WargaTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pemilikWargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableFilterComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WargaTableTableFilterComposer get penerimaWargaId {
    final $$WargaTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.penerimaWargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableFilterComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> spptTahunanTableRefs(
    Expression<bool> Function($$SpptTahunanTableTableFilterComposer f) f,
  ) {
    final $$SpptTahunanTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.spptTahunanTable,
      getReferencedColumn: (t) => t.objekId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpptTahunanTableTableFilterComposer(
            $db: $db,
            $table: $db.spptTahunanTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ObjekPbbTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ObjekPbbTableTable> {
  $$ObjekPbbTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nop => $composableBuilder(
    column: $table.nop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nib => $composableBuilder(
    column: $table.nib,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamatObjek => $composableBuilder(
    column: $table.alamatObjek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rt => $composableBuilder(
    column: $table.rt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rw => $composableBuilder(
    column: $table.rw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get luasTanah => $composableBuilder(
    column: $table.luasTanah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get luasBangunan => $composableBuilder(
    column: $table.luasBangunan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jenisTanah => $composableBuilder(
    column: $table.jenisTanah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaPemilik => $composableBuilder(
    column: $table.namaPemilik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamatPemilik => $composableBuilder(
    column: $table.alamatPemilik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaPenerima => $composableBuilder(
    column: $table.namaPenerima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alamatPenerima => $composableBuilder(
    column: $table.alamatPenerima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get noTeleponPenerima => $composableBuilder(
    column: $table.noTeleponPenerima,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusObjek => $composableBuilder(
    column: $table.statusObjek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get indukNop => $composableBuilder(
    column: $table.indukNop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catatan => $composableBuilder(
    column: $table.catatan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WargaTableTableOrderingComposer get pemilikWargaId {
    final $$WargaTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pemilikWargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableOrderingComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WargaTableTableOrderingComposer get penerimaWargaId {
    final $$WargaTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.penerimaWargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableOrderingComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObjekPbbTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ObjekPbbTableTable> {
  $$ObjekPbbTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nop =>
      $composableBuilder(column: $table.nop, builder: (column) => column);

  GeneratedColumn<String> get nib =>
      $composableBuilder(column: $table.nib, builder: (column) => column);

  GeneratedColumn<String> get alamatObjek => $composableBuilder(
    column: $table.alamatObjek,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rt =>
      $composableBuilder(column: $table.rt, builder: (column) => column);

  GeneratedColumn<String> get rw =>
      $composableBuilder(column: $table.rw, builder: (column) => column);

  GeneratedColumn<double> get luasTanah =>
      $composableBuilder(column: $table.luasTanah, builder: (column) => column);

  GeneratedColumn<double> get luasBangunan => $composableBuilder(
    column: $table.luasBangunan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get jenisTanah => $composableBuilder(
    column: $table.jenisTanah,
    builder: (column) => column,
  );

  GeneratedColumn<String> get namaPemilik => $composableBuilder(
    column: $table.namaPemilik,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alamatPemilik => $composableBuilder(
    column: $table.alamatPemilik,
    builder: (column) => column,
  );

  GeneratedColumn<String> get namaPenerima => $composableBuilder(
    column: $table.namaPenerima,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alamatPenerima => $composableBuilder(
    column: $table.alamatPenerima,
    builder: (column) => column,
  );

  GeneratedColumn<String> get noTeleponPenerima => $composableBuilder(
    column: $table.noTeleponPenerima,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusObjek => $composableBuilder(
    column: $table.statusObjek,
    builder: (column) => column,
  );

  GeneratedColumn<String> get indukNop =>
      $composableBuilder(column: $table.indukNop, builder: (column) => column);

  GeneratedColumn<String> get catatan =>
      $composableBuilder(column: $table.catatan, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$WargaTableTableAnnotationComposer get pemilikWargaId {
    final $$WargaTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pemilikWargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableAnnotationComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WargaTableTableAnnotationComposer get penerimaWargaId {
    final $$WargaTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.penerimaWargaId,
      referencedTable: $db.wargaTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WargaTableTableAnnotationComposer(
            $db: $db,
            $table: $db.wargaTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> spptTahunanTableRefs<T extends Object>(
    Expression<T> Function($$SpptTahunanTableTableAnnotationComposer a) f,
  ) {
    final $$SpptTahunanTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.spptTahunanTable,
      getReferencedColumn: (t) => t.objekId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpptTahunanTableTableAnnotationComposer(
            $db: $db,
            $table: $db.spptTahunanTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ObjekPbbTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ObjekPbbTableTable,
          ObjekPbbRow,
          $$ObjekPbbTableTableFilterComposer,
          $$ObjekPbbTableTableOrderingComposer,
          $$ObjekPbbTableTableAnnotationComposer,
          $$ObjekPbbTableTableCreateCompanionBuilder,
          $$ObjekPbbTableTableUpdateCompanionBuilder,
          (ObjekPbbRow, $$ObjekPbbTableTableReferences),
          ObjekPbbRow,
          PrefetchHooks Function({
            bool pemilikWargaId,
            bool penerimaWargaId,
            bool spptTahunanTableRefs,
          })
        > {
  $$ObjekPbbTableTableTableManager(_$AppDatabase db, $ObjekPbbTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObjekPbbTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObjekPbbTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ObjekPbbTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nop = const Value.absent(),
                Value<String> nib = const Value.absent(),
                Value<String> alamatObjek = const Value.absent(),
                Value<String> rt = const Value.absent(),
                Value<String> rw = const Value.absent(),
                Value<double> luasTanah = const Value.absent(),
                Value<double> luasBangunan = const Value.absent(),
                Value<String> jenisTanah = const Value.absent(),
                Value<int?> pemilikWargaId = const Value.absent(),
                Value<String> namaPemilik = const Value.absent(),
                Value<String> alamatPemilik = const Value.absent(),
                Value<int?> penerimaWargaId = const Value.absent(),
                Value<String> namaPenerima = const Value.absent(),
                Value<String> alamatPenerima = const Value.absent(),
                Value<String> noTeleponPenerima = const Value.absent(),
                Value<String> statusObjek = const Value.absent(),
                Value<String?> indukNop = const Value.absent(),
                Value<String> catatan = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => ObjekPbbTableCompanion(
                id: id,
                nop: nop,
                nib: nib,
                alamatObjek: alamatObjek,
                rt: rt,
                rw: rw,
                luasTanah: luasTanah,
                luasBangunan: luasBangunan,
                jenisTanah: jenisTanah,
                pemilikWargaId: pemilikWargaId,
                namaPemilik: namaPemilik,
                alamatPemilik: alamatPemilik,
                penerimaWargaId: penerimaWargaId,
                namaPenerima: namaPenerima,
                alamatPenerima: alamatPenerima,
                noTeleponPenerima: noTeleponPenerima,
                statusObjek: statusObjek,
                indukNop: indukNop,
                catatan: catatan,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nop,
                Value<String> nib = const Value.absent(),
                Value<String> alamatObjek = const Value.absent(),
                Value<String> rt = const Value.absent(),
                Value<String> rw = const Value.absent(),
                Value<double> luasTanah = const Value.absent(),
                Value<double> luasBangunan = const Value.absent(),
                Value<String> jenisTanah = const Value.absent(),
                Value<int?> pemilikWargaId = const Value.absent(),
                Value<String> namaPemilik = const Value.absent(),
                Value<String> alamatPemilik = const Value.absent(),
                Value<int?> penerimaWargaId = const Value.absent(),
                Value<String> namaPenerima = const Value.absent(),
                Value<String> alamatPenerima = const Value.absent(),
                Value<String> noTeleponPenerima = const Value.absent(),
                Value<String> statusObjek = const Value.absent(),
                Value<String?> indukNop = const Value.absent(),
                Value<String> catatan = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => ObjekPbbTableCompanion.insert(
                id: id,
                nop: nop,
                nib: nib,
                alamatObjek: alamatObjek,
                rt: rt,
                rw: rw,
                luasTanah: luasTanah,
                luasBangunan: luasBangunan,
                jenisTanah: jenisTanah,
                pemilikWargaId: pemilikWargaId,
                namaPemilik: namaPemilik,
                alamatPemilik: alamatPemilik,
                penerimaWargaId: penerimaWargaId,
                namaPenerima: namaPenerima,
                alamatPenerima: alamatPenerima,
                noTeleponPenerima: noTeleponPenerima,
                statusObjek: statusObjek,
                indukNop: indukNop,
                catatan: catatan,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ObjekPbbTableTable, ObjekPbbRow>(table),
                  $$ObjekPbbTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                pemilikWargaId = false,
                penerimaWargaId = false,
                spptTahunanTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (spptTahunanTableRefs) db.spptTahunanTable,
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
                        if (pemilikWargaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pemilikWargaId,
                            referencedTable: $$ObjekPbbTableTableReferences
                                ._pemilikWargaIdTable(db),
                            referencedColumn: $$ObjekPbbTableTableReferences
                                ._pemilikWargaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (penerimaWargaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.penerimaWargaId,
                            referencedTable: $$ObjekPbbTableTableReferences
                                ._penerimaWargaIdTable(db),
                            referencedColumn: $$ObjekPbbTableTableReferences
                                ._penerimaWargaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (spptTahunanTableRefs)
                        await $_getPrefetchedDataByColumns<
                          ObjekPbbRow,
                          $ObjekPbbTableTable,
                          SpptTahunanRow,
                          $SpptTahunanTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$ObjekPbbTableTableReferences
                              ._spptTahunanTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ObjekPbbTableTableReferences(
                                db,
                                table,
                                p0,
                              ).spptTahunanTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'objek_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ObjekPbbTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ObjekPbbTableTable,
      ObjekPbbRow,
      $$ObjekPbbTableTableFilterComposer,
      $$ObjekPbbTableTableOrderingComposer,
      $$ObjekPbbTableTableAnnotationComposer,
      $$ObjekPbbTableTableCreateCompanionBuilder,
      $$ObjekPbbTableTableUpdateCompanionBuilder,
      (ObjekPbbRow, $$ObjekPbbTableTableReferences),
      ObjekPbbRow,
      PrefetchHooks Function({
        bool pemilikWargaId,
        bool penerimaWargaId,
        bool spptTahunanTableRefs,
      })
    >;
typedef $$SpptTahunanTableTableCreateCompanionBuilder =
    SpptTahunanTableCompanion Function({
      Value<int> id,
      required int objekId,
      required int tahunPajak,
      Value<String> statusDistribusi,
      Value<String?> tanggalDibagikan,
      Value<String> diterimaOleh,
      Value<String> keterangan,
      Value<String> updatedAt,
    });
typedef $$SpptTahunanTableTableUpdateCompanionBuilder =
    SpptTahunanTableCompanion Function({
      Value<int> id,
      Value<int> objekId,
      Value<int> tahunPajak,
      Value<String> statusDistribusi,
      Value<String?> tanggalDibagikan,
      Value<String> diterimaOleh,
      Value<String> keterangan,
      Value<String> updatedAt,
    });

final class $$SpptTahunanTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $SpptTahunanTableTable, SpptTahunanRow> {
  $$SpptTahunanTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ObjekPbbTableTable _objekIdTable(_$AppDatabase db) =>
      db.objekPbbTable.createAlias('sppt_tahunan__objek_id__objek_pbb__id');

  $$ObjekPbbTableTableProcessedTableManager get objekId {
    final $_column = $_itemColumn<int>('objek_id')!;

    final manager = $$ObjekPbbTableTableTableManager(
      $_db,
      $_db.objekPbbTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_objekIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SpptTahunanTableTableFilterComposer
    extends Composer<_$AppDatabase, $SpptTahunanTableTable> {
  $$SpptTahunanTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tahunPajak => $composableBuilder(
    column: $table.tahunPajak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusDistribusi => $composableBuilder(
    column: $table.statusDistribusi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tanggalDibagikan => $composableBuilder(
    column: $table.tanggalDibagikan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diterimaOleh => $composableBuilder(
    column: $table.diterimaOleh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ObjekPbbTableTableFilterComposer get objekId {
    final $$ObjekPbbTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.objekId,
      referencedTable: $db.objekPbbTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObjekPbbTableTableFilterComposer(
            $db: $db,
            $table: $db.objekPbbTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpptTahunanTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SpptTahunanTableTable> {
  $$SpptTahunanTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tahunPajak => $composableBuilder(
    column: $table.tahunPajak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusDistribusi => $composableBuilder(
    column: $table.statusDistribusi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tanggalDibagikan => $composableBuilder(
    column: $table.tanggalDibagikan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diterimaOleh => $composableBuilder(
    column: $table.diterimaOleh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ObjekPbbTableTableOrderingComposer get objekId {
    final $$ObjekPbbTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.objekId,
      referencedTable: $db.objekPbbTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObjekPbbTableTableOrderingComposer(
            $db: $db,
            $table: $db.objekPbbTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpptTahunanTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SpptTahunanTableTable> {
  $$SpptTahunanTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get tahunPajak => $composableBuilder(
    column: $table.tahunPajak,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusDistribusi => $composableBuilder(
    column: $table.statusDistribusi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tanggalDibagikan => $composableBuilder(
    column: $table.tanggalDibagikan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get diterimaOleh => $composableBuilder(
    column: $table.diterimaOleh,
    builder: (column) => column,
  );

  GeneratedColumn<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ObjekPbbTableTableAnnotationComposer get objekId {
    final $$ObjekPbbTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.objekId,
      referencedTable: $db.objekPbbTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObjekPbbTableTableAnnotationComposer(
            $db: $db,
            $table: $db.objekPbbTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SpptTahunanTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SpptTahunanTableTable,
          SpptTahunanRow,
          $$SpptTahunanTableTableFilterComposer,
          $$SpptTahunanTableTableOrderingComposer,
          $$SpptTahunanTableTableAnnotationComposer,
          $$SpptTahunanTableTableCreateCompanionBuilder,
          $$SpptTahunanTableTableUpdateCompanionBuilder,
          (SpptTahunanRow, $$SpptTahunanTableTableReferences),
          SpptTahunanRow,
          PrefetchHooks Function({bool objekId})
        > {
  $$SpptTahunanTableTableTableManager(
    _$AppDatabase db,
    $SpptTahunanTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpptTahunanTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpptTahunanTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpptTahunanTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> objekId = const Value.absent(),
                Value<int> tahunPajak = const Value.absent(),
                Value<String> statusDistribusi = const Value.absent(),
                Value<String?> tanggalDibagikan = const Value.absent(),
                Value<String> diterimaOleh = const Value.absent(),
                Value<String> keterangan = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => SpptTahunanTableCompanion(
                id: id,
                objekId: objekId,
                tahunPajak: tahunPajak,
                statusDistribusi: statusDistribusi,
                tanggalDibagikan: tanggalDibagikan,
                diterimaOleh: diterimaOleh,
                keterangan: keterangan,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int objekId,
                required int tahunPajak,
                Value<String> statusDistribusi = const Value.absent(),
                Value<String?> tanggalDibagikan = const Value.absent(),
                Value<String> diterimaOleh = const Value.absent(),
                Value<String> keterangan = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => SpptTahunanTableCompanion.insert(
                id: id,
                objekId: objekId,
                tahunPajak: tahunPajak,
                statusDistribusi: statusDistribusi,
                tanggalDibagikan: tanggalDibagikan,
                diterimaOleh: diterimaOleh,
                keterangan: keterangan,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpptTahunanTableTable, SpptTahunanRow>(table),
                  $$SpptTahunanTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({objekId = false}) {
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
                    if (objekId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.objekId,
                        referencedTable: $$SpptTahunanTableTableReferences
                            ._objekIdTable(db),
                        referencedColumn: $$SpptTahunanTableTableReferences
                            ._objekIdTable(db)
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

typedef $$SpptTahunanTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SpptTahunanTableTable,
      SpptTahunanRow,
      $$SpptTahunanTableTableFilterComposer,
      $$SpptTahunanTableTableOrderingComposer,
      $$SpptTahunanTableTableAnnotationComposer,
      $$SpptTahunanTableTableCreateCompanionBuilder,
      $$SpptTahunanTableTableUpdateCompanionBuilder,
      (SpptTahunanRow, $$SpptTahunanTableTableReferences),
      SpptTahunanRow,
      PrefetchHooks Function({bool objekId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$KartuKeluargaTableTableTableManager get kartuKeluargaTable =>
      $$KartuKeluargaTableTableTableManager(_db, _db.kartuKeluargaTable);
  $$WargaTableTableTableManager get wargaTable =>
      $$WargaTableTableTableManager(_db, _db.wargaTable);
  $$LogMutasiTableTableTableManager get logMutasiTable =>
      $$LogMutasiTableTableTableManager(_db, _db.logMutasiTable);
  $$TagsTableTableTableManager get tagsTable =>
      $$TagsTableTableTableManager(_db, _db.tagsTable);
  $$WargaTagsTableTableTableManager get wargaTagsTable =>
      $$WargaTagsTableTableTableManager(_db, _db.wargaTagsTable);
  $$KkTagsTableTableTableManager get kkTagsTable =>
      $$KkTagsTableTableTableManager(_db, _db.kkTagsTable);
  $$DocxTemplatesTableTableTableManager get docxTemplatesTable =>
      $$DocxTemplatesTableTableTableManager(_db, _db.docxTemplatesTable);
  $$LogSuratTableTableTableManager get logSuratTable =>
      $$LogSuratTableTableTableManager(_db, _db.logSuratTable);
  $$ObjekPbbTableTableTableManager get objekPbbTable =>
      $$ObjekPbbTableTableTableManager(_db, _db.objekPbbTable);
  $$SpptTahunanTableTableTableManager get spptTahunanTable =>
      $$SpptTahunanTableTableTableManager(_db, _db.spptTahunanTable);
}
