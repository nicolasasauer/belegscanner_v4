// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'datenbank.dart';

// ignore_for_file: type=lint
class ReceiptFts extends Table
    with
        TableInfo<ReceiptFts, ReceiptFt>,
        VirtualTableInfo<ReceiptFts, ReceiptFt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  ReceiptFts(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _marktMeta = const VerificationMeta('markt');
  late final GeneratedColumn<String> markt = GeneratedColumn<String>(
    'markt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _positionenMeta = const VerificationMeta(
    'positionen',
  );
  late final GeneratedColumn<String> positionen = GeneratedColumn<String>(
    'positionen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  static const VerificationMeta _kommentarMeta = const VerificationMeta(
    'kommentar',
  );
  late final GeneratedColumn<String> kommentar = GeneratedColumn<String>(
    'kommentar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [markt, positionen, kommentar];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipt_fts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptFt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('markt')) {
      context.handle(
        _marktMeta,
        markt.isAcceptableOrUnknown(data['markt']!, _marktMeta),
      );
    } else if (isInserting) {
      context.missing(_marktMeta);
    }
    if (data.containsKey('positionen')) {
      context.handle(
        _positionenMeta,
        positionen.isAcceptableOrUnknown(data['positionen']!, _positionenMeta),
      );
    } else if (isInserting) {
      context.missing(_positionenMeta);
    }
    if (data.containsKey('kommentar')) {
      context.handle(
        _kommentarMeta,
        kommentar.isAcceptableOrUnknown(data['kommentar']!, _kommentarMeta),
      );
    } else if (isInserting) {
      context.missing(_kommentarMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  ReceiptFt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptFt(
      markt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}markt'],
      )!,
      positionen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}positionen'],
      )!,
      kommentar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kommentar'],
      )!,
    );
  }

  @override
  ReceiptFts createAlias(String alias) {
    return ReceiptFts(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
  @override
  String get moduleAndArgs =>
      'fts5(markt, positionen, kommentar, tokenize = \'unicode61 remove_diacritics 2\')';
}

class ReceiptFt extends DataClass implements Insertable<ReceiptFt> {
  final String markt;
  final String positionen;
  final String kommentar;
  const ReceiptFt({
    required this.markt,
    required this.positionen,
    required this.kommentar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['markt'] = Variable<String>(markt);
    map['positionen'] = Variable<String>(positionen);
    map['kommentar'] = Variable<String>(kommentar);
    return map;
  }

  ReceiptFtsCompanion toCompanion(bool nullToAbsent) {
    return ReceiptFtsCompanion(
      markt: Value(markt),
      positionen: Value(positionen),
      kommentar: Value(kommentar),
    );
  }

  factory ReceiptFt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptFt(
      markt: serializer.fromJson<String>(json['markt']),
      positionen: serializer.fromJson<String>(json['positionen']),
      kommentar: serializer.fromJson<String>(json['kommentar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'markt': serializer.toJson<String>(markt),
      'positionen': serializer.toJson<String>(positionen),
      'kommentar': serializer.toJson<String>(kommentar),
    };
  }

  ReceiptFt copyWith({String? markt, String? positionen, String? kommentar}) =>
      ReceiptFt(
        markt: markt ?? this.markt,
        positionen: positionen ?? this.positionen,
        kommentar: kommentar ?? this.kommentar,
      );
  ReceiptFt copyWithCompanion(ReceiptFtsCompanion data) {
    return ReceiptFt(
      markt: data.markt.present ? data.markt.value : this.markt,
      positionen: data.positionen.present
          ? data.positionen.value
          : this.positionen,
      kommentar: data.kommentar.present ? data.kommentar.value : this.kommentar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptFt(')
          ..write('markt: $markt, ')
          ..write('positionen: $positionen, ')
          ..write('kommentar: $kommentar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(markt, positionen, kommentar);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptFt &&
          other.markt == this.markt &&
          other.positionen == this.positionen &&
          other.kommentar == this.kommentar);
}

class ReceiptFtsCompanion extends UpdateCompanion<ReceiptFt> {
  final Value<String> markt;
  final Value<String> positionen;
  final Value<String> kommentar;
  final Value<int> rowid;
  const ReceiptFtsCompanion({
    this.markt = const Value.absent(),
    this.positionen = const Value.absent(),
    this.kommentar = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceiptFtsCompanion.insert({
    required String markt,
    required String positionen,
    required String kommentar,
    this.rowid = const Value.absent(),
  }) : markt = Value(markt),
       positionen = Value(positionen),
       kommentar = Value(kommentar);
  static Insertable<ReceiptFt> custom({
    Expression<String>? markt,
    Expression<String>? positionen,
    Expression<String>? kommentar,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (markt != null) 'markt': markt,
      if (positionen != null) 'positionen': positionen,
      if (kommentar != null) 'kommentar': kommentar,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceiptFtsCompanion copyWith({
    Value<String>? markt,
    Value<String>? positionen,
    Value<String>? kommentar,
    Value<int>? rowid,
  }) {
    return ReceiptFtsCompanion(
      markt: markt ?? this.markt,
      positionen: positionen ?? this.positionen,
      kommentar: kommentar ?? this.kommentar,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (markt.present) {
      map['markt'] = Variable<String>(markt.value);
    }
    if (positionen.present) {
      map['positionen'] = Variable<String>(positionen.value);
    }
    if (kommentar.present) {
      map['kommentar'] = Variable<String>(kommentar.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptFtsCompanion(')
          ..write('markt: $markt, ')
          ..write('positionen: $positionen, ')
          ..write('kommentar: $kommentar, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoresTable extends Stores with TableInfo<$StoresTable, StoreZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoresTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _chainMeta = const VerificationMeta('chain');
  @override
  late final GeneratedColumn<String> chain = GeneratedColumn<String>(
    'chain',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, chain, name, address];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoreZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('chain')) {
      context.handle(
        _chainMeta,
        chain.isAcceptableOrUnknown(data['chain']!, _chainMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoreZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      chain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chain'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
    );
  }

  @override
  $StoresTable createAlias(String alias) {
    return $StoresTable(attachedDatabase, alias);
  }
}

class StoreZeile extends DataClass implements Insertable<StoreZeile> {
  final int id;
  final String? chain;
  final String name;
  final String? address;
  const StoreZeile({
    required this.id,
    this.chain,
    required this.name,
    this.address,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || chain != null) {
      map['chain'] = Variable<String>(chain);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    return map;
  }

  StoresCompanion toCompanion(bool nullToAbsent) {
    return StoresCompanion(
      id: Value(id),
      chain: chain == null && nullToAbsent
          ? const Value.absent()
          : Value(chain),
      name: Value(name),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
    );
  }

  factory StoreZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreZeile(
      id: serializer.fromJson<int>(json['id']),
      chain: serializer.fromJson<String?>(json['chain']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String?>(json['address']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'chain': serializer.toJson<String?>(chain),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String?>(address),
    };
  }

  StoreZeile copyWith({
    int? id,
    Value<String?> chain = const Value.absent(),
    String? name,
    Value<String?> address = const Value.absent(),
  }) => StoreZeile(
    id: id ?? this.id,
    chain: chain.present ? chain.value : this.chain,
    name: name ?? this.name,
    address: address.present ? address.value : this.address,
  );
  StoreZeile copyWithCompanion(StoresCompanion data) {
    return StoreZeile(
      id: data.id.present ? data.id.value : this.id,
      chain: data.chain.present ? data.chain.value : this.chain,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreZeile(')
          ..write('id: $id, ')
          ..write('chain: $chain, ')
          ..write('name: $name, ')
          ..write('address: $address')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, chain, name, address);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreZeile &&
          other.id == this.id &&
          other.chain == this.chain &&
          other.name == this.name &&
          other.address == this.address);
}

class StoresCompanion extends UpdateCompanion<StoreZeile> {
  final Value<int> id;
  final Value<String?> chain;
  final Value<String> name;
  final Value<String?> address;
  const StoresCompanion({
    this.id = const Value.absent(),
    this.chain = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
  });
  StoresCompanion.insert({
    this.id = const Value.absent(),
    this.chain = const Value.absent(),
    required String name,
    this.address = const Value.absent(),
  }) : name = Value(name);
  static Insertable<StoreZeile> custom({
    Expression<int>? id,
    Expression<String>? chain,
    Expression<String>? name,
    Expression<String>? address,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (chain != null) 'chain': chain,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
    });
  }

  StoresCompanion copyWith({
    Value<int>? id,
    Value<String?>? chain,
    Value<String>? name,
    Value<String?>? address,
  }) {
    return StoresCompanion(
      id: id ?? this.id,
      chain: chain ?? this.chain,
      name: name ?? this.name,
      address: address ?? this.address,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (chain.present) {
      map['chain'] = Variable<String>(chain.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoresCompanion(')
          ..write('id: $id, ')
          ..write('chain: $chain, ')
          ..write('name: $name, ')
          ..write('address: $address')
          ..write(')'))
        .toString();
  }
}

class $ReceiptsTable extends Receipts
    with TableInfo<$ReceiptsTable, ReceiptZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BelegQuelle, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('photo'),
      ).withConverter<BelegQuelle>($ReceiptsTable.$convertersource);
  @override
  late final GeneratedColumnWithTypeConverter<BelegStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('queued'),
      ).withConverter<BelegStatus>($ReceiptsTable.$converterstatus);
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<int> storeId = GeneratedColumn<int>(
    'store_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES store (id)',
    ),
  );
  static const VerificationMeta _storeRawMeta = const VerificationMeta(
    'storeRaw',
  );
  @override
  late final GeneratedColumn<String> storeRaw = GeneratedColumn<String>(
    'store_raw',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta(
    'purchasedAt',
  );
  @override
  late final GeneratedColumn<DateTime> purchasedAt = GeneratedColumn<DateTime>(
    'purchased_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EUR'),
  );
  static const VerificationMeta _totalCentsMeta = const VerificationMeta(
    'totalCents',
  );
  @override
  late final GeneratedColumn<int> totalCents = GeneratedColumn<int>(
    'total_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paidCentsMeta = const VerificationMeta(
    'paidCents',
  );
  @override
  late final GeneratedColumn<int> paidCents = GeneratedColumn<int>(
    'paid_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeExtractionIdMeta =
      const VerificationMeta('activeExtractionId');
  @override
  late final GeneratedColumn<int> activeExtractionId = GeneratedColumn<int>(
    'active_extraction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checksSummaryMeta = const VerificationMeta(
    'checksSummary',
  );
  @override
  late final GeneratedColumn<String> checksSummary = GeneratedColumn<String>(
    'checks_summary',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedAtMeta = const VerificationMeta(
    'verifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> verifiedAt = GeneratedColumn<DateTime>(
    'verified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commentMeta = const VerificationMeta(
    'comment',
  );
  @override
  late final GeneratedColumn<String> comment = GeneratedColumn<String>(
    'comment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _warrantyUntilMeta = const VerificationMeta(
    'warrantyUntil',
  );
  @override
  late final GeneratedColumn<DateTime> warrantyUntil =
      GeneratedColumn<DateTime>(
        'warranty_until',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    source,
    status,
    storeId,
    storeRaw,
    purchasedAt,
    currency,
    totalCents,
    paidCents,
    paymentMethod,
    activeExtractionId,
    checksSummary,
    verifiedAt,
    comment,
    tags,
    warrantyUntil,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipt';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    }
    if (data.containsKey('store_raw')) {
      context.handle(
        _storeRawMeta,
        storeRaw.isAcceptableOrUnknown(data['store_raw']!, _storeRawMeta),
      );
    }
    if (data.containsKey('purchased_at')) {
      context.handle(
        _purchasedAtMeta,
        purchasedAt.isAcceptableOrUnknown(
          data['purchased_at']!,
          _purchasedAtMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('total_cents')) {
      context.handle(
        _totalCentsMeta,
        totalCents.isAcceptableOrUnknown(data['total_cents']!, _totalCentsMeta),
      );
    }
    if (data.containsKey('paid_cents')) {
      context.handle(
        _paidCentsMeta,
        paidCents.isAcceptableOrUnknown(data['paid_cents']!, _paidCentsMeta),
      );
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    }
    if (data.containsKey('active_extraction_id')) {
      context.handle(
        _activeExtractionIdMeta,
        activeExtractionId.isAcceptableOrUnknown(
          data['active_extraction_id']!,
          _activeExtractionIdMeta,
        ),
      );
    }
    if (data.containsKey('checks_summary')) {
      context.handle(
        _checksSummaryMeta,
        checksSummary.isAcceptableOrUnknown(
          data['checks_summary']!,
          _checksSummaryMeta,
        ),
      );
    }
    if (data.containsKey('verified_at')) {
      context.handle(
        _verifiedAtMeta,
        verifiedAt.isAcceptableOrUnknown(data['verified_at']!, _verifiedAtMeta),
      );
    }
    if (data.containsKey('comment')) {
      context.handle(
        _commentMeta,
        comment.isAcceptableOrUnknown(data['comment']!, _commentMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('warranty_until')) {
      context.handle(
        _warrantyUntilMeta,
        warrantyUntil.isAcceptableOrUnknown(
          data['warranty_until']!,
          _warrantyUntilMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReceiptZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      source: $ReceiptsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      status: $ReceiptsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}store_id'],
      ),
      storeRaw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_raw'],
      ),
      purchasedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchased_at'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      totalCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_cents'],
      ),
      paidCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_cents'],
      ),
      paymentMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_method'],
      ),
      activeExtractionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_extraction_id'],
      ),
      checksSummary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checks_summary'],
      ),
      verifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verified_at'],
      ),
      comment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment'],
      ),
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      ),
      warrantyUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}warranty_until'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $ReceiptsTable createAlias(String alias) {
    return $ReceiptsTable(attachedDatabase, alias);
  }

  static TypeConverter<BelegQuelle, String> $convertersource = quelleKonverter;
  static TypeConverter<BelegStatus, String> $converterstatus = statusKonverter;
}

class ReceiptZeile extends DataClass implements Insertable<ReceiptZeile> {
  final int id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final BelegQuelle source;
  final BelegStatus status;
  final int? storeId;
  final String? storeRaw;
  final DateTime? purchasedAt;
  final String currency;
  final int? totalCents;
  final int? paidCents;
  final String? paymentMethod;

  /// Gilt als aktuelles Ergebnis. Ältere Läufe bleiben erhalten.
  final int? activeExtractionId;

  /// Kurzfassung der Prüfungen, z. B. `{"passed":3,"failed":1,"skipped":5}`.
  final String? checksSummary;
  final DateTime? verifiedAt;
  final String? comment;

  /// JSON-Liste von Schlagworten.
  final String? tags;
  final DateTime? warrantyUntil;

  /// Letzte Fehlermeldung der Verarbeitung (für Status `failed`).
  final String? lastError;
  const ReceiptZeile({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.source,
    required this.status,
    this.storeId,
    this.storeRaw,
    this.purchasedAt,
    required this.currency,
    this.totalCents,
    this.paidCents,
    this.paymentMethod,
    this.activeExtractionId,
    this.checksSummary,
    this.verifiedAt,
    this.comment,
    this.tags,
    this.warrantyUntil,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['source'] = Variable<String>(
        $ReceiptsTable.$convertersource.toSql(source),
      );
    }
    {
      map['status'] = Variable<String>(
        $ReceiptsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || storeId != null) {
      map['store_id'] = Variable<int>(storeId);
    }
    if (!nullToAbsent || storeRaw != null) {
      map['store_raw'] = Variable<String>(storeRaw);
    }
    if (!nullToAbsent || purchasedAt != null) {
      map['purchased_at'] = Variable<DateTime>(purchasedAt);
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || totalCents != null) {
      map['total_cents'] = Variable<int>(totalCents);
    }
    if (!nullToAbsent || paidCents != null) {
      map['paid_cents'] = Variable<int>(paidCents);
    }
    if (!nullToAbsent || paymentMethod != null) {
      map['payment_method'] = Variable<String>(paymentMethod);
    }
    if (!nullToAbsent || activeExtractionId != null) {
      map['active_extraction_id'] = Variable<int>(activeExtractionId);
    }
    if (!nullToAbsent || checksSummary != null) {
      map['checks_summary'] = Variable<String>(checksSummary);
    }
    if (!nullToAbsent || verifiedAt != null) {
      map['verified_at'] = Variable<DateTime>(verifiedAt);
    }
    if (!nullToAbsent || comment != null) {
      map['comment'] = Variable<String>(comment);
    }
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    if (!nullToAbsent || warrantyUntil != null) {
      map['warranty_until'] = Variable<DateTime>(warrantyUntil);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  ReceiptsCompanion toCompanion(bool nullToAbsent) {
    return ReceiptsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      source: Value(source),
      status: Value(status),
      storeId: storeId == null && nullToAbsent
          ? const Value.absent()
          : Value(storeId),
      storeRaw: storeRaw == null && nullToAbsent
          ? const Value.absent()
          : Value(storeRaw),
      purchasedAt: purchasedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasedAt),
      currency: Value(currency),
      totalCents: totalCents == null && nullToAbsent
          ? const Value.absent()
          : Value(totalCents),
      paidCents: paidCents == null && nullToAbsent
          ? const Value.absent()
          : Value(paidCents),
      paymentMethod: paymentMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentMethod),
      activeExtractionId: activeExtractionId == null && nullToAbsent
          ? const Value.absent()
          : Value(activeExtractionId),
      checksSummary: checksSummary == null && nullToAbsent
          ? const Value.absent()
          : Value(checksSummary),
      verifiedAt: verifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedAt),
      comment: comment == null && nullToAbsent
          ? const Value.absent()
          : Value(comment),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      warrantyUntil: warrantyUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(warrantyUntil),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory ReceiptZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptZeile(
      id: serializer.fromJson<int>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      source: serializer.fromJson<BelegQuelle>(json['source']),
      status: serializer.fromJson<BelegStatus>(json['status']),
      storeId: serializer.fromJson<int?>(json['storeId']),
      storeRaw: serializer.fromJson<String?>(json['storeRaw']),
      purchasedAt: serializer.fromJson<DateTime?>(json['purchasedAt']),
      currency: serializer.fromJson<String>(json['currency']),
      totalCents: serializer.fromJson<int?>(json['totalCents']),
      paidCents: serializer.fromJson<int?>(json['paidCents']),
      paymentMethod: serializer.fromJson<String?>(json['paymentMethod']),
      activeExtractionId: serializer.fromJson<int?>(json['activeExtractionId']),
      checksSummary: serializer.fromJson<String?>(json['checksSummary']),
      verifiedAt: serializer.fromJson<DateTime?>(json['verifiedAt']),
      comment: serializer.fromJson<String?>(json['comment']),
      tags: serializer.fromJson<String?>(json['tags']),
      warrantyUntil: serializer.fromJson<DateTime?>(json['warrantyUntil']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'source': serializer.toJson<BelegQuelle>(source),
      'status': serializer.toJson<BelegStatus>(status),
      'storeId': serializer.toJson<int?>(storeId),
      'storeRaw': serializer.toJson<String?>(storeRaw),
      'purchasedAt': serializer.toJson<DateTime?>(purchasedAt),
      'currency': serializer.toJson<String>(currency),
      'totalCents': serializer.toJson<int?>(totalCents),
      'paidCents': serializer.toJson<int?>(paidCents),
      'paymentMethod': serializer.toJson<String?>(paymentMethod),
      'activeExtractionId': serializer.toJson<int?>(activeExtractionId),
      'checksSummary': serializer.toJson<String?>(checksSummary),
      'verifiedAt': serializer.toJson<DateTime?>(verifiedAt),
      'comment': serializer.toJson<String?>(comment),
      'tags': serializer.toJson<String?>(tags),
      'warrantyUntil': serializer.toJson<DateTime?>(warrantyUntil),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  ReceiptZeile copyWith({
    int? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    BelegQuelle? source,
    BelegStatus? status,
    Value<int?> storeId = const Value.absent(),
    Value<String?> storeRaw = const Value.absent(),
    Value<DateTime?> purchasedAt = const Value.absent(),
    String? currency,
    Value<int?> totalCents = const Value.absent(),
    Value<int?> paidCents = const Value.absent(),
    Value<String?> paymentMethod = const Value.absent(),
    Value<int?> activeExtractionId = const Value.absent(),
    Value<String?> checksSummary = const Value.absent(),
    Value<DateTime?> verifiedAt = const Value.absent(),
    Value<String?> comment = const Value.absent(),
    Value<String?> tags = const Value.absent(),
    Value<DateTime?> warrantyUntil = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => ReceiptZeile(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    source: source ?? this.source,
    status: status ?? this.status,
    storeId: storeId.present ? storeId.value : this.storeId,
    storeRaw: storeRaw.present ? storeRaw.value : this.storeRaw,
    purchasedAt: purchasedAt.present ? purchasedAt.value : this.purchasedAt,
    currency: currency ?? this.currency,
    totalCents: totalCents.present ? totalCents.value : this.totalCents,
    paidCents: paidCents.present ? paidCents.value : this.paidCents,
    paymentMethod: paymentMethod.present
        ? paymentMethod.value
        : this.paymentMethod,
    activeExtractionId: activeExtractionId.present
        ? activeExtractionId.value
        : this.activeExtractionId,
    checksSummary: checksSummary.present
        ? checksSummary.value
        : this.checksSummary,
    verifiedAt: verifiedAt.present ? verifiedAt.value : this.verifiedAt,
    comment: comment.present ? comment.value : this.comment,
    tags: tags.present ? tags.value : this.tags,
    warrantyUntil: warrantyUntil.present
        ? warrantyUntil.value
        : this.warrantyUntil,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  ReceiptZeile copyWithCompanion(ReceiptsCompanion data) {
    return ReceiptZeile(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      source: data.source.present ? data.source.value : this.source,
      status: data.status.present ? data.status.value : this.status,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      storeRaw: data.storeRaw.present ? data.storeRaw.value : this.storeRaw,
      purchasedAt: data.purchasedAt.present
          ? data.purchasedAt.value
          : this.purchasedAt,
      currency: data.currency.present ? data.currency.value : this.currency,
      totalCents: data.totalCents.present
          ? data.totalCents.value
          : this.totalCents,
      paidCents: data.paidCents.present ? data.paidCents.value : this.paidCents,
      paymentMethod: data.paymentMethod.present
          ? data.paymentMethod.value
          : this.paymentMethod,
      activeExtractionId: data.activeExtractionId.present
          ? data.activeExtractionId.value
          : this.activeExtractionId,
      checksSummary: data.checksSummary.present
          ? data.checksSummary.value
          : this.checksSummary,
      verifiedAt: data.verifiedAt.present
          ? data.verifiedAt.value
          : this.verifiedAt,
      comment: data.comment.present ? data.comment.value : this.comment,
      tags: data.tags.present ? data.tags.value : this.tags,
      warrantyUntil: data.warrantyUntil.present
          ? data.warrantyUntil.value
          : this.warrantyUntil,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptZeile(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('storeId: $storeId, ')
          ..write('storeRaw: $storeRaw, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('currency: $currency, ')
          ..write('totalCents: $totalCents, ')
          ..write('paidCents: $paidCents, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('activeExtractionId: $activeExtractionId, ')
          ..write('checksSummary: $checksSummary, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('comment: $comment, ')
          ..write('tags: $tags, ')
          ..write('warrantyUntil: $warrantyUntil, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    source,
    status,
    storeId,
    storeRaw,
    purchasedAt,
    currency,
    totalCents,
    paidCents,
    paymentMethod,
    activeExtractionId,
    checksSummary,
    verifiedAt,
    comment,
    tags,
    warrantyUntil,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptZeile &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.source == this.source &&
          other.status == this.status &&
          other.storeId == this.storeId &&
          other.storeRaw == this.storeRaw &&
          other.purchasedAt == this.purchasedAt &&
          other.currency == this.currency &&
          other.totalCents == this.totalCents &&
          other.paidCents == this.paidCents &&
          other.paymentMethod == this.paymentMethod &&
          other.activeExtractionId == this.activeExtractionId &&
          other.checksSummary == this.checksSummary &&
          other.verifiedAt == this.verifiedAt &&
          other.comment == this.comment &&
          other.tags == this.tags &&
          other.warrantyUntil == this.warrantyUntil &&
          other.lastError == this.lastError);
}

class ReceiptsCompanion extends UpdateCompanion<ReceiptZeile> {
  final Value<int> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<BelegQuelle> source;
  final Value<BelegStatus> status;
  final Value<int?> storeId;
  final Value<String?> storeRaw;
  final Value<DateTime?> purchasedAt;
  final Value<String> currency;
  final Value<int?> totalCents;
  final Value<int?> paidCents;
  final Value<String?> paymentMethod;
  final Value<int?> activeExtractionId;
  final Value<String?> checksSummary;
  final Value<DateTime?> verifiedAt;
  final Value<String?> comment;
  final Value<String?> tags;
  final Value<DateTime?> warrantyUntil;
  final Value<String?> lastError;
  const ReceiptsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.status = const Value.absent(),
    this.storeId = const Value.absent(),
    this.storeRaw = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.currency = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.paidCents = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.activeExtractionId = const Value.absent(),
    this.checksSummary = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.comment = const Value.absent(),
    this.tags = const Value.absent(),
    this.warrantyUntil = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  ReceiptsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.source = const Value.absent(),
    this.status = const Value.absent(),
    this.storeId = const Value.absent(),
    this.storeRaw = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.currency = const Value.absent(),
    this.totalCents = const Value.absent(),
    this.paidCents = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.activeExtractionId = const Value.absent(),
    this.checksSummary = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.comment = const Value.absent(),
    this.tags = const Value.absent(),
    this.warrantyUntil = const Value.absent(),
    this.lastError = const Value.absent(),
  }) : createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ReceiptZeile> custom({
    Expression<int>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? source,
    Expression<String>? status,
    Expression<int>? storeId,
    Expression<String>? storeRaw,
    Expression<DateTime>? purchasedAt,
    Expression<String>? currency,
    Expression<int>? totalCents,
    Expression<int>? paidCents,
    Expression<String>? paymentMethod,
    Expression<int>? activeExtractionId,
    Expression<String>? checksSummary,
    Expression<DateTime>? verifiedAt,
    Expression<String>? comment,
    Expression<String>? tags,
    Expression<DateTime>? warrantyUntil,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (source != null) 'source': source,
      if (status != null) 'status': status,
      if (storeId != null) 'store_id': storeId,
      if (storeRaw != null) 'store_raw': storeRaw,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
      if (currency != null) 'currency': currency,
      if (totalCents != null) 'total_cents': totalCents,
      if (paidCents != null) 'paid_cents': paidCents,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (activeExtractionId != null)
        'active_extraction_id': activeExtractionId,
      if (checksSummary != null) 'checks_summary': checksSummary,
      if (verifiedAt != null) 'verified_at': verifiedAt,
      if (comment != null) 'comment': comment,
      if (tags != null) 'tags': tags,
      if (warrantyUntil != null) 'warranty_until': warrantyUntil,
      if (lastError != null) 'last_error': lastError,
    });
  }

  ReceiptsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<BelegQuelle>? source,
    Value<BelegStatus>? status,
    Value<int?>? storeId,
    Value<String?>? storeRaw,
    Value<DateTime?>? purchasedAt,
    Value<String>? currency,
    Value<int?>? totalCents,
    Value<int?>? paidCents,
    Value<String?>? paymentMethod,
    Value<int?>? activeExtractionId,
    Value<String?>? checksSummary,
    Value<DateTime?>? verifiedAt,
    Value<String?>? comment,
    Value<String?>? tags,
    Value<DateTime?>? warrantyUntil,
    Value<String?>? lastError,
  }) {
    return ReceiptsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      source: source ?? this.source,
      status: status ?? this.status,
      storeId: storeId ?? this.storeId,
      storeRaw: storeRaw ?? this.storeRaw,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      currency: currency ?? this.currency,
      totalCents: totalCents ?? this.totalCents,
      paidCents: paidCents ?? this.paidCents,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      activeExtractionId: activeExtractionId ?? this.activeExtractionId,
      checksSummary: checksSummary ?? this.checksSummary,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      comment: comment ?? this.comment,
      tags: tags ?? this.tags,
      warrantyUntil: warrantyUntil ?? this.warrantyUntil,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $ReceiptsTable.$convertersource.toSql(source.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ReceiptsTable.$converterstatus.toSql(status.value),
      );
    }
    if (storeId.present) {
      map['store_id'] = Variable<int>(storeId.value);
    }
    if (storeRaw.present) {
      map['store_raw'] = Variable<String>(storeRaw.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<DateTime>(purchasedAt.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (totalCents.present) {
      map['total_cents'] = Variable<int>(totalCents.value);
    }
    if (paidCents.present) {
      map['paid_cents'] = Variable<int>(paidCents.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (activeExtractionId.present) {
      map['active_extraction_id'] = Variable<int>(activeExtractionId.value);
    }
    if (checksSummary.present) {
      map['checks_summary'] = Variable<String>(checksSummary.value);
    }
    if (verifiedAt.present) {
      map['verified_at'] = Variable<DateTime>(verifiedAt.value);
    }
    if (comment.present) {
      map['comment'] = Variable<String>(comment.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (warrantyUntil.present) {
      map['warranty_until'] = Variable<DateTime>(warrantyUntil.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('source: $source, ')
          ..write('status: $status, ')
          ..write('storeId: $storeId, ')
          ..write('storeRaw: $storeRaw, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('currency: $currency, ')
          ..write('totalCents: $totalCents, ')
          ..write('paidCents: $paidCents, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('activeExtractionId: $activeExtractionId, ')
          ..write('checksSummary: $checksSummary, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('comment: $comment, ')
          ..write('tags: $tags, ')
          ..write('warrantyUntil: $warrantyUntil, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $ExtractionsTable extends Extractions
    with TableInfo<$ExtractionsTable, ExtractionZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExtractionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _receiptIdMeta = const VerificationMeta(
    'receiptId',
  );
  @override
  late final GeneratedColumn<int> receiptId = GeneratedColumn<int>(
    'receipt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES receipt (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _engineMeta = const VerificationMeta('engine');
  @override
  late final GeneratedColumn<String> engine = GeneratedColumn<String>(
    'engine',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _engineVersionMeta = const VerificationMeta(
    'engineVersion',
  );
  @override
  late final GeneratedColumn<String> engineVersion = GeneratedColumn<String>(
    'engine_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ocrJsonMeta = const VerificationMeta(
    'ocrJson',
  );
  @override
  late final GeneratedColumn<String> ocrJson = GeneratedColumn<String>(
    'ocr_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linesJsonMeta = const VerificationMeta(
    'linesJson',
  );
  @override
  late final GeneratedColumn<String> linesJson = GeneratedColumn<String>(
    'lines_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _columnsJsonMeta = const VerificationMeta(
    'columnsJson',
  );
  @override
  late final GeneratedColumn<String> columnsJson = GeneratedColumn<String>(
    'columns_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checksJsonMeta = const VerificationMeta(
    'checksJson',
  );
  @override
  late final GeneratedColumn<String> checksJson = GeneratedColumn<String>(
    'checks_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fieldConfidenceJsonMeta =
      const VerificationMeta('fieldConfidenceJson');
  @override
  late final GeneratedColumn<String> fieldConfidenceJson =
      GeneratedColumn<String>(
        'field_confidence_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _resultJsonMeta = const VerificationMeta(
    'resultJson',
  );
  @override
  late final GeneratedColumn<String> resultJson = GeneratedColumn<String>(
    'result_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costMicroEurMeta = const VerificationMeta(
    'costMicroEur',
  );
  @override
  late final GeneratedColumn<int> costMicroEur = GeneratedColumn<int>(
    'cost_micro_eur',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    receiptId,
    engine,
    engineVersion,
    createdAt,
    ocrJson,
    linesJson,
    columnsJson,
    checksJson,
    fieldConfidenceJson,
    resultJson,
    costMicroEur,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'extraction';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExtractionZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receipt_id')) {
      context.handle(
        _receiptIdMeta,
        receiptId.isAcceptableOrUnknown(data['receipt_id']!, _receiptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_receiptIdMeta);
    }
    if (data.containsKey('engine')) {
      context.handle(
        _engineMeta,
        engine.isAcceptableOrUnknown(data['engine']!, _engineMeta),
      );
    } else if (isInserting) {
      context.missing(_engineMeta);
    }
    if (data.containsKey('engine_version')) {
      context.handle(
        _engineVersionMeta,
        engineVersion.isAcceptableOrUnknown(
          data['engine_version']!,
          _engineVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_engineVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('ocr_json')) {
      context.handle(
        _ocrJsonMeta,
        ocrJson.isAcceptableOrUnknown(data['ocr_json']!, _ocrJsonMeta),
      );
    }
    if (data.containsKey('lines_json')) {
      context.handle(
        _linesJsonMeta,
        linesJson.isAcceptableOrUnknown(data['lines_json']!, _linesJsonMeta),
      );
    }
    if (data.containsKey('columns_json')) {
      context.handle(
        _columnsJsonMeta,
        columnsJson.isAcceptableOrUnknown(
          data['columns_json']!,
          _columnsJsonMeta,
        ),
      );
    }
    if (data.containsKey('checks_json')) {
      context.handle(
        _checksJsonMeta,
        checksJson.isAcceptableOrUnknown(data['checks_json']!, _checksJsonMeta),
      );
    }
    if (data.containsKey('field_confidence_json')) {
      context.handle(
        _fieldConfidenceJsonMeta,
        fieldConfidenceJson.isAcceptableOrUnknown(
          data['field_confidence_json']!,
          _fieldConfidenceJsonMeta,
        ),
      );
    }
    if (data.containsKey('result_json')) {
      context.handle(
        _resultJsonMeta,
        resultJson.isAcceptableOrUnknown(data['result_json']!, _resultJsonMeta),
      );
    }
    if (data.containsKey('cost_micro_eur')) {
      context.handle(
        _costMicroEurMeta,
        costMicroEur.isAcceptableOrUnknown(
          data['cost_micro_eur']!,
          _costMicroEurMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExtractionZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExtractionZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      receiptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receipt_id'],
      )!,
      engine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine'],
      )!,
      engineVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      ocrJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ocr_json'],
      ),
      linesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lines_json'],
      ),
      columnsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}columns_json'],
      ),
      checksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checks_json'],
      ),
      fieldConfidenceJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}field_confidence_json'],
      ),
      resultJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_json'],
      ),
      costMicroEur: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_micro_eur'],
      )!,
    );
  }

  @override
  $ExtractionsTable createAlias(String alias) {
    return $ExtractionsTable(attachedDatabase, alias);
  }
}

class ExtractionZeile extends DataClass implements Insertable<ExtractionZeile> {
  final int id;
  final int receiptId;
  final String engine;
  final String engineVersion;
  final DateTime createdAt;

  /// OCR mit Wörtern, Boxen und Konfidenz (`schemas/ocr.schema.json`).
  final String? ocrJson;

  /// Gebildete Zeilen mit Zone, Typ und Begründung.
  final String? linesJson;
  final String? columnsJson;

  /// Alle Prüfungen mit Werten.
  final String? checksJson;
  final String? fieldConfidenceJson;

  /// Vollständiges Ergebnis (`schemas/result.schema.json`).
  final String? resultJson;

  /// Kosten in Mikro-Euro (Cloud-Stufe), lokal 0.
  final int costMicroEur;
  const ExtractionZeile({
    required this.id,
    required this.receiptId,
    required this.engine,
    required this.engineVersion,
    required this.createdAt,
    this.ocrJson,
    this.linesJson,
    this.columnsJson,
    this.checksJson,
    this.fieldConfidenceJson,
    this.resultJson,
    required this.costMicroEur,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['receipt_id'] = Variable<int>(receiptId);
    map['engine'] = Variable<String>(engine);
    map['engine_version'] = Variable<String>(engineVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || ocrJson != null) {
      map['ocr_json'] = Variable<String>(ocrJson);
    }
    if (!nullToAbsent || linesJson != null) {
      map['lines_json'] = Variable<String>(linesJson);
    }
    if (!nullToAbsent || columnsJson != null) {
      map['columns_json'] = Variable<String>(columnsJson);
    }
    if (!nullToAbsent || checksJson != null) {
      map['checks_json'] = Variable<String>(checksJson);
    }
    if (!nullToAbsent || fieldConfidenceJson != null) {
      map['field_confidence_json'] = Variable<String>(fieldConfidenceJson);
    }
    if (!nullToAbsent || resultJson != null) {
      map['result_json'] = Variable<String>(resultJson);
    }
    map['cost_micro_eur'] = Variable<int>(costMicroEur);
    return map;
  }

  ExtractionsCompanion toCompanion(bool nullToAbsent) {
    return ExtractionsCompanion(
      id: Value(id),
      receiptId: Value(receiptId),
      engine: Value(engine),
      engineVersion: Value(engineVersion),
      createdAt: Value(createdAt),
      ocrJson: ocrJson == null && nullToAbsent
          ? const Value.absent()
          : Value(ocrJson),
      linesJson: linesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(linesJson),
      columnsJson: columnsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(columnsJson),
      checksJson: checksJson == null && nullToAbsent
          ? const Value.absent()
          : Value(checksJson),
      fieldConfidenceJson: fieldConfidenceJson == null && nullToAbsent
          ? const Value.absent()
          : Value(fieldConfidenceJson),
      resultJson: resultJson == null && nullToAbsent
          ? const Value.absent()
          : Value(resultJson),
      costMicroEur: Value(costMicroEur),
    );
  }

  factory ExtractionZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExtractionZeile(
      id: serializer.fromJson<int>(json['id']),
      receiptId: serializer.fromJson<int>(json['receiptId']),
      engine: serializer.fromJson<String>(json['engine']),
      engineVersion: serializer.fromJson<String>(json['engineVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      ocrJson: serializer.fromJson<String?>(json['ocrJson']),
      linesJson: serializer.fromJson<String?>(json['linesJson']),
      columnsJson: serializer.fromJson<String?>(json['columnsJson']),
      checksJson: serializer.fromJson<String?>(json['checksJson']),
      fieldConfidenceJson: serializer.fromJson<String?>(
        json['fieldConfidenceJson'],
      ),
      resultJson: serializer.fromJson<String?>(json['resultJson']),
      costMicroEur: serializer.fromJson<int>(json['costMicroEur']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'receiptId': serializer.toJson<int>(receiptId),
      'engine': serializer.toJson<String>(engine),
      'engineVersion': serializer.toJson<String>(engineVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'ocrJson': serializer.toJson<String?>(ocrJson),
      'linesJson': serializer.toJson<String?>(linesJson),
      'columnsJson': serializer.toJson<String?>(columnsJson),
      'checksJson': serializer.toJson<String?>(checksJson),
      'fieldConfidenceJson': serializer.toJson<String?>(fieldConfidenceJson),
      'resultJson': serializer.toJson<String?>(resultJson),
      'costMicroEur': serializer.toJson<int>(costMicroEur),
    };
  }

  ExtractionZeile copyWith({
    int? id,
    int? receiptId,
    String? engine,
    String? engineVersion,
    DateTime? createdAt,
    Value<String?> ocrJson = const Value.absent(),
    Value<String?> linesJson = const Value.absent(),
    Value<String?> columnsJson = const Value.absent(),
    Value<String?> checksJson = const Value.absent(),
    Value<String?> fieldConfidenceJson = const Value.absent(),
    Value<String?> resultJson = const Value.absent(),
    int? costMicroEur,
  }) => ExtractionZeile(
    id: id ?? this.id,
    receiptId: receiptId ?? this.receiptId,
    engine: engine ?? this.engine,
    engineVersion: engineVersion ?? this.engineVersion,
    createdAt: createdAt ?? this.createdAt,
    ocrJson: ocrJson.present ? ocrJson.value : this.ocrJson,
    linesJson: linesJson.present ? linesJson.value : this.linesJson,
    columnsJson: columnsJson.present ? columnsJson.value : this.columnsJson,
    checksJson: checksJson.present ? checksJson.value : this.checksJson,
    fieldConfidenceJson: fieldConfidenceJson.present
        ? fieldConfidenceJson.value
        : this.fieldConfidenceJson,
    resultJson: resultJson.present ? resultJson.value : this.resultJson,
    costMicroEur: costMicroEur ?? this.costMicroEur,
  );
  ExtractionZeile copyWithCompanion(ExtractionsCompanion data) {
    return ExtractionZeile(
      id: data.id.present ? data.id.value : this.id,
      receiptId: data.receiptId.present ? data.receiptId.value : this.receiptId,
      engine: data.engine.present ? data.engine.value : this.engine,
      engineVersion: data.engineVersion.present
          ? data.engineVersion.value
          : this.engineVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      ocrJson: data.ocrJson.present ? data.ocrJson.value : this.ocrJson,
      linesJson: data.linesJson.present ? data.linesJson.value : this.linesJson,
      columnsJson: data.columnsJson.present
          ? data.columnsJson.value
          : this.columnsJson,
      checksJson: data.checksJson.present
          ? data.checksJson.value
          : this.checksJson,
      fieldConfidenceJson: data.fieldConfidenceJson.present
          ? data.fieldConfidenceJson.value
          : this.fieldConfidenceJson,
      resultJson: data.resultJson.present
          ? data.resultJson.value
          : this.resultJson,
      costMicroEur: data.costMicroEur.present
          ? data.costMicroEur.value
          : this.costMicroEur,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExtractionZeile(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('engine: $engine, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('ocrJson: $ocrJson, ')
          ..write('linesJson: $linesJson, ')
          ..write('columnsJson: $columnsJson, ')
          ..write('checksJson: $checksJson, ')
          ..write('fieldConfidenceJson: $fieldConfidenceJson, ')
          ..write('resultJson: $resultJson, ')
          ..write('costMicroEur: $costMicroEur')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    receiptId,
    engine,
    engineVersion,
    createdAt,
    ocrJson,
    linesJson,
    columnsJson,
    checksJson,
    fieldConfidenceJson,
    resultJson,
    costMicroEur,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExtractionZeile &&
          other.id == this.id &&
          other.receiptId == this.receiptId &&
          other.engine == this.engine &&
          other.engineVersion == this.engineVersion &&
          other.createdAt == this.createdAt &&
          other.ocrJson == this.ocrJson &&
          other.linesJson == this.linesJson &&
          other.columnsJson == this.columnsJson &&
          other.checksJson == this.checksJson &&
          other.fieldConfidenceJson == this.fieldConfidenceJson &&
          other.resultJson == this.resultJson &&
          other.costMicroEur == this.costMicroEur);
}

class ExtractionsCompanion extends UpdateCompanion<ExtractionZeile> {
  final Value<int> id;
  final Value<int> receiptId;
  final Value<String> engine;
  final Value<String> engineVersion;
  final Value<DateTime> createdAt;
  final Value<String?> ocrJson;
  final Value<String?> linesJson;
  final Value<String?> columnsJson;
  final Value<String?> checksJson;
  final Value<String?> fieldConfidenceJson;
  final Value<String?> resultJson;
  final Value<int> costMicroEur;
  const ExtractionsCompanion({
    this.id = const Value.absent(),
    this.receiptId = const Value.absent(),
    this.engine = const Value.absent(),
    this.engineVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.ocrJson = const Value.absent(),
    this.linesJson = const Value.absent(),
    this.columnsJson = const Value.absent(),
    this.checksJson = const Value.absent(),
    this.fieldConfidenceJson = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.costMicroEur = const Value.absent(),
  });
  ExtractionsCompanion.insert({
    this.id = const Value.absent(),
    required int receiptId,
    required String engine,
    required String engineVersion,
    required DateTime createdAt,
    this.ocrJson = const Value.absent(),
    this.linesJson = const Value.absent(),
    this.columnsJson = const Value.absent(),
    this.checksJson = const Value.absent(),
    this.fieldConfidenceJson = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.costMicroEur = const Value.absent(),
  }) : receiptId = Value(receiptId),
       engine = Value(engine),
       engineVersion = Value(engineVersion),
       createdAt = Value(createdAt);
  static Insertable<ExtractionZeile> custom({
    Expression<int>? id,
    Expression<int>? receiptId,
    Expression<String>? engine,
    Expression<String>? engineVersion,
    Expression<DateTime>? createdAt,
    Expression<String>? ocrJson,
    Expression<String>? linesJson,
    Expression<String>? columnsJson,
    Expression<String>? checksJson,
    Expression<String>? fieldConfidenceJson,
    Expression<String>? resultJson,
    Expression<int>? costMicroEur,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (receiptId != null) 'receipt_id': receiptId,
      if (engine != null) 'engine': engine,
      if (engineVersion != null) 'engine_version': engineVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (ocrJson != null) 'ocr_json': ocrJson,
      if (linesJson != null) 'lines_json': linesJson,
      if (columnsJson != null) 'columns_json': columnsJson,
      if (checksJson != null) 'checks_json': checksJson,
      if (fieldConfidenceJson != null)
        'field_confidence_json': fieldConfidenceJson,
      if (resultJson != null) 'result_json': resultJson,
      if (costMicroEur != null) 'cost_micro_eur': costMicroEur,
    });
  }

  ExtractionsCompanion copyWith({
    Value<int>? id,
    Value<int>? receiptId,
    Value<String>? engine,
    Value<String>? engineVersion,
    Value<DateTime>? createdAt,
    Value<String?>? ocrJson,
    Value<String?>? linesJson,
    Value<String?>? columnsJson,
    Value<String?>? checksJson,
    Value<String?>? fieldConfidenceJson,
    Value<String?>? resultJson,
    Value<int>? costMicroEur,
  }) {
    return ExtractionsCompanion(
      id: id ?? this.id,
      receiptId: receiptId ?? this.receiptId,
      engine: engine ?? this.engine,
      engineVersion: engineVersion ?? this.engineVersion,
      createdAt: createdAt ?? this.createdAt,
      ocrJson: ocrJson ?? this.ocrJson,
      linesJson: linesJson ?? this.linesJson,
      columnsJson: columnsJson ?? this.columnsJson,
      checksJson: checksJson ?? this.checksJson,
      fieldConfidenceJson: fieldConfidenceJson ?? this.fieldConfidenceJson,
      resultJson: resultJson ?? this.resultJson,
      costMicroEur: costMicroEur ?? this.costMicroEur,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (receiptId.present) {
      map['receipt_id'] = Variable<int>(receiptId.value);
    }
    if (engine.present) {
      map['engine'] = Variable<String>(engine.value);
    }
    if (engineVersion.present) {
      map['engine_version'] = Variable<String>(engineVersion.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (ocrJson.present) {
      map['ocr_json'] = Variable<String>(ocrJson.value);
    }
    if (linesJson.present) {
      map['lines_json'] = Variable<String>(linesJson.value);
    }
    if (columnsJson.present) {
      map['columns_json'] = Variable<String>(columnsJson.value);
    }
    if (checksJson.present) {
      map['checks_json'] = Variable<String>(checksJson.value);
    }
    if (fieldConfidenceJson.present) {
      map['field_confidence_json'] = Variable<String>(
        fieldConfidenceJson.value,
      );
    }
    if (resultJson.present) {
      map['result_json'] = Variable<String>(resultJson.value);
    }
    if (costMicroEur.present) {
      map['cost_micro_eur'] = Variable<int>(costMicroEur.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExtractionsCompanion(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('engine: $engine, ')
          ..write('engineVersion: $engineVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('ocrJson: $ocrJson, ')
          ..write('linesJson: $linesJson, ')
          ..write('columnsJson: $columnsJson, ')
          ..write('checksJson: $checksJson, ')
          ..write('fieldConfidenceJson: $fieldConfidenceJson, ')
          ..write('resultJson: $resultJson, ')
          ..write('costMicroEur: $costMicroEur')
          ..write(')'))
        .toString();
  }
}

class $ReceiptFilesTable extends ReceiptFiles
    with TableInfo<$ReceiptFilesTable, ReceiptFileZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptFilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _receiptIdMeta = const VerificationMeta(
    'receiptId',
  );
  @override
  late final GeneratedColumn<int> receiptId = GeneratedColumn<int>(
    'receipt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES receipt (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _uriMeta = const VerificationMeta('uri');
  @override
  late final GeneratedColumn<String> uri = GeneratedColumn<String>(
    'uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateiArt, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateiArt>($ReceiptFilesTable.$converterkind);
  static const VerificationMeta _pageNoMeta = const VerificationMeta('pageNo');
  @override
  late final GeneratedColumn<int> pageNo = GeneratedColumn<int>(
    'page_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _overlapPrevLinesMeta = const VerificationMeta(
    'overlapPrevLines',
  );
  @override
  late final GeneratedColumn<int> overlapPrevLines = GeneratedColumn<int>(
    'overlap_prev_lines',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rotationMeta = const VerificationMeta(
    'rotation',
  );
  @override
  late final GeneratedColumn<int> rotation = GeneratedColumn<int>(
    'rotation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wMeta = const VerificationMeta('w');
  @override
  late final GeneratedColumn<int> w = GeneratedColumn<int>(
    'w',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hMeta = const VerificationMeta('h');
  @override
  late final GeneratedColumn<int> h = GeneratedColumn<int>(
    'h',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    receiptId,
    uri,
    sha256,
    kind,
    pageNo,
    overlapPrevLines,
    rotation,
    w,
    h,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipt_file';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptFileZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receipt_id')) {
      context.handle(
        _receiptIdMeta,
        receiptId.isAcceptableOrUnknown(data['receipt_id']!, _receiptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_receiptIdMeta);
    }
    if (data.containsKey('uri')) {
      context.handle(
        _uriMeta,
        uri.isAcceptableOrUnknown(data['uri']!, _uriMeta),
      );
    } else if (isInserting) {
      context.missing(_uriMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('page_no')) {
      context.handle(
        _pageNoMeta,
        pageNo.isAcceptableOrUnknown(data['page_no']!, _pageNoMeta),
      );
    }
    if (data.containsKey('overlap_prev_lines')) {
      context.handle(
        _overlapPrevLinesMeta,
        overlapPrevLines.isAcceptableOrUnknown(
          data['overlap_prev_lines']!,
          _overlapPrevLinesMeta,
        ),
      );
    }
    if (data.containsKey('rotation')) {
      context.handle(
        _rotationMeta,
        rotation.isAcceptableOrUnknown(data['rotation']!, _rotationMeta),
      );
    }
    if (data.containsKey('w')) {
      context.handle(_wMeta, w.isAcceptableOrUnknown(data['w']!, _wMeta));
    }
    if (data.containsKey('h')) {
      context.handle(_hMeta, h.isAcceptableOrUnknown(data['h']!, _hMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReceiptFileZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptFileZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      receiptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receipt_id'],
      )!,
      uri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uri'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      kind: $ReceiptFilesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      pageNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_no'],
      )!,
      overlapPrevLines: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}overlap_prev_lines'],
      ),
      rotation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rotation'],
      )!,
      w: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}w'],
      ),
      h: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}h'],
      ),
    );
  }

  @override
  $ReceiptFilesTable createAlias(String alias) {
    return $ReceiptFilesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateiArt, String> $converterkind = dateiArtKonverter;
}

class ReceiptFileZeile extends DataClass
    implements Insertable<ReceiptFileZeile> {
  final int id;
  final int receiptId;

  /// Originale: content-URI im offenen Ordner (Pictures/Belegscanner).
  /// Arbeitsbilder: Pfad im App-Ordner.
  final String uri;
  final String sha256;
  final DateiArt kind;

  /// 1-basiert.
  final int pageNo;
  final int? overlapPrevLines;
  final int rotation;
  final int? w;
  final int? h;
  const ReceiptFileZeile({
    required this.id,
    required this.receiptId,
    required this.uri,
    required this.sha256,
    required this.kind,
    required this.pageNo,
    this.overlapPrevLines,
    required this.rotation,
    this.w,
    this.h,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['receipt_id'] = Variable<int>(receiptId);
    map['uri'] = Variable<String>(uri);
    map['sha256'] = Variable<String>(sha256);
    {
      map['kind'] = Variable<String>(
        $ReceiptFilesTable.$converterkind.toSql(kind),
      );
    }
    map['page_no'] = Variable<int>(pageNo);
    if (!nullToAbsent || overlapPrevLines != null) {
      map['overlap_prev_lines'] = Variable<int>(overlapPrevLines);
    }
    map['rotation'] = Variable<int>(rotation);
    if (!nullToAbsent || w != null) {
      map['w'] = Variable<int>(w);
    }
    if (!nullToAbsent || h != null) {
      map['h'] = Variable<int>(h);
    }
    return map;
  }

  ReceiptFilesCompanion toCompanion(bool nullToAbsent) {
    return ReceiptFilesCompanion(
      id: Value(id),
      receiptId: Value(receiptId),
      uri: Value(uri),
      sha256: Value(sha256),
      kind: Value(kind),
      pageNo: Value(pageNo),
      overlapPrevLines: overlapPrevLines == null && nullToAbsent
          ? const Value.absent()
          : Value(overlapPrevLines),
      rotation: Value(rotation),
      w: w == null && nullToAbsent ? const Value.absent() : Value(w),
      h: h == null && nullToAbsent ? const Value.absent() : Value(h),
    );
  }

  factory ReceiptFileZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptFileZeile(
      id: serializer.fromJson<int>(json['id']),
      receiptId: serializer.fromJson<int>(json['receiptId']),
      uri: serializer.fromJson<String>(json['uri']),
      sha256: serializer.fromJson<String>(json['sha256']),
      kind: serializer.fromJson<DateiArt>(json['kind']),
      pageNo: serializer.fromJson<int>(json['pageNo']),
      overlapPrevLines: serializer.fromJson<int?>(json['overlapPrevLines']),
      rotation: serializer.fromJson<int>(json['rotation']),
      w: serializer.fromJson<int?>(json['w']),
      h: serializer.fromJson<int?>(json['h']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'receiptId': serializer.toJson<int>(receiptId),
      'uri': serializer.toJson<String>(uri),
      'sha256': serializer.toJson<String>(sha256),
      'kind': serializer.toJson<DateiArt>(kind),
      'pageNo': serializer.toJson<int>(pageNo),
      'overlapPrevLines': serializer.toJson<int?>(overlapPrevLines),
      'rotation': serializer.toJson<int>(rotation),
      'w': serializer.toJson<int?>(w),
      'h': serializer.toJson<int?>(h),
    };
  }

  ReceiptFileZeile copyWith({
    int? id,
    int? receiptId,
    String? uri,
    String? sha256,
    DateiArt? kind,
    int? pageNo,
    Value<int?> overlapPrevLines = const Value.absent(),
    int? rotation,
    Value<int?> w = const Value.absent(),
    Value<int?> h = const Value.absent(),
  }) => ReceiptFileZeile(
    id: id ?? this.id,
    receiptId: receiptId ?? this.receiptId,
    uri: uri ?? this.uri,
    sha256: sha256 ?? this.sha256,
    kind: kind ?? this.kind,
    pageNo: pageNo ?? this.pageNo,
    overlapPrevLines: overlapPrevLines.present
        ? overlapPrevLines.value
        : this.overlapPrevLines,
    rotation: rotation ?? this.rotation,
    w: w.present ? w.value : this.w,
    h: h.present ? h.value : this.h,
  );
  ReceiptFileZeile copyWithCompanion(ReceiptFilesCompanion data) {
    return ReceiptFileZeile(
      id: data.id.present ? data.id.value : this.id,
      receiptId: data.receiptId.present ? data.receiptId.value : this.receiptId,
      uri: data.uri.present ? data.uri.value : this.uri,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      kind: data.kind.present ? data.kind.value : this.kind,
      pageNo: data.pageNo.present ? data.pageNo.value : this.pageNo,
      overlapPrevLines: data.overlapPrevLines.present
          ? data.overlapPrevLines.value
          : this.overlapPrevLines,
      rotation: data.rotation.present ? data.rotation.value : this.rotation,
      w: data.w.present ? data.w.value : this.w,
      h: data.h.present ? data.h.value : this.h,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptFileZeile(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('uri: $uri, ')
          ..write('sha256: $sha256, ')
          ..write('kind: $kind, ')
          ..write('pageNo: $pageNo, ')
          ..write('overlapPrevLines: $overlapPrevLines, ')
          ..write('rotation: $rotation, ')
          ..write('w: $w, ')
          ..write('h: $h')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    receiptId,
    uri,
    sha256,
    kind,
    pageNo,
    overlapPrevLines,
    rotation,
    w,
    h,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptFileZeile &&
          other.id == this.id &&
          other.receiptId == this.receiptId &&
          other.uri == this.uri &&
          other.sha256 == this.sha256 &&
          other.kind == this.kind &&
          other.pageNo == this.pageNo &&
          other.overlapPrevLines == this.overlapPrevLines &&
          other.rotation == this.rotation &&
          other.w == this.w &&
          other.h == this.h);
}

class ReceiptFilesCompanion extends UpdateCompanion<ReceiptFileZeile> {
  final Value<int> id;
  final Value<int> receiptId;
  final Value<String> uri;
  final Value<String> sha256;
  final Value<DateiArt> kind;
  final Value<int> pageNo;
  final Value<int?> overlapPrevLines;
  final Value<int> rotation;
  final Value<int?> w;
  final Value<int?> h;
  const ReceiptFilesCompanion({
    this.id = const Value.absent(),
    this.receiptId = const Value.absent(),
    this.uri = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.kind = const Value.absent(),
    this.pageNo = const Value.absent(),
    this.overlapPrevLines = const Value.absent(),
    this.rotation = const Value.absent(),
    this.w = const Value.absent(),
    this.h = const Value.absent(),
  });
  ReceiptFilesCompanion.insert({
    this.id = const Value.absent(),
    required int receiptId,
    required String uri,
    required String sha256,
    required DateiArt kind,
    this.pageNo = const Value.absent(),
    this.overlapPrevLines = const Value.absent(),
    this.rotation = const Value.absent(),
    this.w = const Value.absent(),
    this.h = const Value.absent(),
  }) : receiptId = Value(receiptId),
       uri = Value(uri),
       sha256 = Value(sha256),
       kind = Value(kind);
  static Insertable<ReceiptFileZeile> custom({
    Expression<int>? id,
    Expression<int>? receiptId,
    Expression<String>? uri,
    Expression<String>? sha256,
    Expression<String>? kind,
    Expression<int>? pageNo,
    Expression<int>? overlapPrevLines,
    Expression<int>? rotation,
    Expression<int>? w,
    Expression<int>? h,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (receiptId != null) 'receipt_id': receiptId,
      if (uri != null) 'uri': uri,
      if (sha256 != null) 'sha256': sha256,
      if (kind != null) 'kind': kind,
      if (pageNo != null) 'page_no': pageNo,
      if (overlapPrevLines != null) 'overlap_prev_lines': overlapPrevLines,
      if (rotation != null) 'rotation': rotation,
      if (w != null) 'w': w,
      if (h != null) 'h': h,
    });
  }

  ReceiptFilesCompanion copyWith({
    Value<int>? id,
    Value<int>? receiptId,
    Value<String>? uri,
    Value<String>? sha256,
    Value<DateiArt>? kind,
    Value<int>? pageNo,
    Value<int?>? overlapPrevLines,
    Value<int>? rotation,
    Value<int?>? w,
    Value<int?>? h,
  }) {
    return ReceiptFilesCompanion(
      id: id ?? this.id,
      receiptId: receiptId ?? this.receiptId,
      uri: uri ?? this.uri,
      sha256: sha256 ?? this.sha256,
      kind: kind ?? this.kind,
      pageNo: pageNo ?? this.pageNo,
      overlapPrevLines: overlapPrevLines ?? this.overlapPrevLines,
      rotation: rotation ?? this.rotation,
      w: w ?? this.w,
      h: h ?? this.h,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (receiptId.present) {
      map['receipt_id'] = Variable<int>(receiptId.value);
    }
    if (uri.present) {
      map['uri'] = Variable<String>(uri.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ReceiptFilesTable.$converterkind.toSql(kind.value),
      );
    }
    if (pageNo.present) {
      map['page_no'] = Variable<int>(pageNo.value);
    }
    if (overlapPrevLines.present) {
      map['overlap_prev_lines'] = Variable<int>(overlapPrevLines.value);
    }
    if (rotation.present) {
      map['rotation'] = Variable<int>(rotation.value);
    }
    if (w.present) {
      map['w'] = Variable<int>(w.value);
    }
    if (h.present) {
      map['h'] = Variable<int>(h.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptFilesCompanion(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('uri: $uri, ')
          ..write('sha256: $sha256, ')
          ..write('kind: $kind, ')
          ..write('pageNo: $pageNo, ')
          ..write('overlapPrevLines: $overlapPrevLines, ')
          ..write('rotation: $rotation, ')
          ..write('w: $w, ')
          ..write('h: $h')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<int> parentId = GeneratedColumn<int>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES category (id)',
    ),
  );
  static const VerificationMeta _standardKeyMeta = const VerificationMeta(
    'standardKey',
  );
  @override
  late final GeneratedColumn<String> standardKey = GeneratedColumn<String>(
    'standard_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, parentId, standardKey];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('standard_key')) {
      context.handle(
        _standardKeyMeta,
        standardKey.isAcceptableOrUnknown(
          data['standard_key']!,
          _standardKeyMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent_id'],
      ),
      standardKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}standard_key'],
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }
}

class CategoryZeile extends DataClass implements Insertable<CategoryZeile> {
  final int id;
  final String name;
  final int? parentId;

  /// Schlüssel der mitgelieferten Kategorien (z. B. `obst_gemuese`); der
  /// Anzeigename kommt dann aus den ARB-Dateien. `null` bei eigenen.
  final String? standardKey;
  const CategoryZeile({
    required this.id,
    required this.name,
    this.parentId,
    this.standardKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<int>(parentId);
    }
    if (!nullToAbsent || standardKey != null) {
      map['standard_key'] = Variable<String>(standardKey);
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      standardKey: standardKey == null && nullToAbsent
          ? const Value.absent()
          : Value(standardKey),
    );
  }

  factory CategoryZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryZeile(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      parentId: serializer.fromJson<int?>(json['parentId']),
      standardKey: serializer.fromJson<String?>(json['standardKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'parentId': serializer.toJson<int?>(parentId),
      'standardKey': serializer.toJson<String?>(standardKey),
    };
  }

  CategoryZeile copyWith({
    int? id,
    String? name,
    Value<int?> parentId = const Value.absent(),
    Value<String?> standardKey = const Value.absent(),
  }) => CategoryZeile(
    id: id ?? this.id,
    name: name ?? this.name,
    parentId: parentId.present ? parentId.value : this.parentId,
    standardKey: standardKey.present ? standardKey.value : this.standardKey,
  );
  CategoryZeile copyWithCompanion(CategoriesCompanion data) {
    return CategoryZeile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      standardKey: data.standardKey.present
          ? data.standardKey.value
          : this.standardKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryZeile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId, ')
          ..write('standardKey: $standardKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, parentId, standardKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryZeile &&
          other.id == this.id &&
          other.name == this.name &&
          other.parentId == this.parentId &&
          other.standardKey == this.standardKey);
}

class CategoriesCompanion extends UpdateCompanion<CategoryZeile> {
  final Value<int> id;
  final Value<String> name;
  final Value<int?> parentId;
  final Value<String?> standardKey;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.parentId = const Value.absent(),
    this.standardKey = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.parentId = const Value.absent(),
    this.standardKey = const Value.absent(),
  }) : name = Value(name);
  static Insertable<CategoryZeile> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? parentId,
    Expression<String>? standardKey,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (parentId != null) 'parent_id': parentId,
      if (standardKey != null) 'standard_key': standardKey,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int?>? parentId,
    Value<String?>? standardKey,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      standardKey: standardKey ?? this.standardKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<int>(parentId.value);
    }
    if (standardKey.present) {
      map['standard_key'] = Variable<String>(standardKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId, ')
          ..write('standardKey: $standardKey')
          ..write(')'))
        .toString();
  }
}

class $ItemsTable extends Items with TableInfo<$ItemsTable, ItemZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _receiptIdMeta = const VerificationMeta(
    'receiptId',
  );
  @override
  late final GeneratedColumn<int> receiptId = GeneratedColumn<int>(
    'receipt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES receipt (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _extractionIdMeta = const VerificationMeta(
    'extractionId',
  );
  @override
  late final GeneratedColumn<int> extractionId = GeneratedColumn<int>(
    'extraction_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES extraction (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PositionsTyp, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PositionsTyp>($ItemsTable.$convertertype);
  static const VerificationMeta _sourceLineIdsMeta = const VerificationMeta(
    'sourceLineIds',
  );
  @override
  late final GeneratedColumn<String> sourceLineIds = GeneratedColumn<String>(
    'source_line_ids',
    aliasedName,
    false,
    check: () => sourceLineIds.isNotValue('[]'),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refersToItemIdMeta = const VerificationMeta(
    'refersToItemId',
  );
  @override
  late final GeneratedColumn<int> refersToItemId = GeneratedColumn<int>(
    'refers_to_item_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES item (id)',
    ),
  );
  static const VerificationMeta _nameRawMeta = const VerificationMeta(
    'nameRaw',
  );
  @override
  late final GeneratedColumn<String> nameRaw = GeneratedColumn<String>(
    'name_raw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitPriceCentsMeta = const VerificationMeta(
    'unitPriceCents',
  );
  @override
  late final GeneratedColumn<int> unitPriceCents = GeneratedColumn<int>(
    'unit_price_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountCentsMeta = const VerificationMeta(
    'amountCents',
  );
  @override
  late final GeneratedColumn<int> amountCents = GeneratedColumn<int>(
    'amount_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taxCodeMeta = const VerificationMeta(
    'taxCode',
  );
  @override
  late final GeneratedColumn<String> taxCode = GeneratedColumn<String>(
    'tax_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES category (id)',
    ),
  );
  static const VerificationMeta _categorySourceMeta = const VerificationMeta(
    'categorySource',
  );
  @override
  late final GeneratedColumn<String> categorySource = GeneratedColumn<String>(
    'category_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userEditedMeta = const VerificationMeta(
    'userEdited',
  );
  @override
  late final GeneratedColumn<bool> userEdited = GeneratedColumn<bool>(
    'user_edited',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("user_edited" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    receiptId,
    extractionId,
    position,
    type,
    sourceLineIds,
    refersToItemId,
    nameRaw,
    name,
    qty,
    unit,
    unitPriceCents,
    amountCents,
    taxCode,
    categoryId,
    categorySource,
    confidence,
    userEdited,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receipt_id')) {
      context.handle(
        _receiptIdMeta,
        receiptId.isAcceptableOrUnknown(data['receipt_id']!, _receiptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_receiptIdMeta);
    }
    if (data.containsKey('extraction_id')) {
      context.handle(
        _extractionIdMeta,
        extractionId.isAcceptableOrUnknown(
          data['extraction_id']!,
          _extractionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_extractionIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('source_line_ids')) {
      context.handle(
        _sourceLineIdsMeta,
        sourceLineIds.isAcceptableOrUnknown(
          data['source_line_ids']!,
          _sourceLineIdsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceLineIdsMeta);
    }
    if (data.containsKey('refers_to_item_id')) {
      context.handle(
        _refersToItemIdMeta,
        refersToItemId.isAcceptableOrUnknown(
          data['refers_to_item_id']!,
          _refersToItemIdMeta,
        ),
      );
    }
    if (data.containsKey('name_raw')) {
      context.handle(
        _nameRawMeta,
        nameRaw.isAcceptableOrUnknown(data['name_raw']!, _nameRawMeta),
      );
    } else if (isInserting) {
      context.missing(_nameRawMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('unit_price_cents')) {
      context.handle(
        _unitPriceCentsMeta,
        unitPriceCents.isAcceptableOrUnknown(
          data['unit_price_cents']!,
          _unitPriceCentsMeta,
        ),
      );
    }
    if (data.containsKey('amount_cents')) {
      context.handle(
        _amountCentsMeta,
        amountCents.isAcceptableOrUnknown(
          data['amount_cents']!,
          _amountCentsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentsMeta);
    }
    if (data.containsKey('tax_code')) {
      context.handle(
        _taxCodeMeta,
        taxCode.isAcceptableOrUnknown(data['tax_code']!, _taxCodeMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('category_source')) {
      context.handle(
        _categorySourceMeta,
        categorySource.isAcceptableOrUnknown(
          data['category_source']!,
          _categorySourceMeta,
        ),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('user_edited')) {
      context.handle(
        _userEditedMeta,
        userEdited.isAcceptableOrUnknown(data['user_edited']!, _userEditedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      receiptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receipt_id'],
      )!,
      extractionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}extraction_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      type: $ItemsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      sourceLineIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_line_ids'],
      )!,
      refersToItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refers_to_item_id'],
      ),
      nameRaw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_raw'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      unitPriceCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_price_cents'],
      ),
      amountCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_cents'],
      )!,
      taxCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tax_code'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      categorySource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_source'],
      ),
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      ),
      userEdited: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}user_edited'],
      )!,
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }

  static TypeConverter<PositionsTyp, String> $convertertype = typKonverter;
}

class ItemZeile extends DataClass implements Insertable<ItemZeile> {
  final int id;
  final int receiptId;
  final int extractionId;

  /// Reihenfolge auf dem Bon (0-basiert).
  final int position;
  final PositionsTyp type;

  /// JSON-Liste der OCR-Zeilen-IDs, nie leer.
  final String sourceLineIds;
  final int? refersToItemId;
  final String nameRaw;
  final String name;
  final double? qty;

  /// `stk`, `kg` oder `l`.
  final String? unit;
  final int? unitPriceCents;
  final int amountCents;
  final String? taxCode;
  final int? categoryId;

  /// `gelernt`, `nutzer`, `standard` (Stichworte) oder `bezug` (Rabatt,
  /// Storno: Kategorie des Artikels davor).
  final String? categorySource;

  /// `sicher`, `pruefen` oder `unsicher`.
  final String? confidence;
  final bool userEdited;
  const ItemZeile({
    required this.id,
    required this.receiptId,
    required this.extractionId,
    required this.position,
    required this.type,
    required this.sourceLineIds,
    this.refersToItemId,
    required this.nameRaw,
    required this.name,
    this.qty,
    this.unit,
    this.unitPriceCents,
    required this.amountCents,
    this.taxCode,
    this.categoryId,
    this.categorySource,
    this.confidence,
    required this.userEdited,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['receipt_id'] = Variable<int>(receiptId);
    map['extraction_id'] = Variable<int>(extractionId);
    map['position'] = Variable<int>(position);
    {
      map['type'] = Variable<String>($ItemsTable.$convertertype.toSql(type));
    }
    map['source_line_ids'] = Variable<String>(sourceLineIds);
    if (!nullToAbsent || refersToItemId != null) {
      map['refers_to_item_id'] = Variable<int>(refersToItemId);
    }
    map['name_raw'] = Variable<String>(nameRaw);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || qty != null) {
      map['qty'] = Variable<double>(qty);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || unitPriceCents != null) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents);
    }
    map['amount_cents'] = Variable<int>(amountCents);
    if (!nullToAbsent || taxCode != null) {
      map['tax_code'] = Variable<String>(taxCode);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    if (!nullToAbsent || categorySource != null) {
      map['category_source'] = Variable<String>(categorySource);
    }
    if (!nullToAbsent || confidence != null) {
      map['confidence'] = Variable<String>(confidence);
    }
    map['user_edited'] = Variable<bool>(userEdited);
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      receiptId: Value(receiptId),
      extractionId: Value(extractionId),
      position: Value(position),
      type: Value(type),
      sourceLineIds: Value(sourceLineIds),
      refersToItemId: refersToItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(refersToItemId),
      nameRaw: Value(nameRaw),
      name: Value(name),
      qty: qty == null && nullToAbsent ? const Value.absent() : Value(qty),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      unitPriceCents: unitPriceCents == null && nullToAbsent
          ? const Value.absent()
          : Value(unitPriceCents),
      amountCents: Value(amountCents),
      taxCode: taxCode == null && nullToAbsent
          ? const Value.absent()
          : Value(taxCode),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      categorySource: categorySource == null && nullToAbsent
          ? const Value.absent()
          : Value(categorySource),
      confidence: confidence == null && nullToAbsent
          ? const Value.absent()
          : Value(confidence),
      userEdited: Value(userEdited),
    );
  }

  factory ItemZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemZeile(
      id: serializer.fromJson<int>(json['id']),
      receiptId: serializer.fromJson<int>(json['receiptId']),
      extractionId: serializer.fromJson<int>(json['extractionId']),
      position: serializer.fromJson<int>(json['position']),
      type: serializer.fromJson<PositionsTyp>(json['type']),
      sourceLineIds: serializer.fromJson<String>(json['sourceLineIds']),
      refersToItemId: serializer.fromJson<int?>(json['refersToItemId']),
      nameRaw: serializer.fromJson<String>(json['nameRaw']),
      name: serializer.fromJson<String>(json['name']),
      qty: serializer.fromJson<double?>(json['qty']),
      unit: serializer.fromJson<String?>(json['unit']),
      unitPriceCents: serializer.fromJson<int?>(json['unitPriceCents']),
      amountCents: serializer.fromJson<int>(json['amountCents']),
      taxCode: serializer.fromJson<String?>(json['taxCode']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      categorySource: serializer.fromJson<String?>(json['categorySource']),
      confidence: serializer.fromJson<String?>(json['confidence']),
      userEdited: serializer.fromJson<bool>(json['userEdited']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'receiptId': serializer.toJson<int>(receiptId),
      'extractionId': serializer.toJson<int>(extractionId),
      'position': serializer.toJson<int>(position),
      'type': serializer.toJson<PositionsTyp>(type),
      'sourceLineIds': serializer.toJson<String>(sourceLineIds),
      'refersToItemId': serializer.toJson<int?>(refersToItemId),
      'nameRaw': serializer.toJson<String>(nameRaw),
      'name': serializer.toJson<String>(name),
      'qty': serializer.toJson<double?>(qty),
      'unit': serializer.toJson<String?>(unit),
      'unitPriceCents': serializer.toJson<int?>(unitPriceCents),
      'amountCents': serializer.toJson<int>(amountCents),
      'taxCode': serializer.toJson<String?>(taxCode),
      'categoryId': serializer.toJson<int?>(categoryId),
      'categorySource': serializer.toJson<String?>(categorySource),
      'confidence': serializer.toJson<String?>(confidence),
      'userEdited': serializer.toJson<bool>(userEdited),
    };
  }

  ItemZeile copyWith({
    int? id,
    int? receiptId,
    int? extractionId,
    int? position,
    PositionsTyp? type,
    String? sourceLineIds,
    Value<int?> refersToItemId = const Value.absent(),
    String? nameRaw,
    String? name,
    Value<double?> qty = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    Value<int?> unitPriceCents = const Value.absent(),
    int? amountCents,
    Value<String?> taxCode = const Value.absent(),
    Value<int?> categoryId = const Value.absent(),
    Value<String?> categorySource = const Value.absent(),
    Value<String?> confidence = const Value.absent(),
    bool? userEdited,
  }) => ItemZeile(
    id: id ?? this.id,
    receiptId: receiptId ?? this.receiptId,
    extractionId: extractionId ?? this.extractionId,
    position: position ?? this.position,
    type: type ?? this.type,
    sourceLineIds: sourceLineIds ?? this.sourceLineIds,
    refersToItemId: refersToItemId.present
        ? refersToItemId.value
        : this.refersToItemId,
    nameRaw: nameRaw ?? this.nameRaw,
    name: name ?? this.name,
    qty: qty.present ? qty.value : this.qty,
    unit: unit.present ? unit.value : this.unit,
    unitPriceCents: unitPriceCents.present
        ? unitPriceCents.value
        : this.unitPriceCents,
    amountCents: amountCents ?? this.amountCents,
    taxCode: taxCode.present ? taxCode.value : this.taxCode,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    categorySource: categorySource.present
        ? categorySource.value
        : this.categorySource,
    confidence: confidence.present ? confidence.value : this.confidence,
    userEdited: userEdited ?? this.userEdited,
  );
  ItemZeile copyWithCompanion(ItemsCompanion data) {
    return ItemZeile(
      id: data.id.present ? data.id.value : this.id,
      receiptId: data.receiptId.present ? data.receiptId.value : this.receiptId,
      extractionId: data.extractionId.present
          ? data.extractionId.value
          : this.extractionId,
      position: data.position.present ? data.position.value : this.position,
      type: data.type.present ? data.type.value : this.type,
      sourceLineIds: data.sourceLineIds.present
          ? data.sourceLineIds.value
          : this.sourceLineIds,
      refersToItemId: data.refersToItemId.present
          ? data.refersToItemId.value
          : this.refersToItemId,
      nameRaw: data.nameRaw.present ? data.nameRaw.value : this.nameRaw,
      name: data.name.present ? data.name.value : this.name,
      qty: data.qty.present ? data.qty.value : this.qty,
      unit: data.unit.present ? data.unit.value : this.unit,
      unitPriceCents: data.unitPriceCents.present
          ? data.unitPriceCents.value
          : this.unitPriceCents,
      amountCents: data.amountCents.present
          ? data.amountCents.value
          : this.amountCents,
      taxCode: data.taxCode.present ? data.taxCode.value : this.taxCode,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      categorySource: data.categorySource.present
          ? data.categorySource.value
          : this.categorySource,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      userEdited: data.userEdited.present
          ? data.userEdited.value
          : this.userEdited,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemZeile(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('extractionId: $extractionId, ')
          ..write('position: $position, ')
          ..write('type: $type, ')
          ..write('sourceLineIds: $sourceLineIds, ')
          ..write('refersToItemId: $refersToItemId, ')
          ..write('nameRaw: $nameRaw, ')
          ..write('name: $name, ')
          ..write('qty: $qty, ')
          ..write('unit: $unit, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('amountCents: $amountCents, ')
          ..write('taxCode: $taxCode, ')
          ..write('categoryId: $categoryId, ')
          ..write('categorySource: $categorySource, ')
          ..write('confidence: $confidence, ')
          ..write('userEdited: $userEdited')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    receiptId,
    extractionId,
    position,
    type,
    sourceLineIds,
    refersToItemId,
    nameRaw,
    name,
    qty,
    unit,
    unitPriceCents,
    amountCents,
    taxCode,
    categoryId,
    categorySource,
    confidence,
    userEdited,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemZeile &&
          other.id == this.id &&
          other.receiptId == this.receiptId &&
          other.extractionId == this.extractionId &&
          other.position == this.position &&
          other.type == this.type &&
          other.sourceLineIds == this.sourceLineIds &&
          other.refersToItemId == this.refersToItemId &&
          other.nameRaw == this.nameRaw &&
          other.name == this.name &&
          other.qty == this.qty &&
          other.unit == this.unit &&
          other.unitPriceCents == this.unitPriceCents &&
          other.amountCents == this.amountCents &&
          other.taxCode == this.taxCode &&
          other.categoryId == this.categoryId &&
          other.categorySource == this.categorySource &&
          other.confidence == this.confidence &&
          other.userEdited == this.userEdited);
}

class ItemsCompanion extends UpdateCompanion<ItemZeile> {
  final Value<int> id;
  final Value<int> receiptId;
  final Value<int> extractionId;
  final Value<int> position;
  final Value<PositionsTyp> type;
  final Value<String> sourceLineIds;
  final Value<int?> refersToItemId;
  final Value<String> nameRaw;
  final Value<String> name;
  final Value<double?> qty;
  final Value<String?> unit;
  final Value<int?> unitPriceCents;
  final Value<int> amountCents;
  final Value<String?> taxCode;
  final Value<int?> categoryId;
  final Value<String?> categorySource;
  final Value<String?> confidence;
  final Value<bool> userEdited;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.receiptId = const Value.absent(),
    this.extractionId = const Value.absent(),
    this.position = const Value.absent(),
    this.type = const Value.absent(),
    this.sourceLineIds = const Value.absent(),
    this.refersToItemId = const Value.absent(),
    this.nameRaw = const Value.absent(),
    this.name = const Value.absent(),
    this.qty = const Value.absent(),
    this.unit = const Value.absent(),
    this.unitPriceCents = const Value.absent(),
    this.amountCents = const Value.absent(),
    this.taxCode = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categorySource = const Value.absent(),
    this.confidence = const Value.absent(),
    this.userEdited = const Value.absent(),
  });
  ItemsCompanion.insert({
    this.id = const Value.absent(),
    required int receiptId,
    required int extractionId,
    required int position,
    required PositionsTyp type,
    required String sourceLineIds,
    this.refersToItemId = const Value.absent(),
    required String nameRaw,
    required String name,
    this.qty = const Value.absent(),
    this.unit = const Value.absent(),
    this.unitPriceCents = const Value.absent(),
    required int amountCents,
    this.taxCode = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categorySource = const Value.absent(),
    this.confidence = const Value.absent(),
    this.userEdited = const Value.absent(),
  }) : receiptId = Value(receiptId),
       extractionId = Value(extractionId),
       position = Value(position),
       type = Value(type),
       sourceLineIds = Value(sourceLineIds),
       nameRaw = Value(nameRaw),
       name = Value(name),
       amountCents = Value(amountCents);
  static Insertable<ItemZeile> custom({
    Expression<int>? id,
    Expression<int>? receiptId,
    Expression<int>? extractionId,
    Expression<int>? position,
    Expression<String>? type,
    Expression<String>? sourceLineIds,
    Expression<int>? refersToItemId,
    Expression<String>? nameRaw,
    Expression<String>? name,
    Expression<double>? qty,
    Expression<String>? unit,
    Expression<int>? unitPriceCents,
    Expression<int>? amountCents,
    Expression<String>? taxCode,
    Expression<int>? categoryId,
    Expression<String>? categorySource,
    Expression<String>? confidence,
    Expression<bool>? userEdited,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (receiptId != null) 'receipt_id': receiptId,
      if (extractionId != null) 'extraction_id': extractionId,
      if (position != null) 'position': position,
      if (type != null) 'type': type,
      if (sourceLineIds != null) 'source_line_ids': sourceLineIds,
      if (refersToItemId != null) 'refers_to_item_id': refersToItemId,
      if (nameRaw != null) 'name_raw': nameRaw,
      if (name != null) 'name': name,
      if (qty != null) 'qty': qty,
      if (unit != null) 'unit': unit,
      if (unitPriceCents != null) 'unit_price_cents': unitPriceCents,
      if (amountCents != null) 'amount_cents': amountCents,
      if (taxCode != null) 'tax_code': taxCode,
      if (categoryId != null) 'category_id': categoryId,
      if (categorySource != null) 'category_source': categorySource,
      if (confidence != null) 'confidence': confidence,
      if (userEdited != null) 'user_edited': userEdited,
    });
  }

  ItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? receiptId,
    Value<int>? extractionId,
    Value<int>? position,
    Value<PositionsTyp>? type,
    Value<String>? sourceLineIds,
    Value<int?>? refersToItemId,
    Value<String>? nameRaw,
    Value<String>? name,
    Value<double?>? qty,
    Value<String?>? unit,
    Value<int?>? unitPriceCents,
    Value<int>? amountCents,
    Value<String?>? taxCode,
    Value<int?>? categoryId,
    Value<String?>? categorySource,
    Value<String?>? confidence,
    Value<bool>? userEdited,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      receiptId: receiptId ?? this.receiptId,
      extractionId: extractionId ?? this.extractionId,
      position: position ?? this.position,
      type: type ?? this.type,
      sourceLineIds: sourceLineIds ?? this.sourceLineIds,
      refersToItemId: refersToItemId ?? this.refersToItemId,
      nameRaw: nameRaw ?? this.nameRaw,
      name: name ?? this.name,
      qty: qty ?? this.qty,
      unit: unit ?? this.unit,
      unitPriceCents: unitPriceCents ?? this.unitPriceCents,
      amountCents: amountCents ?? this.amountCents,
      taxCode: taxCode ?? this.taxCode,
      categoryId: categoryId ?? this.categoryId,
      categorySource: categorySource ?? this.categorySource,
      confidence: confidence ?? this.confidence,
      userEdited: userEdited ?? this.userEdited,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (receiptId.present) {
      map['receipt_id'] = Variable<int>(receiptId.value);
    }
    if (extractionId.present) {
      map['extraction_id'] = Variable<int>(extractionId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $ItemsTable.$convertertype.toSql(type.value),
      );
    }
    if (sourceLineIds.present) {
      map['source_line_ids'] = Variable<String>(sourceLineIds.value);
    }
    if (refersToItemId.present) {
      map['refers_to_item_id'] = Variable<int>(refersToItemId.value);
    }
    if (nameRaw.present) {
      map['name_raw'] = Variable<String>(nameRaw.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (unitPriceCents.present) {
      map['unit_price_cents'] = Variable<int>(unitPriceCents.value);
    }
    if (amountCents.present) {
      map['amount_cents'] = Variable<int>(amountCents.value);
    }
    if (taxCode.present) {
      map['tax_code'] = Variable<String>(taxCode.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (categorySource.present) {
      map['category_source'] = Variable<String>(categorySource.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (userEdited.present) {
      map['user_edited'] = Variable<bool>(userEdited.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('extractionId: $extractionId, ')
          ..write('position: $position, ')
          ..write('type: $type, ')
          ..write('sourceLineIds: $sourceLineIds, ')
          ..write('refersToItemId: $refersToItemId, ')
          ..write('nameRaw: $nameRaw, ')
          ..write('name: $name, ')
          ..write('qty: $qty, ')
          ..write('unit: $unit, ')
          ..write('unitPriceCents: $unitPriceCents, ')
          ..write('amountCents: $amountCents, ')
          ..write('taxCode: $taxCode, ')
          ..write('categoryId: $categoryId, ')
          ..write('categorySource: $categorySource, ')
          ..write('confidence: $confidence, ')
          ..write('userEdited: $userEdited')
          ..write(')'))
        .toString();
  }
}

class $TaxLinesTable extends TaxLines
    with TableInfo<$TaxLinesTable, TaxLineZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaxLinesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _receiptIdMeta = const VerificationMeta(
    'receiptId',
  );
  @override
  late final GeneratedColumn<int> receiptId = GeneratedColumn<int>(
    'receipt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES receipt (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratePermilleMeta = const VerificationMeta(
    'ratePermille',
  );
  @override
  late final GeneratedColumn<int> ratePermille = GeneratedColumn<int>(
    'rate_permille',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _netCentsMeta = const VerificationMeta(
    'netCents',
  );
  @override
  late final GeneratedColumn<int> netCents = GeneratedColumn<int>(
    'net_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxCentsMeta = const VerificationMeta(
    'taxCents',
  );
  @override
  late final GeneratedColumn<int> taxCents = GeneratedColumn<int>(
    'tax_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _grossCentsMeta = const VerificationMeta(
    'grossCents',
  );
  @override
  late final GeneratedColumn<int> grossCents = GeneratedColumn<int>(
    'gross_cents',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    receiptId,
    code,
    ratePermille,
    netCents,
    taxCents,
    grossCents,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tax_line';
  @override
  VerificationContext validateIntegrity(
    Insertable<TaxLineZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receipt_id')) {
      context.handle(
        _receiptIdMeta,
        receiptId.isAcceptableOrUnknown(data['receipt_id']!, _receiptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_receiptIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('rate_permille')) {
      context.handle(
        _ratePermilleMeta,
        ratePermille.isAcceptableOrUnknown(
          data['rate_permille']!,
          _ratePermilleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ratePermilleMeta);
    }
    if (data.containsKey('net_cents')) {
      context.handle(
        _netCentsMeta,
        netCents.isAcceptableOrUnknown(data['net_cents']!, _netCentsMeta),
      );
    }
    if (data.containsKey('tax_cents')) {
      context.handle(
        _taxCentsMeta,
        taxCents.isAcceptableOrUnknown(data['tax_cents']!, _taxCentsMeta),
      );
    }
    if (data.containsKey('gross_cents')) {
      context.handle(
        _grossCentsMeta,
        grossCents.isAcceptableOrUnknown(data['gross_cents']!, _grossCentsMeta),
      );
    } else if (isInserting) {
      context.missing(_grossCentsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TaxLineZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TaxLineZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      receiptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receipt_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      ratePermille: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_permille'],
      )!,
      netCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}net_cents'],
      ),
      taxCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_cents'],
      ),
      grossCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gross_cents'],
      )!,
    );
  }

  @override
  $TaxLinesTable createAlias(String alias) {
    return $TaxLinesTable(attachedDatabase, alias);
  }
}

class TaxLineZeile extends DataClass implements Insertable<TaxLineZeile> {
  final int id;
  final int receiptId;
  final String? code;

  /// Promille: 19 % = 190.
  final int ratePermille;
  final int? netCents;
  final int? taxCents;
  final int grossCents;
  const TaxLineZeile({
    required this.id,
    required this.receiptId,
    this.code,
    required this.ratePermille,
    this.netCents,
    this.taxCents,
    required this.grossCents,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['receipt_id'] = Variable<int>(receiptId);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['rate_permille'] = Variable<int>(ratePermille);
    if (!nullToAbsent || netCents != null) {
      map['net_cents'] = Variable<int>(netCents);
    }
    if (!nullToAbsent || taxCents != null) {
      map['tax_cents'] = Variable<int>(taxCents);
    }
    map['gross_cents'] = Variable<int>(grossCents);
    return map;
  }

  TaxLinesCompanion toCompanion(bool nullToAbsent) {
    return TaxLinesCompanion(
      id: Value(id),
      receiptId: Value(receiptId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      ratePermille: Value(ratePermille),
      netCents: netCents == null && nullToAbsent
          ? const Value.absent()
          : Value(netCents),
      taxCents: taxCents == null && nullToAbsent
          ? const Value.absent()
          : Value(taxCents),
      grossCents: Value(grossCents),
    );
  }

  factory TaxLineZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TaxLineZeile(
      id: serializer.fromJson<int>(json['id']),
      receiptId: serializer.fromJson<int>(json['receiptId']),
      code: serializer.fromJson<String?>(json['code']),
      ratePermille: serializer.fromJson<int>(json['ratePermille']),
      netCents: serializer.fromJson<int?>(json['netCents']),
      taxCents: serializer.fromJson<int?>(json['taxCents']),
      grossCents: serializer.fromJson<int>(json['grossCents']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'receiptId': serializer.toJson<int>(receiptId),
      'code': serializer.toJson<String?>(code),
      'ratePermille': serializer.toJson<int>(ratePermille),
      'netCents': serializer.toJson<int?>(netCents),
      'taxCents': serializer.toJson<int?>(taxCents),
      'grossCents': serializer.toJson<int>(grossCents),
    };
  }

  TaxLineZeile copyWith({
    int? id,
    int? receiptId,
    Value<String?> code = const Value.absent(),
    int? ratePermille,
    Value<int?> netCents = const Value.absent(),
    Value<int?> taxCents = const Value.absent(),
    int? grossCents,
  }) => TaxLineZeile(
    id: id ?? this.id,
    receiptId: receiptId ?? this.receiptId,
    code: code.present ? code.value : this.code,
    ratePermille: ratePermille ?? this.ratePermille,
    netCents: netCents.present ? netCents.value : this.netCents,
    taxCents: taxCents.present ? taxCents.value : this.taxCents,
    grossCents: grossCents ?? this.grossCents,
  );
  TaxLineZeile copyWithCompanion(TaxLinesCompanion data) {
    return TaxLineZeile(
      id: data.id.present ? data.id.value : this.id,
      receiptId: data.receiptId.present ? data.receiptId.value : this.receiptId,
      code: data.code.present ? data.code.value : this.code,
      ratePermille: data.ratePermille.present
          ? data.ratePermille.value
          : this.ratePermille,
      netCents: data.netCents.present ? data.netCents.value : this.netCents,
      taxCents: data.taxCents.present ? data.taxCents.value : this.taxCents,
      grossCents: data.grossCents.present
          ? data.grossCents.value
          : this.grossCents,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TaxLineZeile(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('code: $code, ')
          ..write('ratePermille: $ratePermille, ')
          ..write('netCents: $netCents, ')
          ..write('taxCents: $taxCents, ')
          ..write('grossCents: $grossCents')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    receiptId,
    code,
    ratePermille,
    netCents,
    taxCents,
    grossCents,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TaxLineZeile &&
          other.id == this.id &&
          other.receiptId == this.receiptId &&
          other.code == this.code &&
          other.ratePermille == this.ratePermille &&
          other.netCents == this.netCents &&
          other.taxCents == this.taxCents &&
          other.grossCents == this.grossCents);
}

class TaxLinesCompanion extends UpdateCompanion<TaxLineZeile> {
  final Value<int> id;
  final Value<int> receiptId;
  final Value<String?> code;
  final Value<int> ratePermille;
  final Value<int?> netCents;
  final Value<int?> taxCents;
  final Value<int> grossCents;
  const TaxLinesCompanion({
    this.id = const Value.absent(),
    this.receiptId = const Value.absent(),
    this.code = const Value.absent(),
    this.ratePermille = const Value.absent(),
    this.netCents = const Value.absent(),
    this.taxCents = const Value.absent(),
    this.grossCents = const Value.absent(),
  });
  TaxLinesCompanion.insert({
    this.id = const Value.absent(),
    required int receiptId,
    this.code = const Value.absent(),
    required int ratePermille,
    this.netCents = const Value.absent(),
    this.taxCents = const Value.absent(),
    required int grossCents,
  }) : receiptId = Value(receiptId),
       ratePermille = Value(ratePermille),
       grossCents = Value(grossCents);
  static Insertable<TaxLineZeile> custom({
    Expression<int>? id,
    Expression<int>? receiptId,
    Expression<String>? code,
    Expression<int>? ratePermille,
    Expression<int>? netCents,
    Expression<int>? taxCents,
    Expression<int>? grossCents,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (receiptId != null) 'receipt_id': receiptId,
      if (code != null) 'code': code,
      if (ratePermille != null) 'rate_permille': ratePermille,
      if (netCents != null) 'net_cents': netCents,
      if (taxCents != null) 'tax_cents': taxCents,
      if (grossCents != null) 'gross_cents': grossCents,
    });
  }

  TaxLinesCompanion copyWith({
    Value<int>? id,
    Value<int>? receiptId,
    Value<String?>? code,
    Value<int>? ratePermille,
    Value<int?>? netCents,
    Value<int?>? taxCents,
    Value<int>? grossCents,
  }) {
    return TaxLinesCompanion(
      id: id ?? this.id,
      receiptId: receiptId ?? this.receiptId,
      code: code ?? this.code,
      ratePermille: ratePermille ?? this.ratePermille,
      netCents: netCents ?? this.netCents,
      taxCents: taxCents ?? this.taxCents,
      grossCents: grossCents ?? this.grossCents,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (receiptId.present) {
      map['receipt_id'] = Variable<int>(receiptId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (ratePermille.present) {
      map['rate_permille'] = Variable<int>(ratePermille.value);
    }
    if (netCents.present) {
      map['net_cents'] = Variable<int>(netCents.value);
    }
    if (taxCents.present) {
      map['tax_cents'] = Variable<int>(taxCents.value);
    }
    if (grossCents.present) {
      map['gross_cents'] = Variable<int>(grossCents.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaxLinesCompanion(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('code: $code, ')
          ..write('ratePermille: $ratePermille, ')
          ..write('netCents: $netCents, ')
          ..write('taxCents: $taxCents, ')
          ..write('grossCents: $grossCents')
          ..write(')'))
        .toString();
  }
}

class $StoreProfilesTable extends StoreProfiles
    with TableInfo<$StoreProfilesTable, StoreProfileZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<int> storeId = GeneratedColumn<int>(
    'store_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES store (id)',
    ),
  );
  static const VerificationMeta _chainMeta = const VerificationMeta('chain');
  @override
  late final GeneratedColumn<String> chain = GeneratedColumn<String>(
    'chain',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceColRelXMeta = const VerificationMeta(
    'priceColRelX',
  );
  @override
  late final GeneratedColumn<double> priceColRelX = GeneratedColumn<double>(
    'price_col_rel_x',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxCodesMeta = const VerificationMeta(
    'taxCodes',
  );
  @override
  late final GeneratedColumn<String> taxCodes = GeneratedColumn<String>(
    'tax_codes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qtyLayoutMeta = const VerificationMeta(
    'qtyLayout',
  );
  @override
  late final GeneratedColumn<String> qtyLayout = GeneratedColumn<String>(
    'qty_layout',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zoneMarkersMeta = const VerificationMeta(
    'zoneMarkers',
  );
  @override
  late final GeneratedColumn<String> zoneMarkers = GeneratedColumn<String>(
    'zone_markers',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nonItemPatternsMeta = const VerificationMeta(
    'nonItemPatterns',
  );
  @override
  late final GeneratedColumn<String> nonItemPatterns = GeneratedColumn<String>(
    'non_item_patterns',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _learnedFromCountMeta = const VerificationMeta(
    'learnedFromCount',
  );
  @override
  late final GeneratedColumn<int> learnedFromCount = GeneratedColumn<int>(
    'learned_from_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    chain,
    priceColRelX,
    taxCodes,
    qtyLayout,
    zoneMarkers,
    nonItemPatterns,
    learnedFromCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<StoreProfileZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    }
    if (data.containsKey('chain')) {
      context.handle(
        _chainMeta,
        chain.isAcceptableOrUnknown(data['chain']!, _chainMeta),
      );
    }
    if (data.containsKey('price_col_rel_x')) {
      context.handle(
        _priceColRelXMeta,
        priceColRelX.isAcceptableOrUnknown(
          data['price_col_rel_x']!,
          _priceColRelXMeta,
        ),
      );
    }
    if (data.containsKey('tax_codes')) {
      context.handle(
        _taxCodesMeta,
        taxCodes.isAcceptableOrUnknown(data['tax_codes']!, _taxCodesMeta),
      );
    }
    if (data.containsKey('qty_layout')) {
      context.handle(
        _qtyLayoutMeta,
        qtyLayout.isAcceptableOrUnknown(data['qty_layout']!, _qtyLayoutMeta),
      );
    }
    if (data.containsKey('zone_markers')) {
      context.handle(
        _zoneMarkersMeta,
        zoneMarkers.isAcceptableOrUnknown(
          data['zone_markers']!,
          _zoneMarkersMeta,
        ),
      );
    }
    if (data.containsKey('non_item_patterns')) {
      context.handle(
        _nonItemPatternsMeta,
        nonItemPatterns.isAcceptableOrUnknown(
          data['non_item_patterns']!,
          _nonItemPatternsMeta,
        ),
      );
    }
    if (data.containsKey('learned_from_count')) {
      context.handle(
        _learnedFromCountMeta,
        learnedFromCount.isAcceptableOrUnknown(
          data['learned_from_count']!,
          _learnedFromCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoreProfileZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreProfileZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}store_id'],
      ),
      chain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chain'],
      ),
      priceColRelX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_col_rel_x'],
      ),
      taxCodes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tax_codes'],
      ),
      qtyLayout: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qty_layout'],
      ),
      zoneMarkers: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zone_markers'],
      ),
      nonItemPatterns: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}non_item_patterns'],
      ),
      learnedFromCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}learned_from_count'],
      )!,
    );
  }

  @override
  $StoreProfilesTable createAlias(String alias) {
    return $StoreProfilesTable(attachedDatabase, alias);
  }
}

class StoreProfileZeile extends DataClass
    implements Insertable<StoreProfileZeile> {
  final int id;
  final int? storeId;
  final String? chain;
  final double? priceColRelX;
  final String? taxCodes;
  final String? qtyLayout;
  final String? zoneMarkers;
  final String? nonItemPatterns;
  final int learnedFromCount;
  const StoreProfileZeile({
    required this.id,
    this.storeId,
    this.chain,
    this.priceColRelX,
    this.taxCodes,
    this.qtyLayout,
    this.zoneMarkers,
    this.nonItemPatterns,
    required this.learnedFromCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || storeId != null) {
      map['store_id'] = Variable<int>(storeId);
    }
    if (!nullToAbsent || chain != null) {
      map['chain'] = Variable<String>(chain);
    }
    if (!nullToAbsent || priceColRelX != null) {
      map['price_col_rel_x'] = Variable<double>(priceColRelX);
    }
    if (!nullToAbsent || taxCodes != null) {
      map['tax_codes'] = Variable<String>(taxCodes);
    }
    if (!nullToAbsent || qtyLayout != null) {
      map['qty_layout'] = Variable<String>(qtyLayout);
    }
    if (!nullToAbsent || zoneMarkers != null) {
      map['zone_markers'] = Variable<String>(zoneMarkers);
    }
    if (!nullToAbsent || nonItemPatterns != null) {
      map['non_item_patterns'] = Variable<String>(nonItemPatterns);
    }
    map['learned_from_count'] = Variable<int>(learnedFromCount);
    return map;
  }

  StoreProfilesCompanion toCompanion(bool nullToAbsent) {
    return StoreProfilesCompanion(
      id: Value(id),
      storeId: storeId == null && nullToAbsent
          ? const Value.absent()
          : Value(storeId),
      chain: chain == null && nullToAbsent
          ? const Value.absent()
          : Value(chain),
      priceColRelX: priceColRelX == null && nullToAbsent
          ? const Value.absent()
          : Value(priceColRelX),
      taxCodes: taxCodes == null && nullToAbsent
          ? const Value.absent()
          : Value(taxCodes),
      qtyLayout: qtyLayout == null && nullToAbsent
          ? const Value.absent()
          : Value(qtyLayout),
      zoneMarkers: zoneMarkers == null && nullToAbsent
          ? const Value.absent()
          : Value(zoneMarkers),
      nonItemPatterns: nonItemPatterns == null && nullToAbsent
          ? const Value.absent()
          : Value(nonItemPatterns),
      learnedFromCount: Value(learnedFromCount),
    );
  }

  factory StoreProfileZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreProfileZeile(
      id: serializer.fromJson<int>(json['id']),
      storeId: serializer.fromJson<int?>(json['storeId']),
      chain: serializer.fromJson<String?>(json['chain']),
      priceColRelX: serializer.fromJson<double?>(json['priceColRelX']),
      taxCodes: serializer.fromJson<String?>(json['taxCodes']),
      qtyLayout: serializer.fromJson<String?>(json['qtyLayout']),
      zoneMarkers: serializer.fromJson<String?>(json['zoneMarkers']),
      nonItemPatterns: serializer.fromJson<String?>(json['nonItemPatterns']),
      learnedFromCount: serializer.fromJson<int>(json['learnedFromCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storeId': serializer.toJson<int?>(storeId),
      'chain': serializer.toJson<String?>(chain),
      'priceColRelX': serializer.toJson<double?>(priceColRelX),
      'taxCodes': serializer.toJson<String?>(taxCodes),
      'qtyLayout': serializer.toJson<String?>(qtyLayout),
      'zoneMarkers': serializer.toJson<String?>(zoneMarkers),
      'nonItemPatterns': serializer.toJson<String?>(nonItemPatterns),
      'learnedFromCount': serializer.toJson<int>(learnedFromCount),
    };
  }

  StoreProfileZeile copyWith({
    int? id,
    Value<int?> storeId = const Value.absent(),
    Value<String?> chain = const Value.absent(),
    Value<double?> priceColRelX = const Value.absent(),
    Value<String?> taxCodes = const Value.absent(),
    Value<String?> qtyLayout = const Value.absent(),
    Value<String?> zoneMarkers = const Value.absent(),
    Value<String?> nonItemPatterns = const Value.absent(),
    int? learnedFromCount,
  }) => StoreProfileZeile(
    id: id ?? this.id,
    storeId: storeId.present ? storeId.value : this.storeId,
    chain: chain.present ? chain.value : this.chain,
    priceColRelX: priceColRelX.present ? priceColRelX.value : this.priceColRelX,
    taxCodes: taxCodes.present ? taxCodes.value : this.taxCodes,
    qtyLayout: qtyLayout.present ? qtyLayout.value : this.qtyLayout,
    zoneMarkers: zoneMarkers.present ? zoneMarkers.value : this.zoneMarkers,
    nonItemPatterns: nonItemPatterns.present
        ? nonItemPatterns.value
        : this.nonItemPatterns,
    learnedFromCount: learnedFromCount ?? this.learnedFromCount,
  );
  StoreProfileZeile copyWithCompanion(StoreProfilesCompanion data) {
    return StoreProfileZeile(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      chain: data.chain.present ? data.chain.value : this.chain,
      priceColRelX: data.priceColRelX.present
          ? data.priceColRelX.value
          : this.priceColRelX,
      taxCodes: data.taxCodes.present ? data.taxCodes.value : this.taxCodes,
      qtyLayout: data.qtyLayout.present ? data.qtyLayout.value : this.qtyLayout,
      zoneMarkers: data.zoneMarkers.present
          ? data.zoneMarkers.value
          : this.zoneMarkers,
      nonItemPatterns: data.nonItemPatterns.present
          ? data.nonItemPatterns.value
          : this.nonItemPatterns,
      learnedFromCount: data.learnedFromCount.present
          ? data.learnedFromCount.value
          : this.learnedFromCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreProfileZeile(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('chain: $chain, ')
          ..write('priceColRelX: $priceColRelX, ')
          ..write('taxCodes: $taxCodes, ')
          ..write('qtyLayout: $qtyLayout, ')
          ..write('zoneMarkers: $zoneMarkers, ')
          ..write('nonItemPatterns: $nonItemPatterns, ')
          ..write('learnedFromCount: $learnedFromCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    storeId,
    chain,
    priceColRelX,
    taxCodes,
    qtyLayout,
    zoneMarkers,
    nonItemPatterns,
    learnedFromCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreProfileZeile &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.chain == this.chain &&
          other.priceColRelX == this.priceColRelX &&
          other.taxCodes == this.taxCodes &&
          other.qtyLayout == this.qtyLayout &&
          other.zoneMarkers == this.zoneMarkers &&
          other.nonItemPatterns == this.nonItemPatterns &&
          other.learnedFromCount == this.learnedFromCount);
}

class StoreProfilesCompanion extends UpdateCompanion<StoreProfileZeile> {
  final Value<int> id;
  final Value<int?> storeId;
  final Value<String?> chain;
  final Value<double?> priceColRelX;
  final Value<String?> taxCodes;
  final Value<String?> qtyLayout;
  final Value<String?> zoneMarkers;
  final Value<String?> nonItemPatterns;
  final Value<int> learnedFromCount;
  const StoreProfilesCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.chain = const Value.absent(),
    this.priceColRelX = const Value.absent(),
    this.taxCodes = const Value.absent(),
    this.qtyLayout = const Value.absent(),
    this.zoneMarkers = const Value.absent(),
    this.nonItemPatterns = const Value.absent(),
    this.learnedFromCount = const Value.absent(),
  });
  StoreProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.chain = const Value.absent(),
    this.priceColRelX = const Value.absent(),
    this.taxCodes = const Value.absent(),
    this.qtyLayout = const Value.absent(),
    this.zoneMarkers = const Value.absent(),
    this.nonItemPatterns = const Value.absent(),
    this.learnedFromCount = const Value.absent(),
  });
  static Insertable<StoreProfileZeile> custom({
    Expression<int>? id,
    Expression<int>? storeId,
    Expression<String>? chain,
    Expression<double>? priceColRelX,
    Expression<String>? taxCodes,
    Expression<String>? qtyLayout,
    Expression<String>? zoneMarkers,
    Expression<String>? nonItemPatterns,
    Expression<int>? learnedFromCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (chain != null) 'chain': chain,
      if (priceColRelX != null) 'price_col_rel_x': priceColRelX,
      if (taxCodes != null) 'tax_codes': taxCodes,
      if (qtyLayout != null) 'qty_layout': qtyLayout,
      if (zoneMarkers != null) 'zone_markers': zoneMarkers,
      if (nonItemPatterns != null) 'non_item_patterns': nonItemPatterns,
      if (learnedFromCount != null) 'learned_from_count': learnedFromCount,
    });
  }

  StoreProfilesCompanion copyWith({
    Value<int>? id,
    Value<int?>? storeId,
    Value<String?>? chain,
    Value<double?>? priceColRelX,
    Value<String?>? taxCodes,
    Value<String?>? qtyLayout,
    Value<String?>? zoneMarkers,
    Value<String?>? nonItemPatterns,
    Value<int>? learnedFromCount,
  }) {
    return StoreProfilesCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      chain: chain ?? this.chain,
      priceColRelX: priceColRelX ?? this.priceColRelX,
      taxCodes: taxCodes ?? this.taxCodes,
      qtyLayout: qtyLayout ?? this.qtyLayout,
      zoneMarkers: zoneMarkers ?? this.zoneMarkers,
      nonItemPatterns: nonItemPatterns ?? this.nonItemPatterns,
      learnedFromCount: learnedFromCount ?? this.learnedFromCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<int>(storeId.value);
    }
    if (chain.present) {
      map['chain'] = Variable<String>(chain.value);
    }
    if (priceColRelX.present) {
      map['price_col_rel_x'] = Variable<double>(priceColRelX.value);
    }
    if (taxCodes.present) {
      map['tax_codes'] = Variable<String>(taxCodes.value);
    }
    if (qtyLayout.present) {
      map['qty_layout'] = Variable<String>(qtyLayout.value);
    }
    if (zoneMarkers.present) {
      map['zone_markers'] = Variable<String>(zoneMarkers.value);
    }
    if (nonItemPatterns.present) {
      map['non_item_patterns'] = Variable<String>(nonItemPatterns.value);
    }
    if (learnedFromCount.present) {
      map['learned_from_count'] = Variable<int>(learnedFromCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoreProfilesCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('chain: $chain, ')
          ..write('priceColRelX: $priceColRelX, ')
          ..write('taxCodes: $taxCodes, ')
          ..write('qtyLayout: $qtyLayout, ')
          ..write('zoneMarkers: $zoneMarkers, ')
          ..write('nonItemPatterns: $nonItemPatterns, ')
          ..write('learnedFromCount: $learnedFromCount')
          ..write(')'))
        .toString();
  }
}

class $ItemDictionaryTable extends ItemDictionary
    with TableInfo<$ItemDictionaryTable, ItemDictionaryZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemDictionaryTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<int> storeId = GeneratedColumn<int>(
    'store_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES store (id)',
    ),
  );
  static const VerificationMeta _chainMeta = const VerificationMeta('chain');
  @override
  late final GeneratedColumn<String> chain = GeneratedColumn<String>(
    'chain',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rawNormMeta = const VerificationMeta(
    'rawNorm',
  );
  @override
  late final GeneratedColumn<String> rawNorm = GeneratedColumn<String>(
    'raw_norm',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cleanNameMeta = const VerificationMeta(
    'cleanName',
  );
  @override
  late final GeneratedColumn<String> cleanName = GeneratedColumn<String>(
    'clean_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES category (id)',
    ),
  );
  static const VerificationMeta _hitsMeta = const VerificationMeta('hits');
  @override
  late final GeneratedColumn<int> hits = GeneratedColumn<int>(
    'hits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    storeId,
    chain,
    rawNorm,
    cleanName,
    categoryId,
    hits,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_dictionary';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemDictionaryZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    }
    if (data.containsKey('chain')) {
      context.handle(
        _chainMeta,
        chain.isAcceptableOrUnknown(data['chain']!, _chainMeta),
      );
    }
    if (data.containsKey('raw_norm')) {
      context.handle(
        _rawNormMeta,
        rawNorm.isAcceptableOrUnknown(data['raw_norm']!, _rawNormMeta),
      );
    } else if (isInserting) {
      context.missing(_rawNormMeta);
    }
    if (data.containsKey('clean_name')) {
      context.handle(
        _cleanNameMeta,
        cleanName.isAcceptableOrUnknown(data['clean_name']!, _cleanNameMeta),
      );
    } else if (isInserting) {
      context.missing(_cleanNameMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('hits')) {
      context.handle(
        _hitsMeta,
        hits.isAcceptableOrUnknown(data['hits']!, _hitsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemDictionaryZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemDictionaryZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}store_id'],
      ),
      chain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chain'],
      ),
      rawNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_norm'],
      )!,
      cleanName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clean_name'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      hits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hits'],
      )!,
    );
  }

  @override
  $ItemDictionaryTable createAlias(String alias) {
    return $ItemDictionaryTable(attachedDatabase, alias);
  }
}

class ItemDictionaryZeile extends DataClass
    implements Insertable<ItemDictionaryZeile> {
  final int id;
  final int? storeId;
  final String? chain;
  final String rawNorm;
  final String cleanName;
  final int? categoryId;
  final int hits;
  const ItemDictionaryZeile({
    required this.id,
    this.storeId,
    this.chain,
    required this.rawNorm,
    required this.cleanName,
    this.categoryId,
    required this.hits,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || storeId != null) {
      map['store_id'] = Variable<int>(storeId);
    }
    if (!nullToAbsent || chain != null) {
      map['chain'] = Variable<String>(chain);
    }
    map['raw_norm'] = Variable<String>(rawNorm);
    map['clean_name'] = Variable<String>(cleanName);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['hits'] = Variable<int>(hits);
    return map;
  }

  ItemDictionaryCompanion toCompanion(bool nullToAbsent) {
    return ItemDictionaryCompanion(
      id: Value(id),
      storeId: storeId == null && nullToAbsent
          ? const Value.absent()
          : Value(storeId),
      chain: chain == null && nullToAbsent
          ? const Value.absent()
          : Value(chain),
      rawNorm: Value(rawNorm),
      cleanName: Value(cleanName),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      hits: Value(hits),
    );
  }

  factory ItemDictionaryZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemDictionaryZeile(
      id: serializer.fromJson<int>(json['id']),
      storeId: serializer.fromJson<int?>(json['storeId']),
      chain: serializer.fromJson<String?>(json['chain']),
      rawNorm: serializer.fromJson<String>(json['rawNorm']),
      cleanName: serializer.fromJson<String>(json['cleanName']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      hits: serializer.fromJson<int>(json['hits']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'storeId': serializer.toJson<int?>(storeId),
      'chain': serializer.toJson<String?>(chain),
      'rawNorm': serializer.toJson<String>(rawNorm),
      'cleanName': serializer.toJson<String>(cleanName),
      'categoryId': serializer.toJson<int?>(categoryId),
      'hits': serializer.toJson<int>(hits),
    };
  }

  ItemDictionaryZeile copyWith({
    int? id,
    Value<int?> storeId = const Value.absent(),
    Value<String?> chain = const Value.absent(),
    String? rawNorm,
    String? cleanName,
    Value<int?> categoryId = const Value.absent(),
    int? hits,
  }) => ItemDictionaryZeile(
    id: id ?? this.id,
    storeId: storeId.present ? storeId.value : this.storeId,
    chain: chain.present ? chain.value : this.chain,
    rawNorm: rawNorm ?? this.rawNorm,
    cleanName: cleanName ?? this.cleanName,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    hits: hits ?? this.hits,
  );
  ItemDictionaryZeile copyWithCompanion(ItemDictionaryCompanion data) {
    return ItemDictionaryZeile(
      id: data.id.present ? data.id.value : this.id,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      chain: data.chain.present ? data.chain.value : this.chain,
      rawNorm: data.rawNorm.present ? data.rawNorm.value : this.rawNorm,
      cleanName: data.cleanName.present ? data.cleanName.value : this.cleanName,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      hits: data.hits.present ? data.hits.value : this.hits,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemDictionaryZeile(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('chain: $chain, ')
          ..write('rawNorm: $rawNorm, ')
          ..write('cleanName: $cleanName, ')
          ..write('categoryId: $categoryId, ')
          ..write('hits: $hits')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, storeId, chain, rawNorm, cleanName, categoryId, hits);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemDictionaryZeile &&
          other.id == this.id &&
          other.storeId == this.storeId &&
          other.chain == this.chain &&
          other.rawNorm == this.rawNorm &&
          other.cleanName == this.cleanName &&
          other.categoryId == this.categoryId &&
          other.hits == this.hits);
}

class ItemDictionaryCompanion extends UpdateCompanion<ItemDictionaryZeile> {
  final Value<int> id;
  final Value<int?> storeId;
  final Value<String?> chain;
  final Value<String> rawNorm;
  final Value<String> cleanName;
  final Value<int?> categoryId;
  final Value<int> hits;
  const ItemDictionaryCompanion({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.chain = const Value.absent(),
    this.rawNorm = const Value.absent(),
    this.cleanName = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.hits = const Value.absent(),
  });
  ItemDictionaryCompanion.insert({
    this.id = const Value.absent(),
    this.storeId = const Value.absent(),
    this.chain = const Value.absent(),
    required String rawNorm,
    required String cleanName,
    this.categoryId = const Value.absent(),
    this.hits = const Value.absent(),
  }) : rawNorm = Value(rawNorm),
       cleanName = Value(cleanName);
  static Insertable<ItemDictionaryZeile> custom({
    Expression<int>? id,
    Expression<int>? storeId,
    Expression<String>? chain,
    Expression<String>? rawNorm,
    Expression<String>? cleanName,
    Expression<int>? categoryId,
    Expression<int>? hits,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (storeId != null) 'store_id': storeId,
      if (chain != null) 'chain': chain,
      if (rawNorm != null) 'raw_norm': rawNorm,
      if (cleanName != null) 'clean_name': cleanName,
      if (categoryId != null) 'category_id': categoryId,
      if (hits != null) 'hits': hits,
    });
  }

  ItemDictionaryCompanion copyWith({
    Value<int>? id,
    Value<int?>? storeId,
    Value<String?>? chain,
    Value<String>? rawNorm,
    Value<String>? cleanName,
    Value<int?>? categoryId,
    Value<int>? hits,
  }) {
    return ItemDictionaryCompanion(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      chain: chain ?? this.chain,
      rawNorm: rawNorm ?? this.rawNorm,
      cleanName: cleanName ?? this.cleanName,
      categoryId: categoryId ?? this.categoryId,
      hits: hits ?? this.hits,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<int>(storeId.value);
    }
    if (chain.present) {
      map['chain'] = Variable<String>(chain.value);
    }
    if (rawNorm.present) {
      map['raw_norm'] = Variable<String>(rawNorm.value);
    }
    if (cleanName.present) {
      map['clean_name'] = Variable<String>(cleanName.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (hits.present) {
      map['hits'] = Variable<int>(hits.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemDictionaryCompanion(')
          ..write('id: $id, ')
          ..write('storeId: $storeId, ')
          ..write('chain: $chain, ')
          ..write('rawNorm: $rawNorm, ')
          ..write('cleanName: $cleanName, ')
          ..write('categoryId: $categoryId, ')
          ..write('hits: $hits')
          ..write(')'))
        .toString();
  }
}

class $CorrectionsTable extends Corrections
    with TableInfo<$CorrectionsTable, CorrectionZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CorrectionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _receiptIdMeta = const VerificationMeta(
    'receiptId',
  );
  @override
  late final GeneratedColumn<int> receiptId = GeneratedColumn<int>(
    'receipt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES receipt (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<int> itemId = GeneratedColumn<int>(
    'item_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _beforeJsonMeta = const VerificationMeta(
    'beforeJson',
  );
  @override
  late final GeneratedColumn<String> beforeJson = GeneratedColumn<String>(
    'before_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _afterJsonMeta = const VerificationMeta(
    'afterJson',
  );
  @override
  late final GeneratedColumn<String> afterJson = GeneratedColumn<String>(
    'after_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lineIdsMeta = const VerificationMeta(
    'lineIds',
  );
  @override
  late final GeneratedColumn<String> lineIds = GeneratedColumn<String>(
    'line_ids',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    receiptId,
    itemId,
    kind,
    beforeJson,
    afterJson,
    lineIds,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'correction';
  @override
  VerificationContext validateIntegrity(
    Insertable<CorrectionZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receipt_id')) {
      context.handle(
        _receiptIdMeta,
        receiptId.isAcceptableOrUnknown(data['receipt_id']!, _receiptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_receiptIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('before_json')) {
      context.handle(
        _beforeJsonMeta,
        beforeJson.isAcceptableOrUnknown(data['before_json']!, _beforeJsonMeta),
      );
    }
    if (data.containsKey('after_json')) {
      context.handle(
        _afterJsonMeta,
        afterJson.isAcceptableOrUnknown(data['after_json']!, _afterJsonMeta),
      );
    }
    if (data.containsKey('line_ids')) {
      context.handle(
        _lineIdsMeta,
        lineIds.isAcceptableOrUnknown(data['line_ids']!, _lineIdsMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CorrectionZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CorrectionZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      receiptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receipt_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_id'],
      ),
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      beforeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}before_json'],
      ),
      afterJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}after_json'],
      ),
      lineIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}line_ids'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CorrectionsTable createAlias(String alias) {
    return $CorrectionsTable(attachedDatabase, alias);
  }
}

class CorrectionZeile extends DataClass implements Insertable<CorrectionZeile> {
  final int id;
  final int receiptId;
  final int? itemId;
  final String kind;
  final String? beforeJson;
  final String? afterJson;
  final String? lineIds;
  final DateTime createdAt;
  const CorrectionZeile({
    required this.id,
    required this.receiptId,
    this.itemId,
    required this.kind,
    this.beforeJson,
    this.afterJson,
    this.lineIds,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['receipt_id'] = Variable<int>(receiptId);
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<int>(itemId);
    }
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || beforeJson != null) {
      map['before_json'] = Variable<String>(beforeJson);
    }
    if (!nullToAbsent || afterJson != null) {
      map['after_json'] = Variable<String>(afterJson);
    }
    if (!nullToAbsent || lineIds != null) {
      map['line_ids'] = Variable<String>(lineIds);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CorrectionsCompanion toCompanion(bool nullToAbsent) {
    return CorrectionsCompanion(
      id: Value(id),
      receiptId: Value(receiptId),
      itemId: itemId == null && nullToAbsent
          ? const Value.absent()
          : Value(itemId),
      kind: Value(kind),
      beforeJson: beforeJson == null && nullToAbsent
          ? const Value.absent()
          : Value(beforeJson),
      afterJson: afterJson == null && nullToAbsent
          ? const Value.absent()
          : Value(afterJson),
      lineIds: lineIds == null && nullToAbsent
          ? const Value.absent()
          : Value(lineIds),
      createdAt: Value(createdAt),
    );
  }

  factory CorrectionZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CorrectionZeile(
      id: serializer.fromJson<int>(json['id']),
      receiptId: serializer.fromJson<int>(json['receiptId']),
      itemId: serializer.fromJson<int?>(json['itemId']),
      kind: serializer.fromJson<String>(json['kind']),
      beforeJson: serializer.fromJson<String?>(json['beforeJson']),
      afterJson: serializer.fromJson<String?>(json['afterJson']),
      lineIds: serializer.fromJson<String?>(json['lineIds']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'receiptId': serializer.toJson<int>(receiptId),
      'itemId': serializer.toJson<int?>(itemId),
      'kind': serializer.toJson<String>(kind),
      'beforeJson': serializer.toJson<String?>(beforeJson),
      'afterJson': serializer.toJson<String?>(afterJson),
      'lineIds': serializer.toJson<String?>(lineIds),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CorrectionZeile copyWith({
    int? id,
    int? receiptId,
    Value<int?> itemId = const Value.absent(),
    String? kind,
    Value<String?> beforeJson = const Value.absent(),
    Value<String?> afterJson = const Value.absent(),
    Value<String?> lineIds = const Value.absent(),
    DateTime? createdAt,
  }) => CorrectionZeile(
    id: id ?? this.id,
    receiptId: receiptId ?? this.receiptId,
    itemId: itemId.present ? itemId.value : this.itemId,
    kind: kind ?? this.kind,
    beforeJson: beforeJson.present ? beforeJson.value : this.beforeJson,
    afterJson: afterJson.present ? afterJson.value : this.afterJson,
    lineIds: lineIds.present ? lineIds.value : this.lineIds,
    createdAt: createdAt ?? this.createdAt,
  );
  CorrectionZeile copyWithCompanion(CorrectionsCompanion data) {
    return CorrectionZeile(
      id: data.id.present ? data.id.value : this.id,
      receiptId: data.receiptId.present ? data.receiptId.value : this.receiptId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      kind: data.kind.present ? data.kind.value : this.kind,
      beforeJson: data.beforeJson.present
          ? data.beforeJson.value
          : this.beforeJson,
      afterJson: data.afterJson.present ? data.afterJson.value : this.afterJson,
      lineIds: data.lineIds.present ? data.lineIds.value : this.lineIds,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CorrectionZeile(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('itemId: $itemId, ')
          ..write('kind: $kind, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson, ')
          ..write('lineIds: $lineIds, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    receiptId,
    itemId,
    kind,
    beforeJson,
    afterJson,
    lineIds,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CorrectionZeile &&
          other.id == this.id &&
          other.receiptId == this.receiptId &&
          other.itemId == this.itemId &&
          other.kind == this.kind &&
          other.beforeJson == this.beforeJson &&
          other.afterJson == this.afterJson &&
          other.lineIds == this.lineIds &&
          other.createdAt == this.createdAt);
}

class CorrectionsCompanion extends UpdateCompanion<CorrectionZeile> {
  final Value<int> id;
  final Value<int> receiptId;
  final Value<int?> itemId;
  final Value<String> kind;
  final Value<String?> beforeJson;
  final Value<String?> afterJson;
  final Value<String?> lineIds;
  final Value<DateTime> createdAt;
  const CorrectionsCompanion({
    this.id = const Value.absent(),
    this.receiptId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.kind = const Value.absent(),
    this.beforeJson = const Value.absent(),
    this.afterJson = const Value.absent(),
    this.lineIds = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CorrectionsCompanion.insert({
    this.id = const Value.absent(),
    required int receiptId,
    this.itemId = const Value.absent(),
    required String kind,
    this.beforeJson = const Value.absent(),
    this.afterJson = const Value.absent(),
    this.lineIds = const Value.absent(),
    required DateTime createdAt,
  }) : receiptId = Value(receiptId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<CorrectionZeile> custom({
    Expression<int>? id,
    Expression<int>? receiptId,
    Expression<int>? itemId,
    Expression<String>? kind,
    Expression<String>? beforeJson,
    Expression<String>? afterJson,
    Expression<String>? lineIds,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (receiptId != null) 'receipt_id': receiptId,
      if (itemId != null) 'item_id': itemId,
      if (kind != null) 'kind': kind,
      if (beforeJson != null) 'before_json': beforeJson,
      if (afterJson != null) 'after_json': afterJson,
      if (lineIds != null) 'line_ids': lineIds,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CorrectionsCompanion copyWith({
    Value<int>? id,
    Value<int>? receiptId,
    Value<int?>? itemId,
    Value<String>? kind,
    Value<String?>? beforeJson,
    Value<String?>? afterJson,
    Value<String?>? lineIds,
    Value<DateTime>? createdAt,
  }) {
    return CorrectionsCompanion(
      id: id ?? this.id,
      receiptId: receiptId ?? this.receiptId,
      itemId: itemId ?? this.itemId,
      kind: kind ?? this.kind,
      beforeJson: beforeJson ?? this.beforeJson,
      afterJson: afterJson ?? this.afterJson,
      lineIds: lineIds ?? this.lineIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (receiptId.present) {
      map['receipt_id'] = Variable<int>(receiptId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<int>(itemId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (beforeJson.present) {
      map['before_json'] = Variable<String>(beforeJson.value);
    }
    if (afterJson.present) {
      map['after_json'] = Variable<String>(afterJson.value);
    }
    if (lineIds.present) {
      map['line_ids'] = Variable<String>(lineIds.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CorrectionsCompanion(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('itemId: $itemId, ')
          ..write('kind: $kind, ')
          ..write('beforeJson: $beforeJson, ')
          ..write('afterJson: $afterJson, ')
          ..write('lineIds: $lineIds, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $HistoriesTable extends Histories
    with TableInfo<$HistoriesTable, HistoryZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _receiptIdMeta = const VerificationMeta(
    'receiptId',
  );
  @override
  late final GeneratedColumn<int> receiptId = GeneratedColumn<int>(
    'receipt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES receipt (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultJsonMeta = const VerificationMeta(
    'resultJson',
  );
  @override
  late final GeneratedColumn<String> resultJson = GeneratedColumn<String>(
    'result_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verifiedMeta = const VerificationMeta(
    'verified',
  );
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("verified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    receiptId,
    createdAt,
    resultJson,
    verified,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoryZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receipt_id')) {
      context.handle(
        _receiptIdMeta,
        receiptId.isAcceptableOrUnknown(data['receipt_id']!, _receiptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_receiptIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('result_json')) {
      context.handle(
        _resultJsonMeta,
        resultJson.isAcceptableOrUnknown(data['result_json']!, _resultJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_resultJsonMeta);
    }
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoryZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      receiptId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receipt_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      resultJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_json'],
      )!,
      verified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}verified'],
      )!,
    );
  }

  @override
  $HistoriesTable createAlias(String alias) {
    return $HistoriesTable(attachedDatabase, alias);
  }
}

class HistoryZeile extends DataClass implements Insertable<HistoryZeile> {
  final int id;
  final int receiptId;
  final DateTime createdAt;

  /// Ergebnis nach der Korrektur (`schemas/result.schema.json`).
  final String resultJson;

  /// Vom Nutzer als fertig bestätigt.
  final bool verified;
  const HistoryZeile({
    required this.id,
    required this.receiptId,
    required this.createdAt,
    required this.resultJson,
    required this.verified,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['receipt_id'] = Variable<int>(receiptId);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['result_json'] = Variable<String>(resultJson);
    map['verified'] = Variable<bool>(verified);
    return map;
  }

  HistoriesCompanion toCompanion(bool nullToAbsent) {
    return HistoriesCompanion(
      id: Value(id),
      receiptId: Value(receiptId),
      createdAt: Value(createdAt),
      resultJson: Value(resultJson),
      verified: Value(verified),
    );
  }

  factory HistoryZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryZeile(
      id: serializer.fromJson<int>(json['id']),
      receiptId: serializer.fromJson<int>(json['receiptId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      resultJson: serializer.fromJson<String>(json['resultJson']),
      verified: serializer.fromJson<bool>(json['verified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'receiptId': serializer.toJson<int>(receiptId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'resultJson': serializer.toJson<String>(resultJson),
      'verified': serializer.toJson<bool>(verified),
    };
  }

  HistoryZeile copyWith({
    int? id,
    int? receiptId,
    DateTime? createdAt,
    String? resultJson,
    bool? verified,
  }) => HistoryZeile(
    id: id ?? this.id,
    receiptId: receiptId ?? this.receiptId,
    createdAt: createdAt ?? this.createdAt,
    resultJson: resultJson ?? this.resultJson,
    verified: verified ?? this.verified,
  );
  HistoryZeile copyWithCompanion(HistoriesCompanion data) {
    return HistoryZeile(
      id: data.id.present ? data.id.value : this.id,
      receiptId: data.receiptId.present ? data.receiptId.value : this.receiptId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      resultJson: data.resultJson.present
          ? data.resultJson.value
          : this.resultJson,
      verified: data.verified.present ? data.verified.value : this.verified,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryZeile(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('createdAt: $createdAt, ')
          ..write('resultJson: $resultJson, ')
          ..write('verified: $verified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, receiptId, createdAt, resultJson, verified);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryZeile &&
          other.id == this.id &&
          other.receiptId == this.receiptId &&
          other.createdAt == this.createdAt &&
          other.resultJson == this.resultJson &&
          other.verified == this.verified);
}

class HistoriesCompanion extends UpdateCompanion<HistoryZeile> {
  final Value<int> id;
  final Value<int> receiptId;
  final Value<DateTime> createdAt;
  final Value<String> resultJson;
  final Value<bool> verified;
  const HistoriesCompanion({
    this.id = const Value.absent(),
    this.receiptId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.verified = const Value.absent(),
  });
  HistoriesCompanion.insert({
    this.id = const Value.absent(),
    required int receiptId,
    required DateTime createdAt,
    required String resultJson,
    this.verified = const Value.absent(),
  }) : receiptId = Value(receiptId),
       createdAt = Value(createdAt),
       resultJson = Value(resultJson);
  static Insertable<HistoryZeile> custom({
    Expression<int>? id,
    Expression<int>? receiptId,
    Expression<DateTime>? createdAt,
    Expression<String>? resultJson,
    Expression<bool>? verified,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (receiptId != null) 'receipt_id': receiptId,
      if (createdAt != null) 'created_at': createdAt,
      if (resultJson != null) 'result_json': resultJson,
      if (verified != null) 'verified': verified,
    });
  }

  HistoriesCompanion copyWith({
    Value<int>? id,
    Value<int>? receiptId,
    Value<DateTime>? createdAt,
    Value<String>? resultJson,
    Value<bool>? verified,
  }) {
    return HistoriesCompanion(
      id: id ?? this.id,
      receiptId: receiptId ?? this.receiptId,
      createdAt: createdAt ?? this.createdAt,
      resultJson: resultJson ?? this.resultJson,
      verified: verified ?? this.verified,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (receiptId.present) {
      map['receipt_id'] = Variable<int>(receiptId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (resultJson.present) {
      map['result_json'] = Variable<String>(resultJson.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoriesCompanion(')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('createdAt: $createdAt, ')
          ..write('resultJson: $resultJson, ')
          ..write('verified: $verified')
          ..write(')'))
        .toString();
  }
}

class $RulesTable extends Rules with TableInfo<$RulesTable, RuleZeile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RulesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES category (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    pattern,
    source,
    categoryId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rule';
  @override
  VerificationContext validateIntegrity(
    Insertable<RuleZeile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    } else if (isInserting) {
      context.missing(_patternMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {pattern, source},
  ];
  @override
  RuleZeile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuleZeile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RulesTable createAlias(String alias) {
    return $RulesTable(attachedDatabase, alias);
  }
}

class RuleZeile extends DataClass implements Insertable<RuleZeile> {
  final int id;
  final String pattern;

  /// `gelernt` oder `nutzer`.
  final String source;
  final int categoryId;
  final DateTime createdAt;
  const RuleZeile({
    required this.id,
    required this.pattern,
    required this.source,
    required this.categoryId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['pattern'] = Variable<String>(pattern);
    map['source'] = Variable<String>(source);
    map['category_id'] = Variable<int>(categoryId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RulesCompanion toCompanion(bool nullToAbsent) {
    return RulesCompanion(
      id: Value(id),
      pattern: Value(pattern),
      source: Value(source),
      categoryId: Value(categoryId),
      createdAt: Value(createdAt),
    );
  }

  factory RuleZeile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RuleZeile(
      id: serializer.fromJson<int>(json['id']),
      pattern: serializer.fromJson<String>(json['pattern']),
      source: serializer.fromJson<String>(json['source']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'pattern': serializer.toJson<String>(pattern),
      'source': serializer.toJson<String>(source),
      'categoryId': serializer.toJson<int>(categoryId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RuleZeile copyWith({
    int? id,
    String? pattern,
    String? source,
    int? categoryId,
    DateTime? createdAt,
  }) => RuleZeile(
    id: id ?? this.id,
    pattern: pattern ?? this.pattern,
    source: source ?? this.source,
    categoryId: categoryId ?? this.categoryId,
    createdAt: createdAt ?? this.createdAt,
  );
  RuleZeile copyWithCompanion(RulesCompanion data) {
    return RuleZeile(
      id: data.id.present ? data.id.value : this.id,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      source: data.source.present ? data.source.value : this.source,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RuleZeile(')
          ..write('id: $id, ')
          ..write('pattern: $pattern, ')
          ..write('source: $source, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, pattern, source, categoryId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RuleZeile &&
          other.id == this.id &&
          other.pattern == this.pattern &&
          other.source == this.source &&
          other.categoryId == this.categoryId &&
          other.createdAt == this.createdAt);
}

class RulesCompanion extends UpdateCompanion<RuleZeile> {
  final Value<int> id;
  final Value<String> pattern;
  final Value<String> source;
  final Value<int> categoryId;
  final Value<DateTime> createdAt;
  const RulesCompanion({
    this.id = const Value.absent(),
    this.pattern = const Value.absent(),
    this.source = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RulesCompanion.insert({
    this.id = const Value.absent(),
    required String pattern,
    required String source,
    required int categoryId,
    required DateTime createdAt,
  }) : pattern = Value(pattern),
       source = Value(source),
       categoryId = Value(categoryId),
       createdAt = Value(createdAt);
  static Insertable<RuleZeile> custom({
    Expression<int>? id,
    Expression<String>? pattern,
    Expression<String>? source,
    Expression<int>? categoryId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pattern != null) 'pattern': pattern,
      if (source != null) 'source': source,
      if (categoryId != null) 'category_id': categoryId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RulesCompanion copyWith({
    Value<int>? id,
    Value<String>? pattern,
    Value<String>? source,
    Value<int>? categoryId,
    Value<DateTime>? createdAt,
  }) {
    return RulesCompanion(
      id: id ?? this.id,
      pattern: pattern ?? this.pattern,
      source: source ?? this.source,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RulesCompanion(')
          ..write('id: $id, ')
          ..write('pattern: $pattern, ')
          ..write('source: $source, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$BelegDatenbank extends GeneratedDatabase {
  _$BelegDatenbank(QueryExecutor e) : super(e);
  $BelegDatenbankManager get managers => $BelegDatenbankManager(this);
  late final ReceiptFts receiptFts = ReceiptFts(this);
  late final $StoresTable stores = $StoresTable(this);
  late final $ReceiptsTable receipts = $ReceiptsTable(this);
  late final $ExtractionsTable extractions = $ExtractionsTable(this);
  late final Trigger extractionNieUeberschreiben = Trigger(
    'CREATE TRIGGER extraction_nie_ueberschreiben BEFORE UPDATE ON extraction BEGIN SELECT RAISE (ABORT, \'extraction wird nie überschrieben\');END',
    'extraction_nie_ueberschreiben',
  );
  late final $ReceiptFilesTable receiptFiles = $ReceiptFilesTable(this);
  late final Index receiptFileSha256 = Index(
    'receipt_file_sha256',
    'CREATE INDEX receipt_file_sha256 ON receipt_file (sha256, kind)',
  );
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final Index itemReceipt = Index(
    'item_receipt',
    'CREATE INDEX item_receipt ON item (receipt_id, extraction_id, position)',
  );
  late final Index receiptStatus = Index(
    'receipt_status',
    'CREATE INDEX receipt_status ON receipt (status, deleted_at)',
  );
  late final Index categoryStandardKey = Index(
    'category_standard_key',
    'CREATE UNIQUE INDEX category_standard_key ON category (standard_key)',
  );
  late final $TaxLinesTable taxLines = $TaxLinesTable(this);
  late final $StoreProfilesTable storeProfiles = $StoreProfilesTable(this);
  late final $ItemDictionaryTable itemDictionary = $ItemDictionaryTable(this);
  late final $CorrectionsTable corrections = $CorrectionsTable(this);
  late final $HistoriesTable histories = $HistoriesTable(this);
  late final $RulesTable rules = $RulesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    receiptFts,
    stores,
    receipts,
    extractions,
    extractionNieUeberschreiben,
    receiptFiles,
    receiptFileSha256,
    categories,
    items,
    itemReceipt,
    receiptStatus,
    categoryStandardKey,
    taxLines,
    storeProfiles,
    itemDictionary,
    corrections,
    histories,
    rules,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'receipt',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('extraction', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'extraction',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'receipt',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('receipt_file', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'receipt',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('item', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'receipt',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tax_line', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'receipt',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('correction', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'receipt',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'category',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('rule', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $ReceiptFtsCreateCompanionBuilder = ReceiptFtsCompanion Function({
  required String markt,
  required String positionen,
  required String kommentar,
  Value<int> rowid,
});
typedef $ReceiptFtsUpdateCompanionBuilder = ReceiptFtsCompanion Function({
  Value<String> markt,
  Value<String> positionen,
  Value<String> kommentar,
  Value<int> rowid,
});

class $ReceiptFtsFilterComposer extends Composer<_$BelegDatenbank, ReceiptFts> {
  $ReceiptFtsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get markt => $composableBuilder(
    column: $table.markt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get positionen => $composableBuilder(
    column: $table.positionen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kommentar => $composableBuilder(
    column: $table.kommentar,
    builder: (column) => ColumnFilters(column),
  );
}

class $ReceiptFtsOrderingComposer
    extends Composer<_$BelegDatenbank, ReceiptFts> {
  $ReceiptFtsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get markt => $composableBuilder(
    column: $table.markt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get positionen => $composableBuilder(
    column: $table.positionen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kommentar => $composableBuilder(
    column: $table.kommentar,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ReceiptFtsAnnotationComposer
    extends Composer<_$BelegDatenbank, ReceiptFts> {
  $ReceiptFtsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get markt =>
      $composableBuilder(column: $table.markt, builder: (column) => column);

  GeneratedColumn<String> get positionen => $composableBuilder(
    column: $table.positionen,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kommentar =>
      $composableBuilder(column: $table.kommentar, builder: (column) => column);
}

class $ReceiptFtsTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          ReceiptFts,
          ReceiptFt,
          $ReceiptFtsFilterComposer,
          $ReceiptFtsOrderingComposer,
          $ReceiptFtsAnnotationComposer,
          $ReceiptFtsCreateCompanionBuilder,
          $ReceiptFtsUpdateCompanionBuilder,
          (ReceiptFt, BaseReferences<_$BelegDatenbank, ReceiptFts, ReceiptFt>),
          ReceiptFt,
          PrefetchHooks Function()
        > {
  $ReceiptFtsTableManager(_$BelegDatenbank db, ReceiptFts table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ReceiptFtsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ReceiptFtsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ReceiptFtsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> markt = const Value.absent(),
                Value<String> positionen = const Value.absent(),
                Value<String> kommentar = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptFtsCompanion(
                markt: markt,
                positionen: positionen,
                kommentar: kommentar,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String markt,
                required String positionen,
                required String kommentar,
                Value<int> rowid = const Value.absent(),
              }) => ReceiptFtsCompanion.insert(
                markt: markt,
                positionen: positionen,
                kommentar: kommentar,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<ReceiptFts, ReceiptFt>(table),
                  BaseReferences<_$BelegDatenbank, ReceiptFts, ReceiptFt>(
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

typedef $ReceiptFtsProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      ReceiptFts,
      ReceiptFt,
      $ReceiptFtsFilterComposer,
      $ReceiptFtsOrderingComposer,
      $ReceiptFtsAnnotationComposer,
      $ReceiptFtsCreateCompanionBuilder,
      $ReceiptFtsUpdateCompanionBuilder,
      (ReceiptFt, BaseReferences<_$BelegDatenbank, ReceiptFts, ReceiptFt>),
      ReceiptFt,
      PrefetchHooks Function()
    >;
typedef $$StoresTableCreateCompanionBuilder = StoresCompanion Function({
  Value<int> id,
  Value<String?> chain,
  required String name,
  Value<String?> address,
});
typedef $$StoresTableUpdateCompanionBuilder = StoresCompanion Function({
  Value<int> id,
  Value<String?> chain,
  Value<String> name,
  Value<String?> address,
});

final class $$StoresTableReferences
    extends BaseReferences<_$BelegDatenbank, $StoresTable, StoreZeile> {
  $$StoresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ReceiptsTable, List<ReceiptZeile>>
  _receiptsRefsTable(_$BelegDatenbank db) => MultiTypedResultKey.fromTable(
    db.receipts,
    aliasName: 'store__id__receipt__store_id',
  );

  $$ReceiptsTableProcessedTableManager get receiptsRefs {
    final manager = $$ReceiptsTableTableManager(
      $_db,
      $_db.receipts,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_receiptsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StoreProfilesTable, List<StoreProfileZeile>>
  _storeProfilesRefsTable(_$BelegDatenbank db) => MultiTypedResultKey.fromTable(
    db.storeProfiles,
    aliasName: 'store__id__store_profile__store_id',
  );

  $$StoreProfilesTableProcessedTableManager get storeProfilesRefs {
    final manager = $$StoreProfilesTableTableManager(
      $_db,
      $_db.storeProfiles,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_storeProfilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItemDictionaryTable, List<ItemDictionaryZeile>>
  _itemDictionaryRefsTable(_$BelegDatenbank db) =>
      MultiTypedResultKey.fromTable(
        db.itemDictionary,
        aliasName: 'store__id__item_dictionary__store_id',
      );

  $$ItemDictionaryTableProcessedTableManager get itemDictionaryRefs {
    final manager = $$ItemDictionaryTableTableManager(
      $_db,
      $_db.itemDictionary,
    ).filter((f) => f.storeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemDictionaryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StoresTableFilterComposer
    extends Composer<_$BelegDatenbank, $StoresTable> {
  $$StoresTableFilterComposer({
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

  ColumnFilters<String> get chain => $composableBuilder(
    column: $table.chain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> receiptsRefs(
    Expression<bool> Function($$ReceiptsTableFilterComposer f) f,
  ) {
    final $$ReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> storeProfilesRefs(
    Expression<bool> Function($$StoreProfilesTableFilterComposer f) f,
  ) {
    final $$StoreProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.storeProfiles,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoreProfilesTableFilterComposer(
            $db: $db,
            $table: $db.storeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itemDictionaryRefs(
    Expression<bool> Function($$ItemDictionaryTableFilterComposer f) f,
  ) {
    final $$ItemDictionaryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemDictionary,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemDictionaryTableFilterComposer(
            $db: $db,
            $table: $db.itemDictionary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StoresTableOrderingComposer
    extends Composer<_$BelegDatenbank, $StoresTable> {
  $$StoresTableOrderingComposer({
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

  ColumnOrderings<String> get chain => $composableBuilder(
    column: $table.chain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoresTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $StoresTable> {
  $$StoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chain =>
      $composableBuilder(column: $table.chain, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  Expression<T> receiptsRefs<T extends Object>(
    Expression<T> Function($$ReceiptsTableAnnotationComposer a) f,
  ) {
    final $$ReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> storeProfilesRefs<T extends Object>(
    Expression<T> Function($$StoreProfilesTableAnnotationComposer a) f,
  ) {
    final $$StoreProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.storeProfiles,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoreProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.storeProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itemDictionaryRefs<T extends Object>(
    Expression<T> Function($$ItemDictionaryTableAnnotationComposer a) f,
  ) {
    final $$ItemDictionaryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemDictionary,
      getReferencedColumn: (t) => t.storeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemDictionaryTableAnnotationComposer(
            $db: $db,
            $table: $db.itemDictionary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$StoresTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $StoresTable,
          StoreZeile,
          $$StoresTableFilterComposer,
          $$StoresTableOrderingComposer,
          $$StoresTableAnnotationComposer,
          $$StoresTableCreateCompanionBuilder,
          $$StoresTableUpdateCompanionBuilder,
          (StoreZeile, $$StoresTableReferences),
          StoreZeile,
          PrefetchHooks Function({
            bool receiptsRefs,
            bool storeProfilesRefs,
            bool itemDictionaryRefs,
          })
        > {
  $$StoresTableTableManager(_$BelegDatenbank db, $StoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> chain = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> address = const Value.absent(),
              }) => StoresCompanion(
                id: id,
                chain: chain,
                name: name,
                address: address,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> chain = const Value.absent(),
                required String name,
                Value<String?> address = const Value.absent(),
              }) => StoresCompanion.insert(
                id: id,
                chain: chain,
                name: name,
                address: address,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoresTable, StoreZeile>(table),
                  $$StoresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                receiptsRefs = false,
                storeProfilesRefs = false,
                itemDictionaryRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (receiptsRefs) db.receipts,
                    if (storeProfilesRefs) db.storeProfiles,
                    if (itemDictionaryRefs) db.itemDictionary,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (receiptsRefs)
                        await $_getPrefetchedDataByColumns<
                          StoreZeile,
                          $StoresTable,
                          ReceiptZeile,
                          $ReceiptsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._receiptsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).receiptsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (storeProfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          StoreZeile,
                          $StoresTable,
                          StoreProfileZeile,
                          $StoreProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._storeProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).storeProfilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                      if (itemDictionaryRefs)
                        await $_getPrefetchedDataByColumns<
                          StoreZeile,
                          $StoresTable,
                          ItemDictionaryZeile,
                          $ItemDictionaryTable
                        >(
                          currentTable: table,
                          referencedTable: $$StoresTableReferences
                              ._itemDictionaryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StoresTableReferences(
                                db,
                                table,
                                p0,
                              ).itemDictionaryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'store_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StoresTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $StoresTable,
      StoreZeile,
      $$StoresTableFilterComposer,
      $$StoresTableOrderingComposer,
      $$StoresTableAnnotationComposer,
      $$StoresTableCreateCompanionBuilder,
      $$StoresTableUpdateCompanionBuilder,
      (StoreZeile, $$StoresTableReferences),
      StoreZeile,
      PrefetchHooks Function({
        bool receiptsRefs,
        bool storeProfilesRefs,
        bool itemDictionaryRefs,
      })
    >;
typedef $$ReceiptsTableCreateCompanionBuilder = ReceiptsCompanion Function({
  Value<int> id,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<BelegQuelle> source,
  Value<BelegStatus> status,
  Value<int?> storeId,
  Value<String?> storeRaw,
  Value<DateTime?> purchasedAt,
  Value<String> currency,
  Value<int?> totalCents,
  Value<int?> paidCents,
  Value<String?> paymentMethod,
  Value<int?> activeExtractionId,
  Value<String?> checksSummary,
  Value<DateTime?> verifiedAt,
  Value<String?> comment,
  Value<String?> tags,
  Value<DateTime?> warrantyUntil,
  Value<String?> lastError,
});
typedef $$ReceiptsTableUpdateCompanionBuilder = ReceiptsCompanion Function({
  Value<int> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<BelegQuelle> source,
  Value<BelegStatus> status,
  Value<int?> storeId,
  Value<String?> storeRaw,
  Value<DateTime?> purchasedAt,
  Value<String> currency,
  Value<int?> totalCents,
  Value<int?> paidCents,
  Value<String?> paymentMethod,
  Value<int?> activeExtractionId,
  Value<String?> checksSummary,
  Value<DateTime?> verifiedAt,
  Value<String?> comment,
  Value<String?> tags,
  Value<DateTime?> warrantyUntil,
  Value<String?> lastError,
});

final class $$ReceiptsTableReferences
    extends BaseReferences<_$BelegDatenbank, $ReceiptsTable, ReceiptZeile> {
  $$ReceiptsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $StoresTable _storeIdTable(_$BelegDatenbank db) =>
      db.stores.createAlias('receipt__store_id__store__id');

  $$StoresTableProcessedTableManager? get storeId {
    final $_column = $_itemColumn<int>('store_id');
    if ($_column == null) return null;
    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ExtractionsTable, List<ExtractionZeile>>
  _extractionsRefsTable(_$BelegDatenbank db) => MultiTypedResultKey.fromTable(
    db.extractions,
    aliasName: 'receipt__id__extraction__receipt_id',
  );

  $$ExtractionsTableProcessedTableManager get extractionsRefs {
    final manager = $$ExtractionsTableTableManager(
      $_db,
      $_db.extractions,
    ).filter((f) => f.receiptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_extractionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReceiptFilesTable, List<ReceiptFileZeile>>
  _receiptFilesRefsTable(_$BelegDatenbank db) => MultiTypedResultKey.fromTable(
    db.receiptFiles,
    aliasName: 'receipt__id__receipt_file__receipt_id',
  );

  $$ReceiptFilesTableProcessedTableManager get receiptFilesRefs {
    final manager = $$ReceiptFilesTableTableManager(
      $_db,
      $_db.receiptFiles,
    ).filter((f) => f.receiptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_receiptFilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItemsTable, List<ItemZeile>> _itemsRefsTable(
    _$BelegDatenbank db,
  ) => MultiTypedResultKey.fromTable(
    db.items,
    aliasName: 'receipt__id__item__receipt_id',
  );

  $$ItemsTableProcessedTableManager get itemsRefs {
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.receiptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TaxLinesTable, List<TaxLineZeile>>
  _taxLinesRefsTable(_$BelegDatenbank db) => MultiTypedResultKey.fromTable(
    db.taxLines,
    aliasName: 'receipt__id__tax_line__receipt_id',
  );

  $$TaxLinesTableProcessedTableManager get taxLinesRefs {
    final manager = $$TaxLinesTableTableManager(
      $_db,
      $_db.taxLines,
    ).filter((f) => f.receiptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_taxLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CorrectionsTable, List<CorrectionZeile>>
  _correctionsRefsTable(_$BelegDatenbank db) => MultiTypedResultKey.fromTable(
    db.corrections,
    aliasName: 'receipt__id__correction__receipt_id',
  );

  $$CorrectionsTableProcessedTableManager get correctionsRefs {
    final manager = $$CorrectionsTableTableManager(
      $_db,
      $_db.corrections,
    ).filter((f) => f.receiptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_correctionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$HistoriesTable, List<HistoryZeile>>
  _historiesRefsTable(_$BelegDatenbank db) => MultiTypedResultKey.fromTable(
    db.histories,
    aliasName: 'receipt__id__history__receipt_id',
  );

  $$HistoriesTableProcessedTableManager get historiesRefs {
    final manager = $$HistoriesTableTableManager(
      $_db,
      $_db.histories,
    ).filter((f) => f.receiptId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_historiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReceiptsTableFilterComposer
    extends Composer<_$BelegDatenbank, $ReceiptsTable> {
  $$ReceiptsTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BelegQuelle, BelegQuelle, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<BelegStatus, BelegStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get storeRaw => $composableBuilder(
    column: $table.storeRaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidCents => $composableBuilder(
    column: $table.paidCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeExtractionId => $composableBuilder(
    column: $table.activeExtractionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksSummary => $composableBuilder(
    column: $table.checksSummary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get warrantyUntil => $composableBuilder(
    column: $table.warrantyUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> extractionsRefs(
    Expression<bool> Function($$ExtractionsTableFilterComposer f) f,
  ) {
    final $$ExtractionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extractions,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtractionsTableFilterComposer(
            $db: $db,
            $table: $db.extractions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> receiptFilesRefs(
    Expression<bool> Function($$ReceiptFilesTableFilterComposer f) f,
  ) {
    final $$ReceiptFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptFiles,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptFilesTableFilterComposer(
            $db: $db,
            $table: $db.receiptFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itemsRefs(
    Expression<bool> Function($$ItemsTableFilterComposer f) f,
  ) {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> taxLinesRefs(
    Expression<bool> Function($$TaxLinesTableFilterComposer f) f,
  ) {
    final $$TaxLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taxLines,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaxLinesTableFilterComposer(
            $db: $db,
            $table: $db.taxLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> correctionsRefs(
    Expression<bool> Function($$CorrectionsTableFilterComposer f) f,
  ) {
    final $$CorrectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.corrections,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CorrectionsTableFilterComposer(
            $db: $db,
            $table: $db.corrections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> historiesRefs(
    Expression<bool> Function($$HistoriesTableFilterComposer f) f,
  ) {
    final $$HistoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.histories,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoriesTableFilterComposer(
            $db: $db,
            $table: $db.histories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReceiptsTableOrderingComposer
    extends Composer<_$BelegDatenbank, $ReceiptsTable> {
  $$ReceiptsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeRaw => $composableBuilder(
    column: $table.storeRaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidCents => $composableBuilder(
    column: $table.paidCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeExtractionId => $composableBuilder(
    column: $table.activeExtractionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksSummary => $composableBuilder(
    column: $table.checksSummary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comment => $composableBuilder(
    column: $table.comment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get warrantyUntil => $composableBuilder(
    column: $table.warrantyUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptsTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $ReceiptsTable> {
  $$ReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BelegQuelle, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BelegStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get storeRaw =>
      $composableBuilder(column: $table.storeRaw, builder: (column) => column);

  GeneratedColumn<DateTime> get purchasedAt => $composableBuilder(
    column: $table.purchasedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get totalCents => $composableBuilder(
    column: $table.totalCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get paidCents =>
      $composableBuilder(column: $table.paidCents, builder: (column) => column);

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeExtractionId => $composableBuilder(
    column: $table.activeExtractionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checksSummary => $composableBuilder(
    column: $table.checksSummary,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comment =>
      $composableBuilder(column: $table.comment, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<DateTime> get warrantyUntil => $composableBuilder(
    column: $table.warrantyUntil,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> extractionsRefs<T extends Object>(
    Expression<T> Function($$ExtractionsTableAnnotationComposer a) f,
  ) {
    final $$ExtractionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extractions,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtractionsTableAnnotationComposer(
            $db: $db,
            $table: $db.extractions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> receiptFilesRefs<T extends Object>(
    Expression<T> Function($$ReceiptFilesTableAnnotationComposer a) f,
  ) {
    final $$ReceiptFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptFiles,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.receiptFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itemsRefs<T extends Object>(
    Expression<T> Function($$ItemsTableAnnotationComposer a) f,
  ) {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> taxLinesRefs<T extends Object>(
    Expression<T> Function($$TaxLinesTableAnnotationComposer a) f,
  ) {
    final $$TaxLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.taxLines,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TaxLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.taxLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> correctionsRefs<T extends Object>(
    Expression<T> Function($$CorrectionsTableAnnotationComposer a) f,
  ) {
    final $$CorrectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.corrections,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CorrectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.corrections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> historiesRefs<T extends Object>(
    Expression<T> Function($$HistoriesTableAnnotationComposer a) f,
  ) {
    final $$HistoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.histories,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$HistoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.histories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReceiptsTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $ReceiptsTable,
          ReceiptZeile,
          $$ReceiptsTableFilterComposer,
          $$ReceiptsTableOrderingComposer,
          $$ReceiptsTableAnnotationComposer,
          $$ReceiptsTableCreateCompanionBuilder,
          $$ReceiptsTableUpdateCompanionBuilder,
          (ReceiptZeile, $$ReceiptsTableReferences),
          ReceiptZeile,
          PrefetchHooks Function({
            bool storeId,
            bool extractionsRefs,
            bool receiptFilesRefs,
            bool itemsRefs,
            bool taxLinesRefs,
            bool correctionsRefs,
            bool historiesRefs,
          })
        > {
  $$ReceiptsTableTableManager(_$BelegDatenbank db, $ReceiptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceiptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<BelegQuelle> source = const Value.absent(),
                Value<BelegStatus> status = const Value.absent(),
                Value<int?> storeId = const Value.absent(),
                Value<String?> storeRaw = const Value.absent(),
                Value<DateTime?> purchasedAt = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int?> totalCents = const Value.absent(),
                Value<int?> paidCents = const Value.absent(),
                Value<String?> paymentMethod = const Value.absent(),
                Value<int?> activeExtractionId = const Value.absent(),
                Value<String?> checksSummary = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<DateTime?> warrantyUntil = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => ReceiptsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                source: source,
                status: status,
                storeId: storeId,
                storeRaw: storeRaw,
                purchasedAt: purchasedAt,
                currency: currency,
                totalCents: totalCents,
                paidCents: paidCents,
                paymentMethod: paymentMethod,
                activeExtractionId: activeExtractionId,
                checksSummary: checksSummary,
                verifiedAt: verifiedAt,
                comment: comment,
                tags: tags,
                warrantyUntil: warrantyUntil,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<BelegQuelle> source = const Value.absent(),
                Value<BelegStatus> status = const Value.absent(),
                Value<int?> storeId = const Value.absent(),
                Value<String?> storeRaw = const Value.absent(),
                Value<DateTime?> purchasedAt = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int?> totalCents = const Value.absent(),
                Value<int?> paidCents = const Value.absent(),
                Value<String?> paymentMethod = const Value.absent(),
                Value<int?> activeExtractionId = const Value.absent(),
                Value<String?> checksSummary = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<String?> comment = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<DateTime?> warrantyUntil = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => ReceiptsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                source: source,
                status: status,
                storeId: storeId,
                storeRaw: storeRaw,
                purchasedAt: purchasedAt,
                currency: currency,
                totalCents: totalCents,
                paidCents: paidCents,
                paymentMethod: paymentMethod,
                activeExtractionId: activeExtractionId,
                checksSummary: checksSummary,
                verifiedAt: verifiedAt,
                comment: comment,
                tags: tags,
                warrantyUntil: warrantyUntil,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReceiptsTable, ReceiptZeile>(table),
                  $$ReceiptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                storeId = false,
                extractionsRefs = false,
                receiptFilesRefs = false,
                itemsRefs = false,
                taxLinesRefs = false,
                correctionsRefs = false,
                historiesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (extractionsRefs) db.extractions,
                    if (receiptFilesRefs) db.receiptFiles,
                    if (itemsRefs) db.items,
                    if (taxLinesRefs) db.taxLines,
                    if (correctionsRefs) db.corrections,
                    if (historiesRefs) db.histories,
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
                        if (storeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.storeId,
                            referencedTable: $$ReceiptsTableReferences
                                ._storeIdTable(db),
                            referencedColumn: $$ReceiptsTableReferences
                                ._storeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (extractionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ReceiptZeile,
                          $ReceiptsTable,
                          ExtractionZeile,
                          $ExtractionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReceiptsTableReferences
                              ._extractionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).extractionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receipt_id',
                          typedResults: items,
                        ),
                      if (receiptFilesRefs)
                        await $_getPrefetchedDataByColumns<
                          ReceiptZeile,
                          $ReceiptsTable,
                          ReceiptFileZeile,
                          $ReceiptFilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReceiptsTableReferences
                              ._receiptFilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).receiptFilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receipt_id',
                          typedResults: items,
                        ),
                      if (itemsRefs)
                        await $_getPrefetchedDataByColumns<
                          ReceiptZeile,
                          $ReceiptsTable,
                          ItemZeile,
                          $ItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReceiptsTableReferences
                              ._itemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).itemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receipt_id',
                          typedResults: items,
                        ),
                      if (taxLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          ReceiptZeile,
                          $ReceiptsTable,
                          TaxLineZeile,
                          $TaxLinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReceiptsTableReferences
                              ._taxLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).taxLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receipt_id',
                          typedResults: items,
                        ),
                      if (correctionsRefs)
                        await $_getPrefetchedDataByColumns<
                          ReceiptZeile,
                          $ReceiptsTable,
                          CorrectionZeile,
                          $CorrectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReceiptsTableReferences
                              ._correctionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).correctionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receipt_id',
                          typedResults: items,
                        ),
                      if (historiesRefs)
                        await $_getPrefetchedDataByColumns<
                          ReceiptZeile,
                          $ReceiptsTable,
                          HistoryZeile,
                          $HistoriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ReceiptsTableReferences
                              ._historiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).historiesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'receipt_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $ReceiptsTable,
      ReceiptZeile,
      $$ReceiptsTableFilterComposer,
      $$ReceiptsTableOrderingComposer,
      $$ReceiptsTableAnnotationComposer,
      $$ReceiptsTableCreateCompanionBuilder,
      $$ReceiptsTableUpdateCompanionBuilder,
      (ReceiptZeile, $$ReceiptsTableReferences),
      ReceiptZeile,
      PrefetchHooks Function({
        bool storeId,
        bool extractionsRefs,
        bool receiptFilesRefs,
        bool itemsRefs,
        bool taxLinesRefs,
        bool correctionsRefs,
        bool historiesRefs,
      })
    >;
typedef $$ExtractionsTableCreateCompanionBuilder =
    ExtractionsCompanion Function({
      Value<int> id,
      required int receiptId,
      required String engine,
      required String engineVersion,
      required DateTime createdAt,
      Value<String?> ocrJson,
      Value<String?> linesJson,
      Value<String?> columnsJson,
      Value<String?> checksJson,
      Value<String?> fieldConfidenceJson,
      Value<String?> resultJson,
      Value<int> costMicroEur,
    });
typedef $$ExtractionsTableUpdateCompanionBuilder =
    ExtractionsCompanion Function({
      Value<int> id,
      Value<int> receiptId,
      Value<String> engine,
      Value<String> engineVersion,
      Value<DateTime> createdAt,
      Value<String?> ocrJson,
      Value<String?> linesJson,
      Value<String?> columnsJson,
      Value<String?> checksJson,
      Value<String?> fieldConfidenceJson,
      Value<String?> resultJson,
      Value<int> costMicroEur,
    });

final class $$ExtractionsTableReferences
    extends
        BaseReferences<_$BelegDatenbank, $ExtractionsTable, ExtractionZeile> {
  $$ExtractionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReceiptsTable _receiptIdTable(_$BelegDatenbank db) =>
      db.receipts.createAlias('extraction__receipt_id__receipt__id');

  $$ReceiptsTableProcessedTableManager get receiptId {
    final $_column = $_itemColumn<int>('receipt_id')!;

    final manager = $$ReceiptsTableTableManager(
      $_db,
      $_db.receipts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receiptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItemsTable, List<ItemZeile>> _itemsRefsTable(
    _$BelegDatenbank db,
  ) => MultiTypedResultKey.fromTable(
    db.items,
    aliasName: 'extraction__id__item__extraction_id',
  );

  $$ItemsTableProcessedTableManager get itemsRefs {
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.extractionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExtractionsTableFilterComposer
    extends Composer<_$BelegDatenbank, $ExtractionsTable> {
  $$ExtractionsTableFilterComposer({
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

  ColumnFilters<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ocrJson => $composableBuilder(
    column: $table.ocrJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linesJson => $composableBuilder(
    column: $table.linesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get columnsJson => $composableBuilder(
    column: $table.columnsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksJson => $composableBuilder(
    column: $table.checksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldConfidenceJson => $composableBuilder(
    column: $table.fieldConfidenceJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costMicroEur => $composableBuilder(
    column: $table.costMicroEur,
    builder: (column) => ColumnFilters(column),
  );

  $$ReceiptsTableFilterComposer get receiptId {
    final $$ReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itemsRefs(
    Expression<bool> Function($$ItemsTableFilterComposer f) f,
  ) {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.extractionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExtractionsTableOrderingComposer
    extends Composer<_$BelegDatenbank, $ExtractionsTable> {
  $$ExtractionsTableOrderingComposer({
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

  ColumnOrderings<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ocrJson => $composableBuilder(
    column: $table.ocrJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linesJson => $composableBuilder(
    column: $table.linesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get columnsJson => $composableBuilder(
    column: $table.columnsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksJson => $composableBuilder(
    column: $table.checksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldConfidenceJson => $composableBuilder(
    column: $table.fieldConfidenceJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costMicroEur => $composableBuilder(
    column: $table.costMicroEur,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReceiptsTableOrderingComposer get receiptId {
    final $$ReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtractionsTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $ExtractionsTable> {
  $$ExtractionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get engine =>
      $composableBuilder(column: $table.engine, builder: (column) => column);

  GeneratedColumn<String> get engineVersion => $composableBuilder(
    column: $table.engineVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get ocrJson =>
      $composableBuilder(column: $table.ocrJson, builder: (column) => column);

  GeneratedColumn<String> get linesJson =>
      $composableBuilder(column: $table.linesJson, builder: (column) => column);

  GeneratedColumn<String> get columnsJson => $composableBuilder(
    column: $table.columnsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checksJson => $composableBuilder(
    column: $table.checksJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fieldConfidenceJson => $composableBuilder(
    column: $table.fieldConfidenceJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costMicroEur => $composableBuilder(
    column: $table.costMicroEur,
    builder: (column) => column,
  );

  $$ReceiptsTableAnnotationComposer get receiptId {
    final $$ReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itemsRefs<T extends Object>(
    Expression<T> Function($$ItemsTableAnnotationComposer a) f,
  ) {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.extractionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExtractionsTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $ExtractionsTable,
          ExtractionZeile,
          $$ExtractionsTableFilterComposer,
          $$ExtractionsTableOrderingComposer,
          $$ExtractionsTableAnnotationComposer,
          $$ExtractionsTableCreateCompanionBuilder,
          $$ExtractionsTableUpdateCompanionBuilder,
          (ExtractionZeile, $$ExtractionsTableReferences),
          ExtractionZeile,
          PrefetchHooks Function({bool receiptId, bool itemsRefs})
        > {
  $$ExtractionsTableTableManager(_$BelegDatenbank db, $ExtractionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExtractionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExtractionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExtractionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> receiptId = const Value.absent(),
                Value<String> engine = const Value.absent(),
                Value<String> engineVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> ocrJson = const Value.absent(),
                Value<String?> linesJson = const Value.absent(),
                Value<String?> columnsJson = const Value.absent(),
                Value<String?> checksJson = const Value.absent(),
                Value<String?> fieldConfidenceJson = const Value.absent(),
                Value<String?> resultJson = const Value.absent(),
                Value<int> costMicroEur = const Value.absent(),
              }) => ExtractionsCompanion(
                id: id,
                receiptId: receiptId,
                engine: engine,
                engineVersion: engineVersion,
                createdAt: createdAt,
                ocrJson: ocrJson,
                linesJson: linesJson,
                columnsJson: columnsJson,
                checksJson: checksJson,
                fieldConfidenceJson: fieldConfidenceJson,
                resultJson: resultJson,
                costMicroEur: costMicroEur,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int receiptId,
                required String engine,
                required String engineVersion,
                required DateTime createdAt,
                Value<String?> ocrJson = const Value.absent(),
                Value<String?> linesJson = const Value.absent(),
                Value<String?> columnsJson = const Value.absent(),
                Value<String?> checksJson = const Value.absent(),
                Value<String?> fieldConfidenceJson = const Value.absent(),
                Value<String?> resultJson = const Value.absent(),
                Value<int> costMicroEur = const Value.absent(),
              }) => ExtractionsCompanion.insert(
                id: id,
                receiptId: receiptId,
                engine: engine,
                engineVersion: engineVersion,
                createdAt: createdAt,
                ocrJson: ocrJson,
                linesJson: linesJson,
                columnsJson: columnsJson,
                checksJson: checksJson,
                fieldConfidenceJson: fieldConfidenceJson,
                resultJson: resultJson,
                costMicroEur: costMicroEur,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExtractionsTable, ExtractionZeile>(table),
                  $$ExtractionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({receiptId = false, itemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (itemsRefs) db.items],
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
                    if (receiptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.receiptId,
                        referencedTable: $$ExtractionsTableReferences
                            ._receiptIdTable(db),
                        referencedColumn: $$ExtractionsTableReferences
                            ._receiptIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (itemsRefs)
                    await $_getPrefetchedDataByColumns<
                      ExtractionZeile,
                      $ExtractionsTable,
                      ItemZeile,
                      $ItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ExtractionsTableReferences
                          ._itemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ExtractionsTableReferences(db, table, p0).itemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'extraction_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ExtractionsTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $ExtractionsTable,
      ExtractionZeile,
      $$ExtractionsTableFilterComposer,
      $$ExtractionsTableOrderingComposer,
      $$ExtractionsTableAnnotationComposer,
      $$ExtractionsTableCreateCompanionBuilder,
      $$ExtractionsTableUpdateCompanionBuilder,
      (ExtractionZeile, $$ExtractionsTableReferences),
      ExtractionZeile,
      PrefetchHooks Function({bool receiptId, bool itemsRefs})
    >;
typedef $$ReceiptFilesTableCreateCompanionBuilder =
    ReceiptFilesCompanion Function({
      Value<int> id,
      required int receiptId,
      required String uri,
      required String sha256,
      required DateiArt kind,
      Value<int> pageNo,
      Value<int?> overlapPrevLines,
      Value<int> rotation,
      Value<int?> w,
      Value<int?> h,
    });
typedef $$ReceiptFilesTableUpdateCompanionBuilder =
    ReceiptFilesCompanion Function({
      Value<int> id,
      Value<int> receiptId,
      Value<String> uri,
      Value<String> sha256,
      Value<DateiArt> kind,
      Value<int> pageNo,
      Value<int?> overlapPrevLines,
      Value<int> rotation,
      Value<int?> w,
      Value<int?> h,
    });

final class $$ReceiptFilesTableReferences
    extends
        BaseReferences<_$BelegDatenbank, $ReceiptFilesTable, ReceiptFileZeile> {
  $$ReceiptFilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReceiptsTable _receiptIdTable(_$BelegDatenbank db) =>
      db.receipts.createAlias('receipt_file__receipt_id__receipt__id');

  $$ReceiptsTableProcessedTableManager get receiptId {
    final $_column = $_itemColumn<int>('receipt_id')!;

    final manager = $$ReceiptsTableTableManager(
      $_db,
      $_db.receipts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receiptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReceiptFilesTableFilterComposer
    extends Composer<_$BelegDatenbank, $ReceiptFilesTable> {
  $$ReceiptFilesTableFilterComposer({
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

  ColumnFilters<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateiArt, DateiArt, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get overlapPrevLines => $composableBuilder(
    column: $table.overlapPrevLines,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rotation => $composableBuilder(
    column: $table.rotation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get w => $composableBuilder(
    column: $table.w,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get h => $composableBuilder(
    column: $table.h,
    builder: (column) => ColumnFilters(column),
  );

  $$ReceiptsTableFilterComposer get receiptId {
    final $$ReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptFilesTableOrderingComposer
    extends Composer<_$BelegDatenbank, $ReceiptFilesTable> {
  $$ReceiptFilesTableOrderingComposer({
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

  ColumnOrderings<String> get uri => $composableBuilder(
    column: $table.uri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNo => $composableBuilder(
    column: $table.pageNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get overlapPrevLines => $composableBuilder(
    column: $table.overlapPrevLines,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rotation => $composableBuilder(
    column: $table.rotation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get w => $composableBuilder(
    column: $table.w,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get h => $composableBuilder(
    column: $table.h,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReceiptsTableOrderingComposer get receiptId {
    final $$ReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptFilesTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $ReceiptFilesTable> {
  $$ReceiptFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uri =>
      $composableBuilder(column: $table.uri, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateiArt, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get pageNo =>
      $composableBuilder(column: $table.pageNo, builder: (column) => column);

  GeneratedColumn<int> get overlapPrevLines => $composableBuilder(
    column: $table.overlapPrevLines,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rotation =>
      $composableBuilder(column: $table.rotation, builder: (column) => column);

  GeneratedColumn<int> get w =>
      $composableBuilder(column: $table.w, builder: (column) => column);

  GeneratedColumn<int> get h =>
      $composableBuilder(column: $table.h, builder: (column) => column);

  $$ReceiptsTableAnnotationComposer get receiptId {
    final $$ReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptFilesTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $ReceiptFilesTable,
          ReceiptFileZeile,
          $$ReceiptFilesTableFilterComposer,
          $$ReceiptFilesTableOrderingComposer,
          $$ReceiptFilesTableAnnotationComposer,
          $$ReceiptFilesTableCreateCompanionBuilder,
          $$ReceiptFilesTableUpdateCompanionBuilder,
          (ReceiptFileZeile, $$ReceiptFilesTableReferences),
          ReceiptFileZeile,
          PrefetchHooks Function({bool receiptId})
        > {
  $$ReceiptFilesTableTableManager(_$BelegDatenbank db, $ReceiptFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceiptFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> receiptId = const Value.absent(),
                Value<String> uri = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<DateiArt> kind = const Value.absent(),
                Value<int> pageNo = const Value.absent(),
                Value<int?> overlapPrevLines = const Value.absent(),
                Value<int> rotation = const Value.absent(),
                Value<int?> w = const Value.absent(),
                Value<int?> h = const Value.absent(),
              }) => ReceiptFilesCompanion(
                id: id,
                receiptId: receiptId,
                uri: uri,
                sha256: sha256,
                kind: kind,
                pageNo: pageNo,
                overlapPrevLines: overlapPrevLines,
                rotation: rotation,
                w: w,
                h: h,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int receiptId,
                required String uri,
                required String sha256,
                required DateiArt kind,
                Value<int> pageNo = const Value.absent(),
                Value<int?> overlapPrevLines = const Value.absent(),
                Value<int> rotation = const Value.absent(),
                Value<int?> w = const Value.absent(),
                Value<int?> h = const Value.absent(),
              }) => ReceiptFilesCompanion.insert(
                id: id,
                receiptId: receiptId,
                uri: uri,
                sha256: sha256,
                kind: kind,
                pageNo: pageNo,
                overlapPrevLines: overlapPrevLines,
                rotation: rotation,
                w: w,
                h: h,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReceiptFilesTable, ReceiptFileZeile>(table),
                  $$ReceiptFilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({receiptId = false}) {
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
                    if (receiptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.receiptId,
                        referencedTable: $$ReceiptFilesTableReferences
                            ._receiptIdTable(db),
                        referencedColumn: $$ReceiptFilesTableReferences
                            ._receiptIdTable(db)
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

typedef $$ReceiptFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $ReceiptFilesTable,
      ReceiptFileZeile,
      $$ReceiptFilesTableFilterComposer,
      $$ReceiptFilesTableOrderingComposer,
      $$ReceiptFilesTableAnnotationComposer,
      $$ReceiptFilesTableCreateCompanionBuilder,
      $$ReceiptFilesTableUpdateCompanionBuilder,
      (ReceiptFileZeile, $$ReceiptFilesTableReferences),
      ReceiptFileZeile,
      PrefetchHooks Function({bool receiptId})
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  required String name,
  Value<int?> parentId,
  Value<String?> standardKey,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int?> parentId,
  Value<String?> standardKey,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$BelegDatenbank, $CategoriesTable, CategoryZeile> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _parentIdTable(_$BelegDatenbank db) =>
      db.categories.createAlias('category__parent_id__category__id');

  $$CategoriesTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<int>('parent_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItemsTable, List<ItemZeile>> _itemsRefsTable(
    _$BelegDatenbank db,
  ) => MultiTypedResultKey.fromTable(
    db.items,
    aliasName: 'category__id__item__category_id',
  );

  $$ItemsTableProcessedTableManager get itemsRefs {
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItemDictionaryTable, List<ItemDictionaryZeile>>
  _itemDictionaryRefsTable(_$BelegDatenbank db) =>
      MultiTypedResultKey.fromTable(
        db.itemDictionary,
        aliasName: 'category__id__item_dictionary__category_id',
      );

  $$ItemDictionaryTableProcessedTableManager get itemDictionaryRefs {
    final manager = $$ItemDictionaryTableTableManager(
      $_db,
      $_db.itemDictionary,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemDictionaryRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RulesTable, List<RuleZeile>> _rulesRefsTable(
    _$BelegDatenbank db,
  ) => MultiTypedResultKey.fromTable(
    db.rules,
    aliasName: 'category__id__rule__category_id',
  );

  $$RulesTableProcessedTableManager get rulesRefs {
    final manager = $$RulesTableTableManager(
      $_db,
      $_db.rules,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_rulesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$BelegDatenbank, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get standardKey => $composableBuilder(
    column: $table.standardKey,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get parentId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itemsRefs(
    Expression<bool> Function($$ItemsTableFilterComposer f) f,
  ) {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itemDictionaryRefs(
    Expression<bool> Function($$ItemDictionaryTableFilterComposer f) f,
  ) {
    final $$ItemDictionaryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemDictionary,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemDictionaryTableFilterComposer(
            $db: $db,
            $table: $db.itemDictionary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> rulesRefs(
    Expression<bool> Function($$RulesTableFilterComposer f) f,
  ) {
    final $$RulesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableFilterComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$BelegDatenbank, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get standardKey => $composableBuilder(
    column: $table.standardKey,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get parentId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get standardKey => $composableBuilder(
    column: $table.standardKey,
    builder: (column) => column,
  );

  $$CategoriesTableAnnotationComposer get parentId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itemsRefs<T extends Object>(
    Expression<T> Function($$ItemsTableAnnotationComposer a) f,
  ) {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itemDictionaryRefs<T extends Object>(
    Expression<T> Function($$ItemDictionaryTableAnnotationComposer a) f,
  ) {
    final $$ItemDictionaryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itemDictionary,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemDictionaryTableAnnotationComposer(
            $db: $db,
            $table: $db.itemDictionary,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> rulesRefs<T extends Object>(
    Expression<T> Function($$RulesTableAnnotationComposer a) f,
  ) {
    final $$RulesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.rules,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RulesTableAnnotationComposer(
            $db: $db,
            $table: $db.rules,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $CategoriesTable,
          CategoryZeile,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (CategoryZeile, $$CategoriesTableReferences),
          CategoryZeile,
          PrefetchHooks Function({
            bool parentId,
            bool itemsRefs,
            bool itemDictionaryRefs,
            bool rulesRefs,
          })
        > {
  $$CategoriesTableTableManager(_$BelegDatenbank db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> parentId = const Value.absent(),
                Value<String?> standardKey = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                parentId: parentId,
                standardKey: standardKey,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int?> parentId = const Value.absent(),
                Value<String?> standardKey = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                parentId: parentId,
                standardKey: standardKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryZeile>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                parentId = false,
                itemsRefs = false,
                itemDictionaryRefs = false,
                rulesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (itemsRefs) db.items,
                    if (itemDictionaryRefs) db.itemDictionary,
                    if (rulesRefs) db.rules,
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
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $$CategoriesTableReferences
                                ._parentIdTable(db),
                            referencedColumn: $$CategoriesTableReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (itemsRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryZeile,
                          $CategoriesTable,
                          ItemZeile,
                          $ItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._itemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).itemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (itemDictionaryRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryZeile,
                          $CategoriesTable,
                          ItemDictionaryZeile,
                          $ItemDictionaryTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._itemDictionaryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).itemDictionaryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (rulesRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryZeile,
                          $CategoriesTable,
                          RuleZeile,
                          $RulesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._rulesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).rulesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $CategoriesTable,
      CategoryZeile,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (CategoryZeile, $$CategoriesTableReferences),
      CategoryZeile,
      PrefetchHooks Function({
        bool parentId,
        bool itemsRefs,
        bool itemDictionaryRefs,
        bool rulesRefs,
      })
    >;
typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  required int receiptId,
  required int extractionId,
  required int position,
  required PositionsTyp type,
  required String sourceLineIds,
  Value<int?> refersToItemId,
  required String nameRaw,
  required String name,
  Value<double?> qty,
  Value<String?> unit,
  Value<int?> unitPriceCents,
  required int amountCents,
  Value<String?> taxCode,
  Value<int?> categoryId,
  Value<String?> categorySource,
  Value<String?> confidence,
  Value<bool> userEdited,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  Value<int> receiptId,
  Value<int> extractionId,
  Value<int> position,
  Value<PositionsTyp> type,
  Value<String> sourceLineIds,
  Value<int?> refersToItemId,
  Value<String> nameRaw,
  Value<String> name,
  Value<double?> qty,
  Value<String?> unit,
  Value<int?> unitPriceCents,
  Value<int> amountCents,
  Value<String?> taxCode,
  Value<int?> categoryId,
  Value<String?> categorySource,
  Value<String?> confidence,
  Value<bool> userEdited,
});

final class $$ItemsTableReferences
    extends BaseReferences<_$BelegDatenbank, $ItemsTable, ItemZeile> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReceiptsTable _receiptIdTable(_$BelegDatenbank db) =>
      db.receipts.createAlias('item__receipt_id__receipt__id');

  $$ReceiptsTableProcessedTableManager get receiptId {
    final $_column = $_itemColumn<int>('receipt_id')!;

    final manager = $$ReceiptsTableTableManager(
      $_db,
      $_db.receipts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receiptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExtractionsTable _extractionIdTable(_$BelegDatenbank db) =>
      db.extractions.createAlias('item__extraction_id__extraction__id');

  $$ExtractionsTableProcessedTableManager get extractionId {
    final $_column = $_itemColumn<int>('extraction_id')!;

    final manager = $$ExtractionsTableTableManager(
      $_db,
      $_db.extractions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_extractionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ItemsTable _refersToItemIdTable(_$BelegDatenbank db) =>
      db.items.createAlias('item__refers_to_item_id__item__id');

  $$ItemsTableProcessedTableManager? get refersToItemId {
    final $_column = $_itemColumn<int>('refers_to_item_id');
    if ($_column == null) return null;
    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_refersToItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$BelegDatenbank db) =>
      db.categories.createAlias('item__category_id__category__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<int>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItemsTableFilterComposer
    extends Composer<_$BelegDatenbank, $ItemsTable> {
  $$ItemsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PositionsTyp, PositionsTyp, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get sourceLineIds => $composableBuilder(
    column: $table.sourceLineIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameRaw => $composableBuilder(
    column: $table.nameRaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taxCode => $composableBuilder(
    column: $table.taxCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categorySource => $composableBuilder(
    column: $table.categorySource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get userEdited => $composableBuilder(
    column: $table.userEdited,
    builder: (column) => ColumnFilters(column),
  );

  $$ReceiptsTableFilterComposer get receiptId {
    final $$ReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExtractionsTableFilterComposer get extractionId {
    final $$ExtractionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.extractionId,
      referencedTable: $db.extractions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtractionsTableFilterComposer(
            $db: $db,
            $table: $db.extractions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableFilterComposer get refersToItemId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refersToItemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableOrderingComposer
    extends Composer<_$BelegDatenbank, $ItemsTable> {
  $$ItemsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLineIds => $composableBuilder(
    column: $table.sourceLineIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameRaw => $composableBuilder(
    column: $table.nameRaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxCode => $composableBuilder(
    column: $table.taxCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categorySource => $composableBuilder(
    column: $table.categorySource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get userEdited => $composableBuilder(
    column: $table.userEdited,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReceiptsTableOrderingComposer get receiptId {
    final $$ReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExtractionsTableOrderingComposer get extractionId {
    final $$ExtractionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.extractionId,
      referencedTable: $db.extractions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtractionsTableOrderingComposer(
            $db: $db,
            $table: $db.extractions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableOrderingComposer get refersToItemId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refersToItemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PositionsTyp, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get sourceLineIds => $composableBuilder(
    column: $table.sourceLineIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameRaw =>
      $composableBuilder(column: $table.nameRaw, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get unitPriceCents => $composableBuilder(
    column: $table.unitPriceCents,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountCents => $composableBuilder(
    column: $table.amountCents,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taxCode =>
      $composableBuilder(column: $table.taxCode, builder: (column) => column);

  GeneratedColumn<String> get categorySource => $composableBuilder(
    column: $table.categorySource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get userEdited => $composableBuilder(
    column: $table.userEdited,
    builder: (column) => column,
  );

  $$ReceiptsTableAnnotationComposer get receiptId {
    final $$ReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExtractionsTableAnnotationComposer get extractionId {
    final $$ExtractionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.extractionId,
      referencedTable: $db.extractions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtractionsTableAnnotationComposer(
            $db: $db,
            $table: $db.extractions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableAnnotationComposer get refersToItemId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.refersToItemId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $ItemsTable,
          ItemZeile,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (ItemZeile, $$ItemsTableReferences),
          ItemZeile,
          PrefetchHooks Function({
            bool receiptId,
            bool extractionId,
            bool refersToItemId,
            bool categoryId,
          })
        > {
  $$ItemsTableTableManager(_$BelegDatenbank db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> receiptId = const Value.absent(),
                Value<int> extractionId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<PositionsTyp> type = const Value.absent(),
                Value<String> sourceLineIds = const Value.absent(),
                Value<int?> refersToItemId = const Value.absent(),
                Value<String> nameRaw = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> qty = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<int?> unitPriceCents = const Value.absent(),
                Value<int> amountCents = const Value.absent(),
                Value<String?> taxCode = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<String?> categorySource = const Value.absent(),
                Value<String?> confidence = const Value.absent(),
                Value<bool> userEdited = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                receiptId: receiptId,
                extractionId: extractionId,
                position: position,
                type: type,
                sourceLineIds: sourceLineIds,
                refersToItemId: refersToItemId,
                nameRaw: nameRaw,
                name: name,
                qty: qty,
                unit: unit,
                unitPriceCents: unitPriceCents,
                amountCents: amountCents,
                taxCode: taxCode,
                categoryId: categoryId,
                categorySource: categorySource,
                confidence: confidence,
                userEdited: userEdited,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int receiptId,
                required int extractionId,
                required int position,
                required PositionsTyp type,
                required String sourceLineIds,
                Value<int?> refersToItemId = const Value.absent(),
                required String nameRaw,
                required String name,
                Value<double?> qty = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<int?> unitPriceCents = const Value.absent(),
                required int amountCents,
                Value<String?> taxCode = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<String?> categorySource = const Value.absent(),
                Value<String?> confidence = const Value.absent(),
                Value<bool> userEdited = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                receiptId: receiptId,
                extractionId: extractionId,
                position: position,
                type: type,
                sourceLineIds: sourceLineIds,
                refersToItemId: refersToItemId,
                nameRaw: nameRaw,
                name: name,
                qty: qty,
                unit: unit,
                unitPriceCents: unitPriceCents,
                amountCents: amountCents,
                taxCode: taxCode,
                categoryId: categoryId,
                categorySource: categorySource,
                confidence: confidence,
                userEdited: userEdited,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, ItemZeile>(table),
                  $$ItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                receiptId = false,
                extractionId = false,
                refersToItemId = false,
                categoryId = false,
              }) {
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
                        if (receiptId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.receiptId,
                            referencedTable: $$ItemsTableReferences
                                ._receiptIdTable(db),
                            referencedColumn: $$ItemsTableReferences
                                ._receiptIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (extractionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.extractionId,
                            referencedTable: $$ItemsTableReferences
                                ._extractionIdTable(db),
                            referencedColumn: $$ItemsTableReferences
                                ._extractionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (refersToItemId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.refersToItemId,
                            referencedTable: $$ItemsTableReferences
                                ._refersToItemIdTable(db),
                            referencedColumn: $$ItemsTableReferences
                                ._refersToItemIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$ItemsTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$ItemsTableReferences
                                ._categoryIdTable(db)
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

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $ItemsTable,
      ItemZeile,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (ItemZeile, $$ItemsTableReferences),
      ItemZeile,
      PrefetchHooks Function({
        bool receiptId,
        bool extractionId,
        bool refersToItemId,
        bool categoryId,
      })
    >;
typedef $$TaxLinesTableCreateCompanionBuilder = TaxLinesCompanion Function({
  Value<int> id,
  required int receiptId,
  Value<String?> code,
  required int ratePermille,
  Value<int?> netCents,
  Value<int?> taxCents,
  required int grossCents,
});
typedef $$TaxLinesTableUpdateCompanionBuilder = TaxLinesCompanion Function({
  Value<int> id,
  Value<int> receiptId,
  Value<String?> code,
  Value<int> ratePermille,
  Value<int?> netCents,
  Value<int?> taxCents,
  Value<int> grossCents,
});

final class $$TaxLinesTableReferences
    extends BaseReferences<_$BelegDatenbank, $TaxLinesTable, TaxLineZeile> {
  $$TaxLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReceiptsTable _receiptIdTable(_$BelegDatenbank db) =>
      db.receipts.createAlias('tax_line__receipt_id__receipt__id');

  $$ReceiptsTableProcessedTableManager get receiptId {
    final $_column = $_itemColumn<int>('receipt_id')!;

    final manager = $$ReceiptsTableTableManager(
      $_db,
      $_db.receipts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receiptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TaxLinesTableFilterComposer
    extends Composer<_$BelegDatenbank, $TaxLinesTable> {
  $$TaxLinesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratePermille => $composableBuilder(
    column: $table.ratePermille,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get netCents => $composableBuilder(
    column: $table.netCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxCents => $composableBuilder(
    column: $table.taxCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grossCents => $composableBuilder(
    column: $table.grossCents,
    builder: (column) => ColumnFilters(column),
  );

  $$ReceiptsTableFilterComposer get receiptId {
    final $$ReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaxLinesTableOrderingComposer
    extends Composer<_$BelegDatenbank, $TaxLinesTable> {
  $$TaxLinesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratePermille => $composableBuilder(
    column: $table.ratePermille,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get netCents => $composableBuilder(
    column: $table.netCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxCents => $composableBuilder(
    column: $table.taxCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grossCents => $composableBuilder(
    column: $table.grossCents,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReceiptsTableOrderingComposer get receiptId {
    final $$ReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaxLinesTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $TaxLinesTable> {
  $$TaxLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<int> get ratePermille => $composableBuilder(
    column: $table.ratePermille,
    builder: (column) => column,
  );

  GeneratedColumn<int> get netCents =>
      $composableBuilder(column: $table.netCents, builder: (column) => column);

  GeneratedColumn<int> get taxCents =>
      $composableBuilder(column: $table.taxCents, builder: (column) => column);

  GeneratedColumn<int> get grossCents => $composableBuilder(
    column: $table.grossCents,
    builder: (column) => column,
  );

  $$ReceiptsTableAnnotationComposer get receiptId {
    final $$ReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TaxLinesTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $TaxLinesTable,
          TaxLineZeile,
          $$TaxLinesTableFilterComposer,
          $$TaxLinesTableOrderingComposer,
          $$TaxLinesTableAnnotationComposer,
          $$TaxLinesTableCreateCompanionBuilder,
          $$TaxLinesTableUpdateCompanionBuilder,
          (TaxLineZeile, $$TaxLinesTableReferences),
          TaxLineZeile,
          PrefetchHooks Function({bool receiptId})
        > {
  $$TaxLinesTableTableManager(_$BelegDatenbank db, $TaxLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaxLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaxLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaxLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> receiptId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<int> ratePermille = const Value.absent(),
                Value<int?> netCents = const Value.absent(),
                Value<int?> taxCents = const Value.absent(),
                Value<int> grossCents = const Value.absent(),
              }) => TaxLinesCompanion(
                id: id,
                receiptId: receiptId,
                code: code,
                ratePermille: ratePermille,
                netCents: netCents,
                taxCents: taxCents,
                grossCents: grossCents,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int receiptId,
                Value<String?> code = const Value.absent(),
                required int ratePermille,
                Value<int?> netCents = const Value.absent(),
                Value<int?> taxCents = const Value.absent(),
                required int grossCents,
              }) => TaxLinesCompanion.insert(
                id: id,
                receiptId: receiptId,
                code: code,
                ratePermille: ratePermille,
                netCents: netCents,
                taxCents: taxCents,
                grossCents: grossCents,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaxLinesTable, TaxLineZeile>(table),
                  $$TaxLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({receiptId = false}) {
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
                    if (receiptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.receiptId,
                        referencedTable: $$TaxLinesTableReferences
                            ._receiptIdTable(db),
                        referencedColumn: $$TaxLinesTableReferences
                            ._receiptIdTable(db)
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

typedef $$TaxLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $TaxLinesTable,
      TaxLineZeile,
      $$TaxLinesTableFilterComposer,
      $$TaxLinesTableOrderingComposer,
      $$TaxLinesTableAnnotationComposer,
      $$TaxLinesTableCreateCompanionBuilder,
      $$TaxLinesTableUpdateCompanionBuilder,
      (TaxLineZeile, $$TaxLinesTableReferences),
      TaxLineZeile,
      PrefetchHooks Function({bool receiptId})
    >;
typedef $$StoreProfilesTableCreateCompanionBuilder =
    StoreProfilesCompanion Function({
      Value<int> id,
      Value<int?> storeId,
      Value<String?> chain,
      Value<double?> priceColRelX,
      Value<String?> taxCodes,
      Value<String?> qtyLayout,
      Value<String?> zoneMarkers,
      Value<String?> nonItemPatterns,
      Value<int> learnedFromCount,
    });
typedef $$StoreProfilesTableUpdateCompanionBuilder =
    StoreProfilesCompanion Function({
      Value<int> id,
      Value<int?> storeId,
      Value<String?> chain,
      Value<double?> priceColRelX,
      Value<String?> taxCodes,
      Value<String?> qtyLayout,
      Value<String?> zoneMarkers,
      Value<String?> nonItemPatterns,
      Value<int> learnedFromCount,
    });

final class $$StoreProfilesTableReferences
    extends
        BaseReferences<
          _$BelegDatenbank,
          $StoreProfilesTable,
          StoreProfileZeile
        > {
  $$StoreProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$BelegDatenbank db) =>
      db.stores.createAlias('store_profile__store_id__store__id');

  $$StoresTableProcessedTableManager? get storeId {
    final $_column = $_itemColumn<int>('store_id');
    if ($_column == null) return null;
    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StoreProfilesTableFilterComposer
    extends Composer<_$BelegDatenbank, $StoreProfilesTable> {
  $$StoreProfilesTableFilterComposer({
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

  ColumnFilters<String> get chain => $composableBuilder(
    column: $table.chain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceColRelX => $composableBuilder(
    column: $table.priceColRelX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taxCodes => $composableBuilder(
    column: $table.taxCodes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qtyLayout => $composableBuilder(
    column: $table.qtyLayout,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zoneMarkers => $composableBuilder(
    column: $table.zoneMarkers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nonItemPatterns => $composableBuilder(
    column: $table.nonItemPatterns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get learnedFromCount => $composableBuilder(
    column: $table.learnedFromCount,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoreProfilesTableOrderingComposer
    extends Composer<_$BelegDatenbank, $StoreProfilesTable> {
  $$StoreProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get chain => $composableBuilder(
    column: $table.chain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceColRelX => $composableBuilder(
    column: $table.priceColRelX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxCodes => $composableBuilder(
    column: $table.taxCodes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qtyLayout => $composableBuilder(
    column: $table.qtyLayout,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zoneMarkers => $composableBuilder(
    column: $table.zoneMarkers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nonItemPatterns => $composableBuilder(
    column: $table.nonItemPatterns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get learnedFromCount => $composableBuilder(
    column: $table.learnedFromCount,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoreProfilesTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $StoreProfilesTable> {
  $$StoreProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chain =>
      $composableBuilder(column: $table.chain, builder: (column) => column);

  GeneratedColumn<double> get priceColRelX => $composableBuilder(
    column: $table.priceColRelX,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taxCodes =>
      $composableBuilder(column: $table.taxCodes, builder: (column) => column);

  GeneratedColumn<String> get qtyLayout =>
      $composableBuilder(column: $table.qtyLayout, builder: (column) => column);

  GeneratedColumn<String> get zoneMarkers => $composableBuilder(
    column: $table.zoneMarkers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nonItemPatterns => $composableBuilder(
    column: $table.nonItemPatterns,
    builder: (column) => column,
  );

  GeneratedColumn<int> get learnedFromCount => $composableBuilder(
    column: $table.learnedFromCount,
    builder: (column) => column,
  );

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StoreProfilesTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $StoreProfilesTable,
          StoreProfileZeile,
          $$StoreProfilesTableFilterComposer,
          $$StoreProfilesTableOrderingComposer,
          $$StoreProfilesTableAnnotationComposer,
          $$StoreProfilesTableCreateCompanionBuilder,
          $$StoreProfilesTableUpdateCompanionBuilder,
          (StoreProfileZeile, $$StoreProfilesTableReferences),
          StoreProfileZeile,
          PrefetchHooks Function({bool storeId})
        > {
  $$StoreProfilesTableTableManager(
    _$BelegDatenbank db,
    $StoreProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoreProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoreProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoreProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> storeId = const Value.absent(),
                Value<String?> chain = const Value.absent(),
                Value<double?> priceColRelX = const Value.absent(),
                Value<String?> taxCodes = const Value.absent(),
                Value<String?> qtyLayout = const Value.absent(),
                Value<String?> zoneMarkers = const Value.absent(),
                Value<String?> nonItemPatterns = const Value.absent(),
                Value<int> learnedFromCount = const Value.absent(),
              }) => StoreProfilesCompanion(
                id: id,
                storeId: storeId,
                chain: chain,
                priceColRelX: priceColRelX,
                taxCodes: taxCodes,
                qtyLayout: qtyLayout,
                zoneMarkers: zoneMarkers,
                nonItemPatterns: nonItemPatterns,
                learnedFromCount: learnedFromCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> storeId = const Value.absent(),
                Value<String?> chain = const Value.absent(),
                Value<double?> priceColRelX = const Value.absent(),
                Value<String?> taxCodes = const Value.absent(),
                Value<String?> qtyLayout = const Value.absent(),
                Value<String?> zoneMarkers = const Value.absent(),
                Value<String?> nonItemPatterns = const Value.absent(),
                Value<int> learnedFromCount = const Value.absent(),
              }) => StoreProfilesCompanion.insert(
                id: id,
                storeId: storeId,
                chain: chain,
                priceColRelX: priceColRelX,
                taxCodes: taxCodes,
                qtyLayout: qtyLayout,
                zoneMarkers: zoneMarkers,
                nonItemPatterns: nonItemPatterns,
                learnedFromCount: learnedFromCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoreProfilesTable, StoreProfileZeile>(table),
                  $$StoreProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$StoreProfilesTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$StoreProfilesTableReferences
                            ._storeIdTable(db)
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

typedef $$StoreProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $StoreProfilesTable,
      StoreProfileZeile,
      $$StoreProfilesTableFilterComposer,
      $$StoreProfilesTableOrderingComposer,
      $$StoreProfilesTableAnnotationComposer,
      $$StoreProfilesTableCreateCompanionBuilder,
      $$StoreProfilesTableUpdateCompanionBuilder,
      (StoreProfileZeile, $$StoreProfilesTableReferences),
      StoreProfileZeile,
      PrefetchHooks Function({bool storeId})
    >;
typedef $$ItemDictionaryTableCreateCompanionBuilder =
    ItemDictionaryCompanion Function({
      Value<int> id,
      Value<int?> storeId,
      Value<String?> chain,
      required String rawNorm,
      required String cleanName,
      Value<int?> categoryId,
      Value<int> hits,
    });
typedef $$ItemDictionaryTableUpdateCompanionBuilder =
    ItemDictionaryCompanion Function({
      Value<int> id,
      Value<int?> storeId,
      Value<String?> chain,
      Value<String> rawNorm,
      Value<String> cleanName,
      Value<int?> categoryId,
      Value<int> hits,
    });

final class $$ItemDictionaryTableReferences
    extends
        BaseReferences<
          _$BelegDatenbank,
          $ItemDictionaryTable,
          ItemDictionaryZeile
        > {
  $$ItemDictionaryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $StoresTable _storeIdTable(_$BelegDatenbank db) =>
      db.stores.createAlias('item_dictionary__store_id__store__id');

  $$StoresTableProcessedTableManager? get storeId {
    final $_column = $_itemColumn<int>('store_id');
    if ($_column == null) return null;
    final manager = $$StoresTableTableManager(
      $_db,
      $_db.stores,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_storeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$BelegDatenbank db) =>
      db.categories.createAlias('item_dictionary__category_id__category__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<int>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItemDictionaryTableFilterComposer
    extends Composer<_$BelegDatenbank, $ItemDictionaryTable> {
  $$ItemDictionaryTableFilterComposer({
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

  ColumnFilters<String> get chain => $composableBuilder(
    column: $table.chain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawNorm => $composableBuilder(
    column: $table.rawNorm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cleanName => $composableBuilder(
    column: $table.cleanName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hits => $composableBuilder(
    column: $table.hits,
    builder: (column) => ColumnFilters(column),
  );

  $$StoresTableFilterComposer get storeId {
    final $$StoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableFilterComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemDictionaryTableOrderingComposer
    extends Composer<_$BelegDatenbank, $ItemDictionaryTable> {
  $$ItemDictionaryTableOrderingComposer({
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

  ColumnOrderings<String> get chain => $composableBuilder(
    column: $table.chain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawNorm => $composableBuilder(
    column: $table.rawNorm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cleanName => $composableBuilder(
    column: $table.cleanName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hits => $composableBuilder(
    column: $table.hits,
    builder: (column) => ColumnOrderings(column),
  );

  $$StoresTableOrderingComposer get storeId {
    final $$StoresTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableOrderingComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemDictionaryTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $ItemDictionaryTable> {
  $$ItemDictionaryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get chain =>
      $composableBuilder(column: $table.chain, builder: (column) => column);

  GeneratedColumn<String> get rawNorm =>
      $composableBuilder(column: $table.rawNorm, builder: (column) => column);

  GeneratedColumn<String> get cleanName =>
      $composableBuilder(column: $table.cleanName, builder: (column) => column);

  GeneratedColumn<int> get hits =>
      $composableBuilder(column: $table.hits, builder: (column) => column);

  $$StoresTableAnnotationComposer get storeId {
    final $$StoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.storeId,
      referencedTable: $db.stores,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StoresTableAnnotationComposer(
            $db: $db,
            $table: $db.stores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItemDictionaryTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $ItemDictionaryTable,
          ItemDictionaryZeile,
          $$ItemDictionaryTableFilterComposer,
          $$ItemDictionaryTableOrderingComposer,
          $$ItemDictionaryTableAnnotationComposer,
          $$ItemDictionaryTableCreateCompanionBuilder,
          $$ItemDictionaryTableUpdateCompanionBuilder,
          (ItemDictionaryZeile, $$ItemDictionaryTableReferences),
          ItemDictionaryZeile,
          PrefetchHooks Function({bool storeId, bool categoryId})
        > {
  $$ItemDictionaryTableTableManager(
    _$BelegDatenbank db,
    $ItemDictionaryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemDictionaryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemDictionaryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemDictionaryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> storeId = const Value.absent(),
                Value<String?> chain = const Value.absent(),
                Value<String> rawNorm = const Value.absent(),
                Value<String> cleanName = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<int> hits = const Value.absent(),
              }) => ItemDictionaryCompanion(
                id: id,
                storeId: storeId,
                chain: chain,
                rawNorm: rawNorm,
                cleanName: cleanName,
                categoryId: categoryId,
                hits: hits,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> storeId = const Value.absent(),
                Value<String?> chain = const Value.absent(),
                required String rawNorm,
                required String cleanName,
                Value<int?> categoryId = const Value.absent(),
                Value<int> hits = const Value.absent(),
              }) => ItemDictionaryCompanion.insert(
                id: id,
                storeId: storeId,
                chain: chain,
                rawNorm: rawNorm,
                cleanName: cleanName,
                categoryId: categoryId,
                hits: hits,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemDictionaryTable, ItemDictionaryZeile>(table),
                  $$ItemDictionaryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({storeId = false, categoryId = false}) {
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
                    if (storeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.storeId,
                        referencedTable: $$ItemDictionaryTableReferences
                            ._storeIdTable(db),
                        referencedColumn: $$ItemDictionaryTableReferences
                            ._storeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$ItemDictionaryTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$ItemDictionaryTableReferences
                            ._categoryIdTable(db)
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

typedef $$ItemDictionaryTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $ItemDictionaryTable,
      ItemDictionaryZeile,
      $$ItemDictionaryTableFilterComposer,
      $$ItemDictionaryTableOrderingComposer,
      $$ItemDictionaryTableAnnotationComposer,
      $$ItemDictionaryTableCreateCompanionBuilder,
      $$ItemDictionaryTableUpdateCompanionBuilder,
      (ItemDictionaryZeile, $$ItemDictionaryTableReferences),
      ItemDictionaryZeile,
      PrefetchHooks Function({bool storeId, bool categoryId})
    >;
typedef $$CorrectionsTableCreateCompanionBuilder =
    CorrectionsCompanion Function({
      Value<int> id,
      required int receiptId,
      Value<int?> itemId,
      required String kind,
      Value<String?> beforeJson,
      Value<String?> afterJson,
      Value<String?> lineIds,
      required DateTime createdAt,
    });
typedef $$CorrectionsTableUpdateCompanionBuilder =
    CorrectionsCompanion Function({
      Value<int> id,
      Value<int> receiptId,
      Value<int?> itemId,
      Value<String> kind,
      Value<String?> beforeJson,
      Value<String?> afterJson,
      Value<String?> lineIds,
      Value<DateTime> createdAt,
    });

final class $$CorrectionsTableReferences
    extends
        BaseReferences<_$BelegDatenbank, $CorrectionsTable, CorrectionZeile> {
  $$CorrectionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReceiptsTable _receiptIdTable(_$BelegDatenbank db) =>
      db.receipts.createAlias('correction__receipt_id__receipt__id');

  $$ReceiptsTableProcessedTableManager get receiptId {
    final $_column = $_itemColumn<int>('receipt_id')!;

    final manager = $$ReceiptsTableTableManager(
      $_db,
      $_db.receipts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receiptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CorrectionsTableFilterComposer
    extends Composer<_$BelegDatenbank, $CorrectionsTable> {
  $$CorrectionsTableFilterComposer({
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

  ColumnFilters<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get afterJson => $composableBuilder(
    column: $table.afterJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lineIds => $composableBuilder(
    column: $table.lineIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ReceiptsTableFilterComposer get receiptId {
    final $$ReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CorrectionsTableOrderingComposer
    extends Composer<_$BelegDatenbank, $CorrectionsTable> {
  $$CorrectionsTableOrderingComposer({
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

  ColumnOrderings<int> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get afterJson => $composableBuilder(
    column: $table.afterJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lineIds => $composableBuilder(
    column: $table.lineIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReceiptsTableOrderingComposer get receiptId {
    final $$ReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CorrectionsTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $CorrectionsTable> {
  $$CorrectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get beforeJson => $composableBuilder(
    column: $table.beforeJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get afterJson =>
      $composableBuilder(column: $table.afterJson, builder: (column) => column);

  GeneratedColumn<String> get lineIds =>
      $composableBuilder(column: $table.lineIds, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ReceiptsTableAnnotationComposer get receiptId {
    final $$ReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CorrectionsTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $CorrectionsTable,
          CorrectionZeile,
          $$CorrectionsTableFilterComposer,
          $$CorrectionsTableOrderingComposer,
          $$CorrectionsTableAnnotationComposer,
          $$CorrectionsTableCreateCompanionBuilder,
          $$CorrectionsTableUpdateCompanionBuilder,
          (CorrectionZeile, $$CorrectionsTableReferences),
          CorrectionZeile,
          PrefetchHooks Function({bool receiptId})
        > {
  $$CorrectionsTableTableManager(_$BelegDatenbank db, $CorrectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CorrectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CorrectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CorrectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> receiptId = const Value.absent(),
                Value<int?> itemId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> beforeJson = const Value.absent(),
                Value<String?> afterJson = const Value.absent(),
                Value<String?> lineIds = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CorrectionsCompanion(
                id: id,
                receiptId: receiptId,
                itemId: itemId,
                kind: kind,
                beforeJson: beforeJson,
                afterJson: afterJson,
                lineIds: lineIds,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int receiptId,
                Value<int?> itemId = const Value.absent(),
                required String kind,
                Value<String?> beforeJson = const Value.absent(),
                Value<String?> afterJson = const Value.absent(),
                Value<String?> lineIds = const Value.absent(),
                required DateTime createdAt,
              }) => CorrectionsCompanion.insert(
                id: id,
                receiptId: receiptId,
                itemId: itemId,
                kind: kind,
                beforeJson: beforeJson,
                afterJson: afterJson,
                lineIds: lineIds,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CorrectionsTable, CorrectionZeile>(table),
                  $$CorrectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({receiptId = false}) {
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
                    if (receiptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.receiptId,
                        referencedTable: $$CorrectionsTableReferences
                            ._receiptIdTable(db),
                        referencedColumn: $$CorrectionsTableReferences
                            ._receiptIdTable(db)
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

typedef $$CorrectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $CorrectionsTable,
      CorrectionZeile,
      $$CorrectionsTableFilterComposer,
      $$CorrectionsTableOrderingComposer,
      $$CorrectionsTableAnnotationComposer,
      $$CorrectionsTableCreateCompanionBuilder,
      $$CorrectionsTableUpdateCompanionBuilder,
      (CorrectionZeile, $$CorrectionsTableReferences),
      CorrectionZeile,
      PrefetchHooks Function({bool receiptId})
    >;
typedef $$HistoriesTableCreateCompanionBuilder = HistoriesCompanion Function({
  Value<int> id,
  required int receiptId,
  required DateTime createdAt,
  required String resultJson,
  Value<bool> verified,
});
typedef $$HistoriesTableUpdateCompanionBuilder = HistoriesCompanion Function({
  Value<int> id,
  Value<int> receiptId,
  Value<DateTime> createdAt,
  Value<String> resultJson,
  Value<bool> verified,
});

final class $$HistoriesTableReferences
    extends BaseReferences<_$BelegDatenbank, $HistoriesTable, HistoryZeile> {
  $$HistoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReceiptsTable _receiptIdTable(_$BelegDatenbank db) =>
      db.receipts.createAlias('history__receipt_id__receipt__id');

  $$ReceiptsTableProcessedTableManager get receiptId {
    final $_column = $_itemColumn<int>('receipt_id')!;

    final manager = $$ReceiptsTableTableManager(
      $_db,
      $_db.receipts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receiptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HistoriesTableFilterComposer
    extends Composer<_$BelegDatenbank, $HistoriesTable> {
  $$HistoriesTableFilterComposer({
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

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnFilters(column),
  );

  $$ReceiptsTableFilterComposer get receiptId {
    final $$ReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistoriesTableOrderingComposer
    extends Composer<_$BelegDatenbank, $HistoriesTable> {
  $$HistoriesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReceiptsTableOrderingComposer get receiptId {
    final $$ReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistoriesTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $HistoriesTable> {
  $$HistoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => column);

  $$ReceiptsTableAnnotationComposer get receiptId {
    final $$ReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HistoriesTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $HistoriesTable,
          HistoryZeile,
          $$HistoriesTableFilterComposer,
          $$HistoriesTableOrderingComposer,
          $$HistoriesTableAnnotationComposer,
          $$HistoriesTableCreateCompanionBuilder,
          $$HistoriesTableUpdateCompanionBuilder,
          (HistoryZeile, $$HistoriesTableReferences),
          HistoryZeile,
          PrefetchHooks Function({bool receiptId})
        > {
  $$HistoriesTableTableManager(_$BelegDatenbank db, $HistoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> receiptId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> resultJson = const Value.absent(),
                Value<bool> verified = const Value.absent(),
              }) => HistoriesCompanion(
                id: id,
                receiptId: receiptId,
                createdAt: createdAt,
                resultJson: resultJson,
                verified: verified,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int receiptId,
                required DateTime createdAt,
                required String resultJson,
                Value<bool> verified = const Value.absent(),
              }) => HistoriesCompanion.insert(
                id: id,
                receiptId: receiptId,
                createdAt: createdAt,
                resultJson: resultJson,
                verified: verified,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoriesTable, HistoryZeile>(table),
                  $$HistoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({receiptId = false}) {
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
                    if (receiptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.receiptId,
                        referencedTable: $$HistoriesTableReferences
                            ._receiptIdTable(db),
                        referencedColumn: $$HistoriesTableReferences
                            ._receiptIdTable(db)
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

typedef $$HistoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $HistoriesTable,
      HistoryZeile,
      $$HistoriesTableFilterComposer,
      $$HistoriesTableOrderingComposer,
      $$HistoriesTableAnnotationComposer,
      $$HistoriesTableCreateCompanionBuilder,
      $$HistoriesTableUpdateCompanionBuilder,
      (HistoryZeile, $$HistoriesTableReferences),
      HistoryZeile,
      PrefetchHooks Function({bool receiptId})
    >;
typedef $$RulesTableCreateCompanionBuilder = RulesCompanion Function({
  Value<int> id,
  required String pattern,
  required String source,
  required int categoryId,
  required DateTime createdAt,
});
typedef $$RulesTableUpdateCompanionBuilder = RulesCompanion Function({
  Value<int> id,
  Value<String> pattern,
  Value<String> source,
  Value<int> categoryId,
  Value<DateTime> createdAt,
});

final class $$RulesTableReferences
    extends BaseReferences<_$BelegDatenbank, $RulesTable, RuleZeile> {
  $$RulesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$BelegDatenbank db) =>
      db.categories.createAlias('rule__category_id__category__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RulesTableFilterComposer
    extends Composer<_$BelegDatenbank, $RulesTable> {
  $$RulesTableFilterComposer({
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

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RulesTableOrderingComposer
    extends Composer<_$BelegDatenbank, $RulesTable> {
  $$RulesTableOrderingComposer({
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

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RulesTableAnnotationComposer
    extends Composer<_$BelegDatenbank, $RulesTable> {
  $$RulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RulesTableTableManager
    extends
        RootTableManager<
          _$BelegDatenbank,
          $RulesTable,
          RuleZeile,
          $$RulesTableFilterComposer,
          $$RulesTableOrderingComposer,
          $$RulesTableAnnotationComposer,
          $$RulesTableCreateCompanionBuilder,
          $$RulesTableUpdateCompanionBuilder,
          (RuleZeile, $$RulesTableReferences),
          RuleZeile,
          PrefetchHooks Function({bool categoryId})
        > {
  $$RulesTableTableManager(_$BelegDatenbank db, $RulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RulesCompanion(
                id: id,
                pattern: pattern,
                source: source,
                categoryId: categoryId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String pattern,
                required String source,
                required int categoryId,
                required DateTime createdAt,
              }) => RulesCompanion.insert(
                id: id,
                pattern: pattern,
                source: source,
                categoryId: categoryId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RulesTable, RuleZeile>(table),
                  $$RulesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$RulesTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$RulesTableReferences
                            ._categoryIdTable(db)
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

typedef $$RulesTableProcessedTableManager =
    ProcessedTableManager<
      _$BelegDatenbank,
      $RulesTable,
      RuleZeile,
      $$RulesTableFilterComposer,
      $$RulesTableOrderingComposer,
      $$RulesTableAnnotationComposer,
      $$RulesTableCreateCompanionBuilder,
      $$RulesTableUpdateCompanionBuilder,
      (RuleZeile, $$RulesTableReferences),
      RuleZeile,
      PrefetchHooks Function({bool categoryId})
    >;

class $BelegDatenbankManager {
  final _$BelegDatenbank _db;
  $BelegDatenbankManager(this._db);
  $ReceiptFtsTableManager get receiptFts =>
      $ReceiptFtsTableManager(_db, _db.receiptFts);
  $$StoresTableTableManager get stores =>
      $$StoresTableTableManager(_db, _db.stores);
  $$ReceiptsTableTableManager get receipts =>
      $$ReceiptsTableTableManager(_db, _db.receipts);
  $$ExtractionsTableTableManager get extractions =>
      $$ExtractionsTableTableManager(_db, _db.extractions);
  $$ReceiptFilesTableTableManager get receiptFiles =>
      $$ReceiptFilesTableTableManager(_db, _db.receiptFiles);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$TaxLinesTableTableManager get taxLines =>
      $$TaxLinesTableTableManager(_db, _db.taxLines);
  $$StoreProfilesTableTableManager get storeProfiles =>
      $$StoreProfilesTableTableManager(_db, _db.storeProfiles);
  $$ItemDictionaryTableTableManager get itemDictionary =>
      $$ItemDictionaryTableTableManager(_db, _db.itemDictionary);
  $$CorrectionsTableTableManager get corrections =>
      $$CorrectionsTableTableManager(_db, _db.corrections);
  $$HistoriesTableTableManager get histories =>
      $$HistoriesTableTableManager(_db, _db.histories);
  $$RulesTableTableManager get rules =>
      $$RulesTableTableManager(_db, _db.rules);
}
