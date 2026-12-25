// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $IdentityMetaTable extends IdentityMeta
    with TableInfo<$IdentityMetaTable, IdentityMetaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IdentityMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _edPublicMeta = const VerificationMeta(
    'edPublic',
  );
  @override
  late final GeneratedColumn<Uint8List> edPublic = GeneratedColumn<Uint8List>(
    'ed_public',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xPublicMeta = const VerificationMeta(
    'xPublic',
  );
  @override
  late final GeneratedColumn<Uint8List> xPublic = GeneratedColumn<Uint8List>(
    'x_public',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deviceId,
    displayName,
    edPublic,
    xPublic,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'identity_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<IdentityMetaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('ed_public')) {
      context.handle(
        _edPublicMeta,
        edPublic.isAcceptableOrUnknown(data['ed_public']!, _edPublicMeta),
      );
    } else if (isInserting) {
      context.missing(_edPublicMeta);
    }
    if (data.containsKey('x_public')) {
      context.handle(
        _xPublicMeta,
        xPublic.isAcceptableOrUnknown(data['x_public']!, _xPublicMeta),
      );
    } else if (isInserting) {
      context.missing(_xPublicMeta);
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
  IdentityMetaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IdentityMetaRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      edPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}ed_public'],
      )!,
      xPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}x_public'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $IdentityMetaTable createAlias(String alias) {
    return $IdentityMetaTable(attachedDatabase, alias);
  }
}

class IdentityMetaRow extends DataClass implements Insertable<IdentityMetaRow> {
  final int id;
  final String deviceId;
  final String displayName;
  final Uint8List edPublic;
  final Uint8List xPublic;
  final int createdAt;
  const IdentityMetaRow({
    required this.id,
    required this.deviceId,
    required this.displayName,
    required this.edPublic,
    required this.xPublic,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['device_id'] = Variable<String>(deviceId);
    map['display_name'] = Variable<String>(displayName);
    map['ed_public'] = Variable<Uint8List>(edPublic);
    map['x_public'] = Variable<Uint8List>(xPublic);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  IdentityMetaCompanion toCompanion(bool nullToAbsent) {
    return IdentityMetaCompanion(
      id: Value(id),
      deviceId: Value(deviceId),
      displayName: Value(displayName),
      edPublic: Value(edPublic),
      xPublic: Value(xPublic),
      createdAt: Value(createdAt),
    );
  }

  factory IdentityMetaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IdentityMetaRow(
      id: serializer.fromJson<int>(json['id']),
      deviceId: serializer.fromJson<String>(json['deviceId']),
      displayName: serializer.fromJson<String>(json['displayName']),
      edPublic: serializer.fromJson<Uint8List>(json['edPublic']),
      xPublic: serializer.fromJson<Uint8List>(json['xPublic']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deviceId': serializer.toJson<String>(deviceId),
      'displayName': serializer.toJson<String>(displayName),
      'edPublic': serializer.toJson<Uint8List>(edPublic),
      'xPublic': serializer.toJson<Uint8List>(xPublic),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  IdentityMetaRow copyWith({
    int? id,
    String? deviceId,
    String? displayName,
    Uint8List? edPublic,
    Uint8List? xPublic,
    int? createdAt,
  }) => IdentityMetaRow(
    id: id ?? this.id,
    deviceId: deviceId ?? this.deviceId,
    displayName: displayName ?? this.displayName,
    edPublic: edPublic ?? this.edPublic,
    xPublic: xPublic ?? this.xPublic,
    createdAt: createdAt ?? this.createdAt,
  );
  IdentityMetaRow copyWithCompanion(IdentityMetaCompanion data) {
    return IdentityMetaRow(
      id: data.id.present ? data.id.value : this.id,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      edPublic: data.edPublic.present ? data.edPublic.value : this.edPublic,
      xPublic: data.xPublic.present ? data.xPublic.value : this.xPublic,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IdentityMetaRow(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('displayName: $displayName, ')
          ..write('edPublic: $edPublic, ')
          ..write('xPublic: $xPublic, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deviceId,
    displayName,
    $driftBlobEquality.hash(edPublic),
    $driftBlobEquality.hash(xPublic),
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IdentityMetaRow &&
          other.id == this.id &&
          other.deviceId == this.deviceId &&
          other.displayName == this.displayName &&
          $driftBlobEquality.equals(other.edPublic, this.edPublic) &&
          $driftBlobEquality.equals(other.xPublic, this.xPublic) &&
          other.createdAt == this.createdAt);
}

class IdentityMetaCompanion extends UpdateCompanion<IdentityMetaRow> {
  final Value<int> id;
  final Value<String> deviceId;
  final Value<String> displayName;
  final Value<Uint8List> edPublic;
  final Value<Uint8List> xPublic;
  final Value<int> createdAt;
  const IdentityMetaCompanion({
    this.id = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.displayName = const Value.absent(),
    this.edPublic = const Value.absent(),
    this.xPublic = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  IdentityMetaCompanion.insert({
    this.id = const Value.absent(),
    required String deviceId,
    required String displayName,
    required Uint8List edPublic,
    required Uint8List xPublic,
    required int createdAt,
  }) : deviceId = Value(deviceId),
       displayName = Value(displayName),
       edPublic = Value(edPublic),
       xPublic = Value(xPublic),
       createdAt = Value(createdAt);
  static Insertable<IdentityMetaRow> custom({
    Expression<int>? id,
    Expression<String>? deviceId,
    Expression<String>? displayName,
    Expression<Uint8List>? edPublic,
    Expression<Uint8List>? xPublic,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deviceId != null) 'device_id': deviceId,
      if (displayName != null) 'display_name': displayName,
      if (edPublic != null) 'ed_public': edPublic,
      if (xPublic != null) 'x_public': xPublic,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  IdentityMetaCompanion copyWith({
    Value<int>? id,
    Value<String>? deviceId,
    Value<String>? displayName,
    Value<Uint8List>? edPublic,
    Value<Uint8List>? xPublic,
    Value<int>? createdAt,
  }) {
    return IdentityMetaCompanion(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      displayName: displayName ?? this.displayName,
      edPublic: edPublic ?? this.edPublic,
      xPublic: xPublic ?? this.xPublic,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (edPublic.present) {
      map['ed_public'] = Variable<Uint8List>(edPublic.value);
    }
    if (xPublic.present) {
      map['x_public'] = Variable<Uint8List>(xPublic.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IdentityMetaCompanion(')
          ..write('id: $id, ')
          ..write('deviceId: $deviceId, ')
          ..write('displayName: $displayName, ')
          ..write('edPublic: $edPublic, ')
          ..write('xPublic: $xPublic, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ContactsTable extends Contacts with TableInfo<$ContactsTable, Contact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _edPublicMeta = const VerificationMeta(
    'edPublic',
  );
  @override
  late final GeneratedColumn<Uint8List> edPublic = GeneratedColumn<Uint8List>(
    'ed_public',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xPublicMeta = const VerificationMeta(
    'xPublic',
  );
  @override
  late final GeneratedColumn<Uint8List> xPublic = GeneratedColumn<Uint8List>(
    'x_public',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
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
  static const VerificationMeta _blockedMeta = const VerificationMeta(
    'blocked',
  );
  @override
  late final GeneratedColumn<bool> blocked = GeneratedColumn<bool>(
    'blocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("blocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _mutedMeta = const VerificationMeta('muted');
  @override
  late final GeneratedColumn<bool> muted = GeneratedColumn<bool>(
    'muted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("muted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verifiedAtMeta = const VerificationMeta(
    'verifiedAt',
  );
  @override
  late final GeneratedColumn<int> verifiedAt = GeneratedColumn<int>(
    'verified_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    deviceId,
    edPublic,
    xPublic,
    displayName,
    verified,
    blocked,
    muted,
    addedAt,
    verifiedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Contact> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('ed_public')) {
      context.handle(
        _edPublicMeta,
        edPublic.isAcceptableOrUnknown(data['ed_public']!, _edPublicMeta),
      );
    } else if (isInserting) {
      context.missing(_edPublicMeta);
    }
    if (data.containsKey('x_public')) {
      context.handle(
        _xPublicMeta,
        xPublic.isAcceptableOrUnknown(data['x_public']!, _xPublicMeta),
      );
    } else if (isInserting) {
      context.missing(_xPublicMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    }
    if (data.containsKey('blocked')) {
      context.handle(
        _blockedMeta,
        blocked.isAcceptableOrUnknown(data['blocked']!, _blockedMeta),
      );
    }
    if (data.containsKey('muted')) {
      context.handle(
        _mutedMeta,
        muted.isAcceptableOrUnknown(data['muted']!, _mutedMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('verified_at')) {
      context.handle(
        _verifiedAtMeta,
        verifiedAt.isAcceptableOrUnknown(data['verified_at']!, _verifiedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  Contact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Contact(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      edPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}ed_public'],
      )!,
      xPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}x_public'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      verified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}verified'],
      )!,
      blocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}blocked'],
      )!,
      muted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}muted'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      )!,
      verifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}verified_at'],
      ),
    );
  }

  @override
  $ContactsTable createAlias(String alias) {
    return $ContactsTable(attachedDatabase, alias);
  }
}

class Contact extends DataClass implements Insertable<Contact> {
  final String deviceId;
  final Uint8List edPublic;
  final Uint8List xPublic;
  final String displayName;
  final bool verified;
  final bool blocked;
  final bool muted;
  final int addedAt;
  final int? verifiedAt;
  const Contact({
    required this.deviceId,
    required this.edPublic,
    required this.xPublic,
    required this.displayName,
    required this.verified,
    required this.blocked,
    required this.muted,
    required this.addedAt,
    this.verifiedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<String>(deviceId);
    map['ed_public'] = Variable<Uint8List>(edPublic);
    map['x_public'] = Variable<Uint8List>(xPublic);
    map['display_name'] = Variable<String>(displayName);
    map['verified'] = Variable<bool>(verified);
    map['blocked'] = Variable<bool>(blocked);
    map['muted'] = Variable<bool>(muted);
    map['added_at'] = Variable<int>(addedAt);
    if (!nullToAbsent || verifiedAt != null) {
      map['verified_at'] = Variable<int>(verifiedAt);
    }
    return map;
  }

  ContactsCompanion toCompanion(bool nullToAbsent) {
    return ContactsCompanion(
      deviceId: Value(deviceId),
      edPublic: Value(edPublic),
      xPublic: Value(xPublic),
      displayName: Value(displayName),
      verified: Value(verified),
      blocked: Value(blocked),
      muted: Value(muted),
      addedAt: Value(addedAt),
      verifiedAt: verifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedAt),
    );
  }

  factory Contact.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Contact(
      deviceId: serializer.fromJson<String>(json['deviceId']),
      edPublic: serializer.fromJson<Uint8List>(json['edPublic']),
      xPublic: serializer.fromJson<Uint8List>(json['xPublic']),
      displayName: serializer.fromJson<String>(json['displayName']),
      verified: serializer.fromJson<bool>(json['verified']),
      blocked: serializer.fromJson<bool>(json['blocked']),
      muted: serializer.fromJson<bool>(json['muted']),
      addedAt: serializer.fromJson<int>(json['addedAt']),
      verifiedAt: serializer.fromJson<int?>(json['verifiedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String>(deviceId),
      'edPublic': serializer.toJson<Uint8List>(edPublic),
      'xPublic': serializer.toJson<Uint8List>(xPublic),
      'displayName': serializer.toJson<String>(displayName),
      'verified': serializer.toJson<bool>(verified),
      'blocked': serializer.toJson<bool>(blocked),
      'muted': serializer.toJson<bool>(muted),
      'addedAt': serializer.toJson<int>(addedAt),
      'verifiedAt': serializer.toJson<int?>(verifiedAt),
    };
  }

  Contact copyWith({
    String? deviceId,
    Uint8List? edPublic,
    Uint8List? xPublic,
    String? displayName,
    bool? verified,
    bool? blocked,
    bool? muted,
    int? addedAt,
    Value<int?> verifiedAt = const Value.absent(),
  }) => Contact(
    deviceId: deviceId ?? this.deviceId,
    edPublic: edPublic ?? this.edPublic,
    xPublic: xPublic ?? this.xPublic,
    displayName: displayName ?? this.displayName,
    verified: verified ?? this.verified,
    blocked: blocked ?? this.blocked,
    muted: muted ?? this.muted,
    addedAt: addedAt ?? this.addedAt,
    verifiedAt: verifiedAt.present ? verifiedAt.value : this.verifiedAt,
  );
  Contact copyWithCompanion(ContactsCompanion data) {
    return Contact(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      edPublic: data.edPublic.present ? data.edPublic.value : this.edPublic,
      xPublic: data.xPublic.present ? data.xPublic.value : this.xPublic,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      verified: data.verified.present ? data.verified.value : this.verified,
      blocked: data.blocked.present ? data.blocked.value : this.blocked,
      muted: data.muted.present ? data.muted.value : this.muted,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      verifiedAt: data.verifiedAt.present
          ? data.verifiedAt.value
          : this.verifiedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Contact(')
          ..write('deviceId: $deviceId, ')
          ..write('edPublic: $edPublic, ')
          ..write('xPublic: $xPublic, ')
          ..write('displayName: $displayName, ')
          ..write('verified: $verified, ')
          ..write('blocked: $blocked, ')
          ..write('muted: $muted, ')
          ..write('addedAt: $addedAt, ')
          ..write('verifiedAt: $verifiedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    deviceId,
    $driftBlobEquality.hash(edPublic),
    $driftBlobEquality.hash(xPublic),
    displayName,
    verified,
    blocked,
    muted,
    addedAt,
    verifiedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Contact &&
          other.deviceId == this.deviceId &&
          $driftBlobEquality.equals(other.edPublic, this.edPublic) &&
          $driftBlobEquality.equals(other.xPublic, this.xPublic) &&
          other.displayName == this.displayName &&
          other.verified == this.verified &&
          other.blocked == this.blocked &&
          other.muted == this.muted &&
          other.addedAt == this.addedAt &&
          other.verifiedAt == this.verifiedAt);
}

class ContactsCompanion extends UpdateCompanion<Contact> {
  final Value<String> deviceId;
  final Value<Uint8List> edPublic;
  final Value<Uint8List> xPublic;
  final Value<String> displayName;
  final Value<bool> verified;
  final Value<bool> blocked;
  final Value<bool> muted;
  final Value<int> addedAt;
  final Value<int?> verifiedAt;
  final Value<int> rowid;
  const ContactsCompanion({
    this.deviceId = const Value.absent(),
    this.edPublic = const Value.absent(),
    this.xPublic = const Value.absent(),
    this.displayName = const Value.absent(),
    this.verified = const Value.absent(),
    this.blocked = const Value.absent(),
    this.muted = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactsCompanion.insert({
    required String deviceId,
    required Uint8List edPublic,
    required Uint8List xPublic,
    required String displayName,
    this.verified = const Value.absent(),
    this.blocked = const Value.absent(),
    this.muted = const Value.absent(),
    required int addedAt,
    this.verifiedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       edPublic = Value(edPublic),
       xPublic = Value(xPublic),
       displayName = Value(displayName),
       addedAt = Value(addedAt);
  static Insertable<Contact> custom({
    Expression<String>? deviceId,
    Expression<Uint8List>? edPublic,
    Expression<Uint8List>? xPublic,
    Expression<String>? displayName,
    Expression<bool>? verified,
    Expression<bool>? blocked,
    Expression<bool>? muted,
    Expression<int>? addedAt,
    Expression<int>? verifiedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (edPublic != null) 'ed_public': edPublic,
      if (xPublic != null) 'x_public': xPublic,
      if (displayName != null) 'display_name': displayName,
      if (verified != null) 'verified': verified,
      if (blocked != null) 'blocked': blocked,
      if (muted != null) 'muted': muted,
      if (addedAt != null) 'added_at': addedAt,
      if (verifiedAt != null) 'verified_at': verifiedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactsCompanion copyWith({
    Value<String>? deviceId,
    Value<Uint8List>? edPublic,
    Value<Uint8List>? xPublic,
    Value<String>? displayName,
    Value<bool>? verified,
    Value<bool>? blocked,
    Value<bool>? muted,
    Value<int>? addedAt,
    Value<int?>? verifiedAt,
    Value<int>? rowid,
  }) {
    return ContactsCompanion(
      deviceId: deviceId ?? this.deviceId,
      edPublic: edPublic ?? this.edPublic,
      xPublic: xPublic ?? this.xPublic,
      displayName: displayName ?? this.displayName,
      verified: verified ?? this.verified,
      blocked: blocked ?? this.blocked,
      muted: muted ?? this.muted,
      addedAt: addedAt ?? this.addedAt,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (edPublic.present) {
      map['ed_public'] = Variable<Uint8List>(edPublic.value);
    }
    if (xPublic.present) {
      map['x_public'] = Variable<Uint8List>(xPublic.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (blocked.present) {
      map['blocked'] = Variable<bool>(blocked.value);
    }
    if (muted.present) {
      map['muted'] = Variable<bool>(muted.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (verifiedAt.present) {
      map['verified_at'] = Variable<int>(verifiedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactsCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('edPublic: $edPublic, ')
          ..write('xPublic: $xPublic, ')
          ..write('displayName: $displayName, ')
          ..write('verified: $verified, ')
          ..write('blocked: $blocked, ')
          ..write('muted: $muted, ')
          ..write('addedAt: $addedAt, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeersTable extends Peers with TableInfo<$PeersTable, Peer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta(
    'deviceId',
  );
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>(
    'device_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _edPublicMeta = const VerificationMeta(
    'edPublic',
  );
  @override
  late final GeneratedColumn<Uint8List> edPublic = GeneratedColumn<Uint8List>(
    'ed_public',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xPublicMeta = const VerificationMeta(
    'xPublic',
  );
  @override
  late final GeneratedColumn<Uint8List> xPublic = GeneratedColumn<Uint8List>(
    'x_public',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endpointIdMeta = const VerificationMeta(
    'endpointId',
  );
  @override
  late final GeneratedColumn<String> endpointId = GeneratedColumn<String>(
    'endpoint_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _connectedMeta = const VerificationMeta(
    'connected',
  );
  @override
  late final GeneratedColumn<bool> connected = GeneratedColumn<bool>(
    'connected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("connected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _authenticatedMeta = const VerificationMeta(
    'authenticated',
  );
  @override
  late final GeneratedColumn<bool> authenticated = GeneratedColumn<bool>(
    'authenticated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("authenticated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _firstSeenMeta = const VerificationMeta(
    'firstSeen',
  );
  @override
  late final GeneratedColumn<int> firstSeen = GeneratedColumn<int>(
    'first_seen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenMeta = const VerificationMeta(
    'lastSeen',
  );
  @override
  late final GeneratedColumn<int> lastSeen = GeneratedColumn<int>(
    'last_seen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<int> lastSyncAt = GeneratedColumn<int>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _protocolVersionMeta = const VerificationMeta(
    'protocolVersion',
  );
  @override
  late final GeneratedColumn<int> protocolVersion = GeneratedColumn<int>(
    'protocol_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capabilitiesMeta = const VerificationMeta(
    'capabilities',
  );
  @override
  late final GeneratedColumn<int> capabilities = GeneratedColumn<int>(
    'capabilities',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hopDistanceMeta = const VerificationMeta(
    'hopDistance',
  );
  @override
  late final GeneratedColumn<int> hopDistance = GeneratedColumn<int>(
    'hop_distance',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reportedByMeta = const VerificationMeta(
    'reportedBy',
  );
  @override
  late final GeneratedColumn<String> reportedBy = GeneratedColumn<String>(
    'reported_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clockOffsetMsMeta = const VerificationMeta(
    'clockOffsetMs',
  );
  @override
  late final GeneratedColumn<int> clockOffsetMs = GeneratedColumn<int>(
    'clock_offset_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    deviceId,
    edPublic,
    xPublic,
    displayName,
    endpointId,
    connected,
    authenticated,
    firstSeen,
    lastSeen,
    lastSyncAt,
    protocolVersion,
    capabilities,
    hopDistance,
    reportedBy,
    clockOffsetMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'peers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Peer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('device_id')) {
      context.handle(
        _deviceIdMeta,
        deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('ed_public')) {
      context.handle(
        _edPublicMeta,
        edPublic.isAcceptableOrUnknown(data['ed_public']!, _edPublicMeta),
      );
    } else if (isInserting) {
      context.missing(_edPublicMeta);
    }
    if (data.containsKey('x_public')) {
      context.handle(
        _xPublicMeta,
        xPublic.isAcceptableOrUnknown(data['x_public']!, _xPublicMeta),
      );
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('endpoint_id')) {
      context.handle(
        _endpointIdMeta,
        endpointId.isAcceptableOrUnknown(data['endpoint_id']!, _endpointIdMeta),
      );
    }
    if (data.containsKey('connected')) {
      context.handle(
        _connectedMeta,
        connected.isAcceptableOrUnknown(data['connected']!, _connectedMeta),
      );
    }
    if (data.containsKey('authenticated')) {
      context.handle(
        _authenticatedMeta,
        authenticated.isAcceptableOrUnknown(
          data['authenticated']!,
          _authenticatedMeta,
        ),
      );
    }
    if (data.containsKey('first_seen')) {
      context.handle(
        _firstSeenMeta,
        firstSeen.isAcceptableOrUnknown(data['first_seen']!, _firstSeenMeta),
      );
    } else if (isInserting) {
      context.missing(_firstSeenMeta);
    }
    if (data.containsKey('last_seen')) {
      context.handle(
        _lastSeenMeta,
        lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta),
      );
    } else if (isInserting) {
      context.missing(_lastSeenMeta);
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    if (data.containsKey('protocol_version')) {
      context.handle(
        _protocolVersionMeta,
        protocolVersion.isAcceptableOrUnknown(
          data['protocol_version']!,
          _protocolVersionMeta,
        ),
      );
    }
    if (data.containsKey('capabilities')) {
      context.handle(
        _capabilitiesMeta,
        capabilities.isAcceptableOrUnknown(
          data['capabilities']!,
          _capabilitiesMeta,
        ),
      );
    }
    if (data.containsKey('hop_distance')) {
      context.handle(
        _hopDistanceMeta,
        hopDistance.isAcceptableOrUnknown(
          data['hop_distance']!,
          _hopDistanceMeta,
        ),
      );
    }
    if (data.containsKey('reported_by')) {
      context.handle(
        _reportedByMeta,
        reportedBy.isAcceptableOrUnknown(data['reported_by']!, _reportedByMeta),
      );
    }
    if (data.containsKey('clock_offset_ms')) {
      context.handle(
        _clockOffsetMsMeta,
        clockOffsetMs.isAcceptableOrUnknown(
          data['clock_offset_ms']!,
          _clockOffsetMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  Peer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Peer(
      deviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_id'],
      )!,
      edPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}ed_public'],
      )!,
      xPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}x_public'],
      ),
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      endpointId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}endpoint_id'],
      ),
      connected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}connected'],
      )!,
      authenticated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}authenticated'],
      )!,
      firstSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_seen'],
      )!,
      lastSeen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen'],
      )!,
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_sync_at'],
      ),
      protocolVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protocol_version'],
      ),
      capabilities: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capabilities'],
      ),
      hopDistance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hop_distance'],
      ),
      reportedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reported_by'],
      ),
      clockOffsetMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clock_offset_ms'],
      ),
    );
  }

  @override
  $PeersTable createAlias(String alias) {
    return $PeersTable(attachedDatabase, alias);
  }
}

class Peer extends DataClass implements Insertable<Peer> {
  final String deviceId;
  final Uint8List edPublic;
  final Uint8List? xPublic;
  final String displayName;
  final String? endpointId;
  final bool connected;
  final bool authenticated;
  final int firstSeen;
  final int lastSeen;
  final int? lastSyncAt;
  final int? protocolVersion;
  final int? capabilities;

  /// 0 when this device completed a handshake with the peer; otherwise the
  /// number of relays its newest announcement travelled through. Null when
  /// only a message from the identity was seen.
  final int? hopDistance;

  /// Directly connected peer that delivered the newest announcement.
  final String? reportedBy;
  final int? clockOffsetMs;
  const Peer({
    required this.deviceId,
    required this.edPublic,
    this.xPublic,
    required this.displayName,
    this.endpointId,
    required this.connected,
    required this.authenticated,
    required this.firstSeen,
    required this.lastSeen,
    this.lastSyncAt,
    this.protocolVersion,
    this.capabilities,
    this.hopDistance,
    this.reportedBy,
    this.clockOffsetMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['device_id'] = Variable<String>(deviceId);
    map['ed_public'] = Variable<Uint8List>(edPublic);
    if (!nullToAbsent || xPublic != null) {
      map['x_public'] = Variable<Uint8List>(xPublic);
    }
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || endpointId != null) {
      map['endpoint_id'] = Variable<String>(endpointId);
    }
    map['connected'] = Variable<bool>(connected);
    map['authenticated'] = Variable<bool>(authenticated);
    map['first_seen'] = Variable<int>(firstSeen);
    map['last_seen'] = Variable<int>(lastSeen);
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<int>(lastSyncAt);
    }
    if (!nullToAbsent || protocolVersion != null) {
      map['protocol_version'] = Variable<int>(protocolVersion);
    }
    if (!nullToAbsent || capabilities != null) {
      map['capabilities'] = Variable<int>(capabilities);
    }
    if (!nullToAbsent || hopDistance != null) {
      map['hop_distance'] = Variable<int>(hopDistance);
    }
    if (!nullToAbsent || reportedBy != null) {
      map['reported_by'] = Variable<String>(reportedBy);
    }
    if (!nullToAbsent || clockOffsetMs != null) {
      map['clock_offset_ms'] = Variable<int>(clockOffsetMs);
    }
    return map;
  }

  PeersCompanion toCompanion(bool nullToAbsent) {
    return PeersCompanion(
      deviceId: Value(deviceId),
      edPublic: Value(edPublic),
      xPublic: xPublic == null && nullToAbsent
          ? const Value.absent()
          : Value(xPublic),
      displayName: Value(displayName),
      endpointId: endpointId == null && nullToAbsent
          ? const Value.absent()
          : Value(endpointId),
      connected: Value(connected),
      authenticated: Value(authenticated),
      firstSeen: Value(firstSeen),
      lastSeen: Value(lastSeen),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
      protocolVersion: protocolVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(protocolVersion),
      capabilities: capabilities == null && nullToAbsent
          ? const Value.absent()
          : Value(capabilities),
      hopDistance: hopDistance == null && nullToAbsent
          ? const Value.absent()
          : Value(hopDistance),
      reportedBy: reportedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedBy),
      clockOffsetMs: clockOffsetMs == null && nullToAbsent
          ? const Value.absent()
          : Value(clockOffsetMs),
    );
  }

  factory Peer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Peer(
      deviceId: serializer.fromJson<String>(json['deviceId']),
      edPublic: serializer.fromJson<Uint8List>(json['edPublic']),
      xPublic: serializer.fromJson<Uint8List?>(json['xPublic']),
      displayName: serializer.fromJson<String>(json['displayName']),
      endpointId: serializer.fromJson<String?>(json['endpointId']),
      connected: serializer.fromJson<bool>(json['connected']),
      authenticated: serializer.fromJson<bool>(json['authenticated']),
      firstSeen: serializer.fromJson<int>(json['firstSeen']),
      lastSeen: serializer.fromJson<int>(json['lastSeen']),
      lastSyncAt: serializer.fromJson<int?>(json['lastSyncAt']),
      protocolVersion: serializer.fromJson<int?>(json['protocolVersion']),
      capabilities: serializer.fromJson<int?>(json['capabilities']),
      hopDistance: serializer.fromJson<int?>(json['hopDistance']),
      reportedBy: serializer.fromJson<String?>(json['reportedBy']),
      clockOffsetMs: serializer.fromJson<int?>(json['clockOffsetMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deviceId': serializer.toJson<String>(deviceId),
      'edPublic': serializer.toJson<Uint8List>(edPublic),
      'xPublic': serializer.toJson<Uint8List?>(xPublic),
      'displayName': serializer.toJson<String>(displayName),
      'endpointId': serializer.toJson<String?>(endpointId),
      'connected': serializer.toJson<bool>(connected),
      'authenticated': serializer.toJson<bool>(authenticated),
      'firstSeen': serializer.toJson<int>(firstSeen),
      'lastSeen': serializer.toJson<int>(lastSeen),
      'lastSyncAt': serializer.toJson<int?>(lastSyncAt),
      'protocolVersion': serializer.toJson<int?>(protocolVersion),
      'capabilities': serializer.toJson<int?>(capabilities),
      'hopDistance': serializer.toJson<int?>(hopDistance),
      'reportedBy': serializer.toJson<String?>(reportedBy),
      'clockOffsetMs': serializer.toJson<int?>(clockOffsetMs),
    };
  }

  Peer copyWith({
    String? deviceId,
    Uint8List? edPublic,
    Value<Uint8List?> xPublic = const Value.absent(),
    String? displayName,
    Value<String?> endpointId = const Value.absent(),
    bool? connected,
    bool? authenticated,
    int? firstSeen,
    int? lastSeen,
    Value<int?> lastSyncAt = const Value.absent(),
    Value<int?> protocolVersion = const Value.absent(),
    Value<int?> capabilities = const Value.absent(),
    Value<int?> hopDistance = const Value.absent(),
    Value<String?> reportedBy = const Value.absent(),
    Value<int?> clockOffsetMs = const Value.absent(),
  }) => Peer(
    deviceId: deviceId ?? this.deviceId,
    edPublic: edPublic ?? this.edPublic,
    xPublic: xPublic.present ? xPublic.value : this.xPublic,
    displayName: displayName ?? this.displayName,
    endpointId: endpointId.present ? endpointId.value : this.endpointId,
    connected: connected ?? this.connected,
    authenticated: authenticated ?? this.authenticated,
    firstSeen: firstSeen ?? this.firstSeen,
    lastSeen: lastSeen ?? this.lastSeen,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
    protocolVersion: protocolVersion.present
        ? protocolVersion.value
        : this.protocolVersion,
    capabilities: capabilities.present ? capabilities.value : this.capabilities,
    hopDistance: hopDistance.present ? hopDistance.value : this.hopDistance,
    reportedBy: reportedBy.present ? reportedBy.value : this.reportedBy,
    clockOffsetMs: clockOffsetMs.present
        ? clockOffsetMs.value
        : this.clockOffsetMs,
  );
  Peer copyWithCompanion(PeersCompanion data) {
    return Peer(
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      edPublic: data.edPublic.present ? data.edPublic.value : this.edPublic,
      xPublic: data.xPublic.present ? data.xPublic.value : this.xPublic,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      endpointId: data.endpointId.present
          ? data.endpointId.value
          : this.endpointId,
      connected: data.connected.present ? data.connected.value : this.connected,
      authenticated: data.authenticated.present
          ? data.authenticated.value
          : this.authenticated,
      firstSeen: data.firstSeen.present ? data.firstSeen.value : this.firstSeen,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
      protocolVersion: data.protocolVersion.present
          ? data.protocolVersion.value
          : this.protocolVersion,
      capabilities: data.capabilities.present
          ? data.capabilities.value
          : this.capabilities,
      hopDistance: data.hopDistance.present
          ? data.hopDistance.value
          : this.hopDistance,
      reportedBy: data.reportedBy.present
          ? data.reportedBy.value
          : this.reportedBy,
      clockOffsetMs: data.clockOffsetMs.present
          ? data.clockOffsetMs.value
          : this.clockOffsetMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Peer(')
          ..write('deviceId: $deviceId, ')
          ..write('edPublic: $edPublic, ')
          ..write('xPublic: $xPublic, ')
          ..write('displayName: $displayName, ')
          ..write('endpointId: $endpointId, ')
          ..write('connected: $connected, ')
          ..write('authenticated: $authenticated, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('capabilities: $capabilities, ')
          ..write('hopDistance: $hopDistance, ')
          ..write('reportedBy: $reportedBy, ')
          ..write('clockOffsetMs: $clockOffsetMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    deviceId,
    $driftBlobEquality.hash(edPublic),
    $driftBlobEquality.hash(xPublic),
    displayName,
    endpointId,
    connected,
    authenticated,
    firstSeen,
    lastSeen,
    lastSyncAt,
    protocolVersion,
    capabilities,
    hopDistance,
    reportedBy,
    clockOffsetMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Peer &&
          other.deviceId == this.deviceId &&
          $driftBlobEquality.equals(other.edPublic, this.edPublic) &&
          $driftBlobEquality.equals(other.xPublic, this.xPublic) &&
          other.displayName == this.displayName &&
          other.endpointId == this.endpointId &&
          other.connected == this.connected &&
          other.authenticated == this.authenticated &&
          other.firstSeen == this.firstSeen &&
          other.lastSeen == this.lastSeen &&
          other.lastSyncAt == this.lastSyncAt &&
          other.protocolVersion == this.protocolVersion &&
          other.capabilities == this.capabilities &&
          other.hopDistance == this.hopDistance &&
          other.reportedBy == this.reportedBy &&
          other.clockOffsetMs == this.clockOffsetMs);
}

class PeersCompanion extends UpdateCompanion<Peer> {
  final Value<String> deviceId;
  final Value<Uint8List> edPublic;
  final Value<Uint8List?> xPublic;
  final Value<String> displayName;
  final Value<String?> endpointId;
  final Value<bool> connected;
  final Value<bool> authenticated;
  final Value<int> firstSeen;
  final Value<int> lastSeen;
  final Value<int?> lastSyncAt;
  final Value<int?> protocolVersion;
  final Value<int?> capabilities;
  final Value<int?> hopDistance;
  final Value<String?> reportedBy;
  final Value<int?> clockOffsetMs;
  final Value<int> rowid;
  const PeersCompanion({
    this.deviceId = const Value.absent(),
    this.edPublic = const Value.absent(),
    this.xPublic = const Value.absent(),
    this.displayName = const Value.absent(),
    this.endpointId = const Value.absent(),
    this.connected = const Value.absent(),
    this.authenticated = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.protocolVersion = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.hopDistance = const Value.absent(),
    this.reportedBy = const Value.absent(),
    this.clockOffsetMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeersCompanion.insert({
    required String deviceId,
    required Uint8List edPublic,
    this.xPublic = const Value.absent(),
    required String displayName,
    this.endpointId = const Value.absent(),
    this.connected = const Value.absent(),
    this.authenticated = const Value.absent(),
    required int firstSeen,
    required int lastSeen,
    this.lastSyncAt = const Value.absent(),
    this.protocolVersion = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.hopDistance = const Value.absent(),
    this.reportedBy = const Value.absent(),
    this.clockOffsetMs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       edPublic = Value(edPublic),
       displayName = Value(displayName),
       firstSeen = Value(firstSeen),
       lastSeen = Value(lastSeen);
  static Insertable<Peer> custom({
    Expression<String>? deviceId,
    Expression<Uint8List>? edPublic,
    Expression<Uint8List>? xPublic,
    Expression<String>? displayName,
    Expression<String>? endpointId,
    Expression<bool>? connected,
    Expression<bool>? authenticated,
    Expression<int>? firstSeen,
    Expression<int>? lastSeen,
    Expression<int>? lastSyncAt,
    Expression<int>? protocolVersion,
    Expression<int>? capabilities,
    Expression<int>? hopDistance,
    Expression<String>? reportedBy,
    Expression<int>? clockOffsetMs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deviceId != null) 'device_id': deviceId,
      if (edPublic != null) 'ed_public': edPublic,
      if (xPublic != null) 'x_public': xPublic,
      if (displayName != null) 'display_name': displayName,
      if (endpointId != null) 'endpoint_id': endpointId,
      if (connected != null) 'connected': connected,
      if (authenticated != null) 'authenticated': authenticated,
      if (firstSeen != null) 'first_seen': firstSeen,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (protocolVersion != null) 'protocol_version': protocolVersion,
      if (capabilities != null) 'capabilities': capabilities,
      if (hopDistance != null) 'hop_distance': hopDistance,
      if (reportedBy != null) 'reported_by': reportedBy,
      if (clockOffsetMs != null) 'clock_offset_ms': clockOffsetMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeersCompanion copyWith({
    Value<String>? deviceId,
    Value<Uint8List>? edPublic,
    Value<Uint8List?>? xPublic,
    Value<String>? displayName,
    Value<String?>? endpointId,
    Value<bool>? connected,
    Value<bool>? authenticated,
    Value<int>? firstSeen,
    Value<int>? lastSeen,
    Value<int?>? lastSyncAt,
    Value<int?>? protocolVersion,
    Value<int?>? capabilities,
    Value<int?>? hopDistance,
    Value<String?>? reportedBy,
    Value<int?>? clockOffsetMs,
    Value<int>? rowid,
  }) {
    return PeersCompanion(
      deviceId: deviceId ?? this.deviceId,
      edPublic: edPublic ?? this.edPublic,
      xPublic: xPublic ?? this.xPublic,
      displayName: displayName ?? this.displayName,
      endpointId: endpointId ?? this.endpointId,
      connected: connected ?? this.connected,
      authenticated: authenticated ?? this.authenticated,
      firstSeen: firstSeen ?? this.firstSeen,
      lastSeen: lastSeen ?? this.lastSeen,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      protocolVersion: protocolVersion ?? this.protocolVersion,
      capabilities: capabilities ?? this.capabilities,
      hopDistance: hopDistance ?? this.hopDistance,
      reportedBy: reportedBy ?? this.reportedBy,
      clockOffsetMs: clockOffsetMs ?? this.clockOffsetMs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (edPublic.present) {
      map['ed_public'] = Variable<Uint8List>(edPublic.value);
    }
    if (xPublic.present) {
      map['x_public'] = Variable<Uint8List>(xPublic.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (endpointId.present) {
      map['endpoint_id'] = Variable<String>(endpointId.value);
    }
    if (connected.present) {
      map['connected'] = Variable<bool>(connected.value);
    }
    if (authenticated.present) {
      map['authenticated'] = Variable<bool>(authenticated.value);
    }
    if (firstSeen.present) {
      map['first_seen'] = Variable<int>(firstSeen.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<int>(lastSeen.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<int>(lastSyncAt.value);
    }
    if (protocolVersion.present) {
      map['protocol_version'] = Variable<int>(protocolVersion.value);
    }
    if (capabilities.present) {
      map['capabilities'] = Variable<int>(capabilities.value);
    }
    if (hopDistance.present) {
      map['hop_distance'] = Variable<int>(hopDistance.value);
    }
    if (reportedBy.present) {
      map['reported_by'] = Variable<String>(reportedBy.value);
    }
    if (clockOffsetMs.present) {
      map['clock_offset_ms'] = Variable<int>(clockOffsetMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeersCompanion(')
          ..write('deviceId: $deviceId, ')
          ..write('edPublic: $edPublic, ')
          ..write('xPublic: $xPublic, ')
          ..write('displayName: $displayName, ')
          ..write('endpointId: $endpointId, ')
          ..write('connected: $connected, ')
          ..write('authenticated: $authenticated, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('protocolVersion: $protocolVersion, ')
          ..write('capabilities: $capabilities, ')
          ..write('hopDistance: $hopDistance, ')
          ..write('reportedBy: $reportedBy, ')
          ..write('clockOffsetMs: $clockOffsetMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConversationsTable extends Conversations
    with TableInfo<$ConversationsTable, Conversation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPublicMeta = const VerificationMeta(
    'isPublic',
  );
  @override
  late final GeneratedColumn<bool> isPublic = GeneratedColumn<bool>(
    'is_public',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_public" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastMessageAtMeta = const VerificationMeta(
    'lastMessageAt',
  );
  @override
  late final GeneratedColumn<int> lastMessageAt = GeneratedColumn<int>(
    'last_message_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPreviewMeta = const VerificationMeta(
    'lastPreview',
  );
  @override
  late final GeneratedColumn<String> lastPreview = GeneratedColumn<String>(
    'last_preview',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _unreadCountMeta = const VerificationMeta(
    'unreadCount',
  );
  @override
  late final GeneratedColumn<int> unreadCount = GeneratedColumn<int>(
    'unread_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    isPublic,
    lastMessageAt,
    lastPreview,
    unreadCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conversation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('is_public')) {
      context.handle(
        _isPublicMeta,
        isPublic.isAcceptableOrUnknown(data['is_public']!, _isPublicMeta),
      );
    }
    if (data.containsKey('last_message_at')) {
      context.handle(
        _lastMessageAtMeta,
        lastMessageAt.isAcceptableOrUnknown(
          data['last_message_at']!,
          _lastMessageAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastMessageAtMeta);
    }
    if (data.containsKey('last_preview')) {
      context.handle(
        _lastPreviewMeta,
        lastPreview.isAcceptableOrUnknown(
          data['last_preview']!,
          _lastPreviewMeta,
        ),
      );
    }
    if (data.containsKey('unread_count')) {
      context.handle(
        _unreadCountMeta,
        unreadCount.isAcceptableOrUnknown(
          data['unread_count']!,
          _unreadCountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conversation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conversation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      isPublic: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_public'],
      )!,
      lastMessageAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_message_at'],
      )!,
      lastPreview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_preview'],
      )!,
      unreadCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unread_count'],
      )!,
    );
  }

  @override
  $ConversationsTable createAlias(String alias) {
    return $ConversationsTable(attachedDatabase, alias);
  }
}

class Conversation extends DataClass implements Insertable<Conversation> {
  /// Peer device id, or `public` for the nearby broadcast channel.
  final String id;
  final bool isPublic;
  final int lastMessageAt;
  final String lastPreview;
  final int unreadCount;
  const Conversation({
    required this.id,
    required this.isPublic,
    required this.lastMessageAt,
    required this.lastPreview,
    required this.unreadCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['is_public'] = Variable<bool>(isPublic);
    map['last_message_at'] = Variable<int>(lastMessageAt);
    map['last_preview'] = Variable<String>(lastPreview);
    map['unread_count'] = Variable<int>(unreadCount);
    return map;
  }

  ConversationsCompanion toCompanion(bool nullToAbsent) {
    return ConversationsCompanion(
      id: Value(id),
      isPublic: Value(isPublic),
      lastMessageAt: Value(lastMessageAt),
      lastPreview: Value(lastPreview),
      unreadCount: Value(unreadCount),
    );
  }

  factory Conversation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conversation(
      id: serializer.fromJson<String>(json['id']),
      isPublic: serializer.fromJson<bool>(json['isPublic']),
      lastMessageAt: serializer.fromJson<int>(json['lastMessageAt']),
      lastPreview: serializer.fromJson<String>(json['lastPreview']),
      unreadCount: serializer.fromJson<int>(json['unreadCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'isPublic': serializer.toJson<bool>(isPublic),
      'lastMessageAt': serializer.toJson<int>(lastMessageAt),
      'lastPreview': serializer.toJson<String>(lastPreview),
      'unreadCount': serializer.toJson<int>(unreadCount),
    };
  }

  Conversation copyWith({
    String? id,
    bool? isPublic,
    int? lastMessageAt,
    String? lastPreview,
    int? unreadCount,
  }) => Conversation(
    id: id ?? this.id,
    isPublic: isPublic ?? this.isPublic,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    lastPreview: lastPreview ?? this.lastPreview,
    unreadCount: unreadCount ?? this.unreadCount,
  );
  Conversation copyWithCompanion(ConversationsCompanion data) {
    return Conversation(
      id: data.id.present ? data.id.value : this.id,
      isPublic: data.isPublic.present ? data.isPublic.value : this.isPublic,
      lastMessageAt: data.lastMessageAt.present
          ? data.lastMessageAt.value
          : this.lastMessageAt,
      lastPreview: data.lastPreview.present
          ? data.lastPreview.value
          : this.lastPreview,
      unreadCount: data.unreadCount.present
          ? data.unreadCount.value
          : this.unreadCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conversation(')
          ..write('id: $id, ')
          ..write('isPublic: $isPublic, ')
          ..write('lastMessageAt: $lastMessageAt, ')
          ..write('lastPreview: $lastPreview, ')
          ..write('unreadCount: $unreadCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, isPublic, lastMessageAt, lastPreview, unreadCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conversation &&
          other.id == this.id &&
          other.isPublic == this.isPublic &&
          other.lastMessageAt == this.lastMessageAt &&
          other.lastPreview == this.lastPreview &&
          other.unreadCount == this.unreadCount);
}

class ConversationsCompanion extends UpdateCompanion<Conversation> {
  final Value<String> id;
  final Value<bool> isPublic;
  final Value<int> lastMessageAt;
  final Value<String> lastPreview;
  final Value<int> unreadCount;
  final Value<int> rowid;
  const ConversationsCompanion({
    this.id = const Value.absent(),
    this.isPublic = const Value.absent(),
    this.lastMessageAt = const Value.absent(),
    this.lastPreview = const Value.absent(),
    this.unreadCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConversationsCompanion.insert({
    required String id,
    this.isPublic = const Value.absent(),
    required int lastMessageAt,
    this.lastPreview = const Value.absent(),
    this.unreadCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       lastMessageAt = Value(lastMessageAt);
  static Insertable<Conversation> custom({
    Expression<String>? id,
    Expression<bool>? isPublic,
    Expression<int>? lastMessageAt,
    Expression<String>? lastPreview,
    Expression<int>? unreadCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isPublic != null) 'is_public': isPublic,
      if (lastMessageAt != null) 'last_message_at': lastMessageAt,
      if (lastPreview != null) 'last_preview': lastPreview,
      if (unreadCount != null) 'unread_count': unreadCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConversationsCompanion copyWith({
    Value<String>? id,
    Value<bool>? isPublic,
    Value<int>? lastMessageAt,
    Value<String>? lastPreview,
    Value<int>? unreadCount,
    Value<int>? rowid,
  }) {
    return ConversationsCompanion(
      id: id ?? this.id,
      isPublic: isPublic ?? this.isPublic,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastPreview: lastPreview ?? this.lastPreview,
      unreadCount: unreadCount ?? this.unreadCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (isPublic.present) {
      map['is_public'] = Variable<bool>(isPublic.value);
    }
    if (lastMessageAt.present) {
      map['last_message_at'] = Variable<int>(lastMessageAt.value);
    }
    if (lastPreview.present) {
      map['last_preview'] = Variable<String>(lastPreview.value);
    }
    if (unreadCount.present) {
      map['unread_count'] = Variable<int>(unreadCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationsCompanion(')
          ..write('id: $id, ')
          ..write('isPublic: $isPublic, ')
          ..write('lastMessageAt: $lastMessageAt, ')
          ..write('lastPreview: $lastPreview, ')
          ..write('unreadCount: $unreadCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChatMessagesTable extends ChatMessages
    with TableInfo<$ChatMessagesTable, ChatMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChatMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderNameMeta = const VerificationMeta(
    'senderName',
  );
  @override
  late final GeneratedColumn<String> senderName = GeneratedColumn<String>(
    'sender_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _outgoingMeta = const VerificationMeta(
    'outgoing',
  );
  @override
  late final GeneratedColumn<bool> outgoing = GeneratedColumn<bool>(
    'outgoing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("outgoing" IN (0, 1))',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<int> kind = GeneratedColumn<int>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMetersMeta = const VerificationMeta(
    'accuracyMeters',
  );
  @override
  late final GeneratedColumn<double> accuracyMeters = GeneratedColumn<double>(
    'accuracy_meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationCapturedAtMeta =
      const VerificationMeta('locationCapturedAt');
  @override
  late final GeneratedColumn<int> locationCapturedAt = GeneratedColumn<int>(
    'location_captured_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationSourceMeta = const VerificationMeta(
    'locationSource',
  );
  @override
  late final GeneratedColumn<int> locationSource = GeneratedColumn<int>(
    'location_source',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<int> state = GeneratedColumn<int>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<int> receivedAt = GeneratedColumn<int>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hopCountMeta = const VerificationMeta(
    'hopCount',
  );
  @override
  late final GeneratedColumn<int> hopCount = GeneratedColumn<int>(
    'hop_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deliveredAtMeta = const VerificationMeta(
    'deliveredAt',
  );
  @override
  late final GeneratedColumn<int> deliveredAt = GeneratedColumn<int>(
    'delivered_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<int> readAt = GeneratedColumn<int>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readLocallyMeta = const VerificationMeta(
    'readLocally',
  );
  @override
  late final GeneratedColumn<bool> readLocally = GeneratedColumn<bool>(
    'read_locally',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("read_locally" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _readAckSentMeta = const VerificationMeta(
    'readAckSent',
  );
  @override
  late final GeneratedColumn<bool> readAckSent = GeneratedColumn<bool>(
    'read_ack_sent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("read_ack_sent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _failureReasonMeta = const VerificationMeta(
    'failureReason',
  );
  @override
  late final GeneratedColumn<String> failureReason = GeneratedColumn<String>(
    'failure_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversationId,
    senderId,
    senderName,
    outgoing,
    kind,
    body,
    latitude,
    longitude,
    accuracyMeters,
    locationCapturedAt,
    locationSource,
    state,
    createdAt,
    expiresAt,
    receivedAt,
    hopCount,
    deliveredAt,
    readAt,
    readLocally,
    readAckSent,
    failureReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChatMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('sender_name')) {
      context.handle(
        _senderNameMeta,
        senderName.isAcceptableOrUnknown(data['sender_name']!, _senderNameMeta),
      );
    }
    if (data.containsKey('outgoing')) {
      context.handle(
        _outgoingMeta,
        outgoing.isAcceptableOrUnknown(data['outgoing']!, _outgoingMeta),
      );
    } else if (isInserting) {
      context.missing(_outgoingMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('accuracy_meters')) {
      context.handle(
        _accuracyMetersMeta,
        accuracyMeters.isAcceptableOrUnknown(
          data['accuracy_meters']!,
          _accuracyMetersMeta,
        ),
      );
    }
    if (data.containsKey('location_captured_at')) {
      context.handle(
        _locationCapturedAtMeta,
        locationCapturedAt.isAcceptableOrUnknown(
          data['location_captured_at']!,
          _locationCapturedAtMeta,
        ),
      );
    }
    if (data.containsKey('location_source')) {
      context.handle(
        _locationSourceMeta,
        locationSource.isAcceptableOrUnknown(
          data['location_source']!,
          _locationSourceMeta,
        ),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('hop_count')) {
      context.handle(
        _hopCountMeta,
        hopCount.isAcceptableOrUnknown(data['hop_count']!, _hopCountMeta),
      );
    }
    if (data.containsKey('delivered_at')) {
      context.handle(
        _deliveredAtMeta,
        deliveredAt.isAcceptableOrUnknown(
          data['delivered_at']!,
          _deliveredAtMeta,
        ),
      );
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    if (data.containsKey('read_locally')) {
      context.handle(
        _readLocallyMeta,
        readLocally.isAcceptableOrUnknown(
          data['read_locally']!,
          _readLocallyMeta,
        ),
      );
    }
    if (data.containsKey('read_ack_sent')) {
      context.handle(
        _readAckSentMeta,
        readAckSent.isAcceptableOrUnknown(
          data['read_ack_sent']!,
          _readAckSentMeta,
        ),
      );
    }
    if (data.containsKey('failure_reason')) {
      context.handle(
        _failureReasonMeta,
        failureReason.isAcceptableOrUnknown(
          data['failure_reason']!,
          _failureReasonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChatMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChatMessage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      )!,
      senderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_name'],
      )!,
      outgoing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}outgoing'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kind'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      accuracyMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_meters'],
      ),
      locationCapturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_captured_at'],
      ),
      locationSource: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_source'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}state'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at'],
      )!,
      hopCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hop_count'],
      ),
      deliveredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delivered_at'],
      ),
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_at'],
      ),
      readLocally: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}read_locally'],
      )!,
      readAckSent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}read_ack_sent'],
      )!,
      failureReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}failure_reason'],
      ),
    );
  }

  @override
  $ChatMessagesTable createAlias(String alias) {
    return $ChatMessagesTable(attachedDatabase, alias);
  }
}

class ChatMessage extends DataClass implements Insertable<ChatMessage> {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final bool outgoing;

  /// 0 text, 1 location.
  final int kind;
  final String body;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final int? locationCapturedAt;
  final int? locationSource;

  /// Index into `DeliveryState`.
  final int state;
  final int createdAt;
  final int expiresAt;
  final int receivedAt;
  final int? hopCount;
  final int? deliveredAt;
  final int? readAt;
  final bool readLocally;
  final bool readAckSent;
  final String? failureReason;
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.outgoing,
    required this.kind,
    required this.body,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.locationCapturedAt,
    this.locationSource,
    required this.state,
    required this.createdAt,
    required this.expiresAt,
    required this.receivedAt,
    this.hopCount,
    this.deliveredAt,
    this.readAt,
    required this.readLocally,
    required this.readAckSent,
    this.failureReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_id'] = Variable<String>(conversationId);
    map['sender_id'] = Variable<String>(senderId);
    map['sender_name'] = Variable<String>(senderName);
    map['outgoing'] = Variable<bool>(outgoing);
    map['kind'] = Variable<int>(kind);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracyMeters != null) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters);
    }
    if (!nullToAbsent || locationCapturedAt != null) {
      map['location_captured_at'] = Variable<int>(locationCapturedAt);
    }
    if (!nullToAbsent || locationSource != null) {
      map['location_source'] = Variable<int>(locationSource);
    }
    map['state'] = Variable<int>(state);
    map['created_at'] = Variable<int>(createdAt);
    map['expires_at'] = Variable<int>(expiresAt);
    map['received_at'] = Variable<int>(receivedAt);
    if (!nullToAbsent || hopCount != null) {
      map['hop_count'] = Variable<int>(hopCount);
    }
    if (!nullToAbsent || deliveredAt != null) {
      map['delivered_at'] = Variable<int>(deliveredAt);
    }
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<int>(readAt);
    }
    map['read_locally'] = Variable<bool>(readLocally);
    map['read_ack_sent'] = Variable<bool>(readAckSent);
    if (!nullToAbsent || failureReason != null) {
      map['failure_reason'] = Variable<String>(failureReason);
    }
    return map;
  }

  ChatMessagesCompanion toCompanion(bool nullToAbsent) {
    return ChatMessagesCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      senderId: Value(senderId),
      senderName: Value(senderName),
      outgoing: Value(outgoing),
      kind: Value(kind),
      body: Value(body),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      accuracyMeters: accuracyMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyMeters),
      locationCapturedAt: locationCapturedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(locationCapturedAt),
      locationSource: locationSource == null && nullToAbsent
          ? const Value.absent()
          : Value(locationSource),
      state: Value(state),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
      receivedAt: Value(receivedAt),
      hopCount: hopCount == null && nullToAbsent
          ? const Value.absent()
          : Value(hopCount),
      deliveredAt: deliveredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveredAt),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
      readLocally: Value(readLocally),
      readAckSent: Value(readAckSent),
      failureReason: failureReason == null && nullToAbsent
          ? const Value.absent()
          : Value(failureReason),
    );
  }

  factory ChatMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChatMessage(
      id: serializer.fromJson<String>(json['id']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      senderId: serializer.fromJson<String>(json['senderId']),
      senderName: serializer.fromJson<String>(json['senderName']),
      outgoing: serializer.fromJson<bool>(json['outgoing']),
      kind: serializer.fromJson<int>(json['kind']),
      body: serializer.fromJson<String>(json['body']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracyMeters: serializer.fromJson<double?>(json['accuracyMeters']),
      locationCapturedAt: serializer.fromJson<int?>(json['locationCapturedAt']),
      locationSource: serializer.fromJson<int?>(json['locationSource']),
      state: serializer.fromJson<int>(json['state']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
      receivedAt: serializer.fromJson<int>(json['receivedAt']),
      hopCount: serializer.fromJson<int?>(json['hopCount']),
      deliveredAt: serializer.fromJson<int?>(json['deliveredAt']),
      readAt: serializer.fromJson<int?>(json['readAt']),
      readLocally: serializer.fromJson<bool>(json['readLocally']),
      readAckSent: serializer.fromJson<bool>(json['readAckSent']),
      failureReason: serializer.fromJson<String?>(json['failureReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationId': serializer.toJson<String>(conversationId),
      'senderId': serializer.toJson<String>(senderId),
      'senderName': serializer.toJson<String>(senderName),
      'outgoing': serializer.toJson<bool>(outgoing),
      'kind': serializer.toJson<int>(kind),
      'body': serializer.toJson<String>(body),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracyMeters': serializer.toJson<double?>(accuracyMeters),
      'locationCapturedAt': serializer.toJson<int?>(locationCapturedAt),
      'locationSource': serializer.toJson<int?>(locationSource),
      'state': serializer.toJson<int>(state),
      'createdAt': serializer.toJson<int>(createdAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
      'receivedAt': serializer.toJson<int>(receivedAt),
      'hopCount': serializer.toJson<int?>(hopCount),
      'deliveredAt': serializer.toJson<int?>(deliveredAt),
      'readAt': serializer.toJson<int?>(readAt),
      'readLocally': serializer.toJson<bool>(readLocally),
      'readAckSent': serializer.toJson<bool>(readAckSent),
      'failureReason': serializer.toJson<String?>(failureReason),
    };
  }

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? senderName,
    bool? outgoing,
    int? kind,
    String? body,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> accuracyMeters = const Value.absent(),
    Value<int?> locationCapturedAt = const Value.absent(),
    Value<int?> locationSource = const Value.absent(),
    int? state,
    int? createdAt,
    int? expiresAt,
    int? receivedAt,
    Value<int?> hopCount = const Value.absent(),
    Value<int?> deliveredAt = const Value.absent(),
    Value<int?> readAt = const Value.absent(),
    bool? readLocally,
    bool? readAckSent,
    Value<String?> failureReason = const Value.absent(),
  }) => ChatMessage(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    senderId: senderId ?? this.senderId,
    senderName: senderName ?? this.senderName,
    outgoing: outgoing ?? this.outgoing,
    kind: kind ?? this.kind,
    body: body ?? this.body,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    accuracyMeters: accuracyMeters.present
        ? accuracyMeters.value
        : this.accuracyMeters,
    locationCapturedAt: locationCapturedAt.present
        ? locationCapturedAt.value
        : this.locationCapturedAt,
    locationSource: locationSource.present
        ? locationSource.value
        : this.locationSource,
    state: state ?? this.state,
    createdAt: createdAt ?? this.createdAt,
    expiresAt: expiresAt ?? this.expiresAt,
    receivedAt: receivedAt ?? this.receivedAt,
    hopCount: hopCount.present ? hopCount.value : this.hopCount,
    deliveredAt: deliveredAt.present ? deliveredAt.value : this.deliveredAt,
    readAt: readAt.present ? readAt.value : this.readAt,
    readLocally: readLocally ?? this.readLocally,
    readAckSent: readAckSent ?? this.readAckSent,
    failureReason: failureReason.present
        ? failureReason.value
        : this.failureReason,
  );
  ChatMessage copyWithCompanion(ChatMessagesCompanion data) {
    return ChatMessage(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      senderName: data.senderName.present
          ? data.senderName.value
          : this.senderName,
      outgoing: data.outgoing.present ? data.outgoing.value : this.outgoing,
      kind: data.kind.present ? data.kind.value : this.kind,
      body: data.body.present ? data.body.value : this.body,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyMeters: data.accuracyMeters.present
          ? data.accuracyMeters.value
          : this.accuracyMeters,
      locationCapturedAt: data.locationCapturedAt.present
          ? data.locationCapturedAt.value
          : this.locationCapturedAt,
      locationSource: data.locationSource.present
          ? data.locationSource.value
          : this.locationSource,
      state: data.state.present ? data.state.value : this.state,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      hopCount: data.hopCount.present ? data.hopCount.value : this.hopCount,
      deliveredAt: data.deliveredAt.present
          ? data.deliveredAt.value
          : this.deliveredAt,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
      readLocally: data.readLocally.present
          ? data.readLocally.value
          : this.readLocally,
      readAckSent: data.readAckSent.present
          ? data.readAckSent.value
          : this.readAckSent,
      failureReason: data.failureReason.present
          ? data.failureReason.value
          : this.failureReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessage(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('senderId: $senderId, ')
          ..write('senderName: $senderName, ')
          ..write('outgoing: $outgoing, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('locationCapturedAt: $locationCapturedAt, ')
          ..write('locationSource: $locationSource, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('hopCount: $hopCount, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('readAt: $readAt, ')
          ..write('readLocally: $readLocally, ')
          ..write('readAckSent: $readAckSent, ')
          ..write('failureReason: $failureReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    conversationId,
    senderId,
    senderName,
    outgoing,
    kind,
    body,
    latitude,
    longitude,
    accuracyMeters,
    locationCapturedAt,
    locationSource,
    state,
    createdAt,
    expiresAt,
    receivedAt,
    hopCount,
    deliveredAt,
    readAt,
    readLocally,
    readAckSent,
    failureReason,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatMessage &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.senderId == this.senderId &&
          other.senderName == this.senderName &&
          other.outgoing == this.outgoing &&
          other.kind == this.kind &&
          other.body == this.body &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyMeters == this.accuracyMeters &&
          other.locationCapturedAt == this.locationCapturedAt &&
          other.locationSource == this.locationSource &&
          other.state == this.state &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.receivedAt == this.receivedAt &&
          other.hopCount == this.hopCount &&
          other.deliveredAt == this.deliveredAt &&
          other.readAt == this.readAt &&
          other.readLocally == this.readLocally &&
          other.readAckSent == this.readAckSent &&
          other.failureReason == this.failureReason);
}

class ChatMessagesCompanion extends UpdateCompanion<ChatMessage> {
  final Value<String> id;
  final Value<String> conversationId;
  final Value<String> senderId;
  final Value<String> senderName;
  final Value<bool> outgoing;
  final Value<int> kind;
  final Value<String> body;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracyMeters;
  final Value<int?> locationCapturedAt;
  final Value<int?> locationSource;
  final Value<int> state;
  final Value<int> createdAt;
  final Value<int> expiresAt;
  final Value<int> receivedAt;
  final Value<int?> hopCount;
  final Value<int?> deliveredAt;
  final Value<int?> readAt;
  final Value<bool> readLocally;
  final Value<bool> readAckSent;
  final Value<String?> failureReason;
  final Value<int> rowid;
  const ChatMessagesCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.senderId = const Value.absent(),
    this.senderName = const Value.absent(),
    this.outgoing = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.locationCapturedAt = const Value.absent(),
    this.locationSource = const Value.absent(),
    this.state = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.hopCount = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.readLocally = const Value.absent(),
    this.readAckSent = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChatMessagesCompanion.insert({
    required String id,
    required String conversationId,
    required String senderId,
    this.senderName = const Value.absent(),
    required bool outgoing,
    this.kind = const Value.absent(),
    required String body,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.locationCapturedAt = const Value.absent(),
    this.locationSource = const Value.absent(),
    required int state,
    required int createdAt,
    required int expiresAt,
    required int receivedAt,
    this.hopCount = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.readLocally = const Value.absent(),
    this.readAckSent = const Value.absent(),
    this.failureReason = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationId = Value(conversationId),
       senderId = Value(senderId),
       outgoing = Value(outgoing),
       body = Value(body),
       state = Value(state),
       createdAt = Value(createdAt),
       expiresAt = Value(expiresAt),
       receivedAt = Value(receivedAt);
  static Insertable<ChatMessage> custom({
    Expression<String>? id,
    Expression<String>? conversationId,
    Expression<String>? senderId,
    Expression<String>? senderName,
    Expression<bool>? outgoing,
    Expression<int>? kind,
    Expression<String>? body,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyMeters,
    Expression<int>? locationCapturedAt,
    Expression<int>? locationSource,
    Expression<int>? state,
    Expression<int>? createdAt,
    Expression<int>? expiresAt,
    Expression<int>? receivedAt,
    Expression<int>? hopCount,
    Expression<int>? deliveredAt,
    Expression<int>? readAt,
    Expression<bool>? readLocally,
    Expression<bool>? readAckSent,
    Expression<String>? failureReason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (senderId != null) 'sender_id': senderId,
      if (senderName != null) 'sender_name': senderName,
      if (outgoing != null) 'outgoing': outgoing,
      if (kind != null) 'kind': kind,
      if (body != null) 'body': body,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracy_meters': accuracyMeters,
      if (locationCapturedAt != null)
        'location_captured_at': locationCapturedAt,
      if (locationSource != null) 'location_source': locationSource,
      if (state != null) 'state': state,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (receivedAt != null) 'received_at': receivedAt,
      if (hopCount != null) 'hop_count': hopCount,
      if (deliveredAt != null) 'delivered_at': deliveredAt,
      if (readAt != null) 'read_at': readAt,
      if (readLocally != null) 'read_locally': readLocally,
      if (readAckSent != null) 'read_ack_sent': readAckSent,
      if (failureReason != null) 'failure_reason': failureReason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChatMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationId,
    Value<String>? senderId,
    Value<String>? senderName,
    Value<bool>? outgoing,
    Value<int>? kind,
    Value<String>? body,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? accuracyMeters,
    Value<int?>? locationCapturedAt,
    Value<int?>? locationSource,
    Value<int>? state,
    Value<int>? createdAt,
    Value<int>? expiresAt,
    Value<int>? receivedAt,
    Value<int?>? hopCount,
    Value<int?>? deliveredAt,
    Value<int?>? readAt,
    Value<bool>? readLocally,
    Value<bool>? readAckSent,
    Value<String?>? failureReason,
    Value<int>? rowid,
  }) {
    return ChatMessagesCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      outgoing: outgoing ?? this.outgoing,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      locationCapturedAt: locationCapturedAt ?? this.locationCapturedAt,
      locationSource: locationSource ?? this.locationSource,
      state: state ?? this.state,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      receivedAt: receivedAt ?? this.receivedAt,
      hopCount: hopCount ?? this.hopCount,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      readAt: readAt ?? this.readAt,
      readLocally: readLocally ?? this.readLocally,
      readAckSent: readAckSent ?? this.readAckSent,
      failureReason: failureReason ?? this.failureReason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (senderName.present) {
      map['sender_name'] = Variable<String>(senderName.value);
    }
    if (outgoing.present) {
      map['outgoing'] = Variable<bool>(outgoing.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(kind.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyMeters.present) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters.value);
    }
    if (locationCapturedAt.present) {
      map['location_captured_at'] = Variable<int>(locationCapturedAt.value);
    }
    if (locationSource.present) {
      map['location_source'] = Variable<int>(locationSource.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(state.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<int>(receivedAt.value);
    }
    if (hopCount.present) {
      map['hop_count'] = Variable<int>(hopCount.value);
    }
    if (deliveredAt.present) {
      map['delivered_at'] = Variable<int>(deliveredAt.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<int>(readAt.value);
    }
    if (readLocally.present) {
      map['read_locally'] = Variable<bool>(readLocally.value);
    }
    if (readAckSent.present) {
      map['read_ack_sent'] = Variable<bool>(readAckSent.value);
    }
    if (failureReason.present) {
      map['failure_reason'] = Variable<String>(failureReason.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChatMessagesCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('senderId: $senderId, ')
          ..write('senderName: $senderName, ')
          ..write('outgoing: $outgoing, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('locationCapturedAt: $locationCapturedAt, ')
          ..write('locationSource: $locationSource, ')
          ..write('state: $state, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('hopCount: $hopCount, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('readAt: $readAt, ')
          ..write('readLocally: $readLocally, ')
          ..write('readAckSent: $readAckSent, ')
          ..write('failureReason: $failureReason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessageInventoryTable extends MessageInventory
    with TableInfo<$MessageInventoryTable, InventoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessageInventoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipientIdMeta = const VerificationMeta(
    'recipientId',
  );
  @override
  late final GeneratedColumn<String> recipientId = GeneratedColumn<String>(
    'recipient_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localExpiryMeta = const VerificationMeta(
    'localExpiry',
  );
  @override
  late final GeneratedColumn<int> localExpiry = GeneratedColumn<int>(
    'local_expiry',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purgeAtMeta = const VerificationMeta(
    'purgeAt',
  );
  @override
  late final GeneratedColumn<int> purgeAt = GeneratedColumn<int>(
    'purge_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<int> receivedAt = GeneratedColumn<int>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ageAtReceiptMeta = const VerificationMeta(
    'ageAtReceipt',
  );
  @override
  late final GeneratedColumn<int> ageAtReceipt = GeneratedColumn<int>(
    'age_at_receipt',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hopCountMeta = const VerificationMeta(
    'hopCount',
  );
  @override
  late final GeneratedColumn<int> hopCount = GeneratedColumn<int>(
    'hop_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxHopsMeta = const VerificationMeta(
    'maxHops',
  );
  @override
  late final GeneratedColumn<int> maxHops = GeneratedColumn<int>(
    'max_hops',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isOwnMeta = const VerificationMeta('isOwn');
  @override
  late final GeneratedColumn<bool> isOwn = GeneratedColumn<bool>(
    'is_own',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_own" IN (0, 1))',
    ),
  );
  static const VerificationMeta _forMeMeta = const VerificationMeta('forMe');
  @override
  late final GeneratedColumn<bool> forMe = GeneratedColumn<bool>(
    'for_me',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("for_me" IN (0, 1))',
    ),
  );
  static const VerificationMeta _envelopeMeta = const VerificationMeta(
    'envelope',
  );
  @override
  late final GeneratedColumn<Uint8List> envelope = GeneratedColumn<Uint8List>(
    'envelope',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ackedMeta = const VerificationMeta('acked');
  @override
  late final GeneratedColumn<bool> acked = GeneratedColumn<bool>(
    'acked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("acked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    priority,
    senderId,
    recipientId,
    createdAt,
    expiresAt,
    localExpiry,
    purgeAt,
    receivedAt,
    ageAtReceipt,
    hopCount,
    maxHops,
    isOwn,
    forMe,
    envelope,
    size,
    acked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'message_inventory';
  @override
  VerificationContext validateIntegrity(
    Insertable<InventoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    } else if (isInserting) {
      context.missing(_priorityMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('recipient_id')) {
      context.handle(
        _recipientIdMeta,
        recipientId.isAcceptableOrUnknown(
          data['recipient_id']!,
          _recipientIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recipientIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('local_expiry')) {
      context.handle(
        _localExpiryMeta,
        localExpiry.isAcceptableOrUnknown(
          data['local_expiry']!,
          _localExpiryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localExpiryMeta);
    }
    if (data.containsKey('purge_at')) {
      context.handle(
        _purgeAtMeta,
        purgeAt.isAcceptableOrUnknown(data['purge_at']!, _purgeAtMeta),
      );
    } else if (isInserting) {
      context.missing(_purgeAtMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('age_at_receipt')) {
      context.handle(
        _ageAtReceiptMeta,
        ageAtReceipt.isAcceptableOrUnknown(
          data['age_at_receipt']!,
          _ageAtReceiptMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ageAtReceiptMeta);
    }
    if (data.containsKey('hop_count')) {
      context.handle(
        _hopCountMeta,
        hopCount.isAcceptableOrUnknown(data['hop_count']!, _hopCountMeta),
      );
    } else if (isInserting) {
      context.missing(_hopCountMeta);
    }
    if (data.containsKey('max_hops')) {
      context.handle(
        _maxHopsMeta,
        maxHops.isAcceptableOrUnknown(data['max_hops']!, _maxHopsMeta),
      );
    } else if (isInserting) {
      context.missing(_maxHopsMeta);
    }
    if (data.containsKey('is_own')) {
      context.handle(
        _isOwnMeta,
        isOwn.isAcceptableOrUnknown(data['is_own']!, _isOwnMeta),
      );
    } else if (isInserting) {
      context.missing(_isOwnMeta);
    }
    if (data.containsKey('for_me')) {
      context.handle(
        _forMeMeta,
        forMe.isAcceptableOrUnknown(data['for_me']!, _forMeMeta),
      );
    } else if (isInserting) {
      context.missing(_forMeMeta);
    }
    if (data.containsKey('envelope')) {
      context.handle(
        _envelopeMeta,
        envelope.isAcceptableOrUnknown(data['envelope']!, _envelopeMeta),
      );
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('acked')) {
      context.handle(
        _ackedMeta,
        acked.isAcceptableOrUnknown(data['acked']!, _ackedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InventoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InventoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      )!,
      recipientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipient_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
      localExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_expiry'],
      )!,
      purgeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}purge_at'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at'],
      )!,
      ageAtReceipt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age_at_receipt'],
      )!,
      hopCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hop_count'],
      )!,
      maxHops: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_hops'],
      )!,
      isOwn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_own'],
      )!,
      forMe: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}for_me'],
      )!,
      envelope: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}envelope'],
      ),
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      acked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}acked'],
      )!,
    );
  }

  @override
  $MessageInventoryTable createAlias(String alias) {
    return $MessageInventoryTable(attachedDatabase, alias);
  }
}

class InventoryRow extends DataClass implements Insertable<InventoryRow> {
  final String id;
  final int type;
  final int priority;
  final String senderId;
  final String recipientId;
  final int createdAt;
  final int expiresAt;

  /// When this device stops relaying the message (specification §8.2).
  final int localExpiry;

  /// When the tombstone itself may be removed.
  final int purgeAt;
  final int receivedAt;
  final int ageAtReceipt;
  final int hopCount;
  final int maxHops;
  final bool isOwn;
  final bool forMe;
  final Uint8List? envelope;
  final int size;
  final bool acked;
  const InventoryRow({
    required this.id,
    required this.type,
    required this.priority,
    required this.senderId,
    required this.recipientId,
    required this.createdAt,
    required this.expiresAt,
    required this.localExpiry,
    required this.purgeAt,
    required this.receivedAt,
    required this.ageAtReceipt,
    required this.hopCount,
    required this.maxHops,
    required this.isOwn,
    required this.forMe,
    this.envelope,
    required this.size,
    required this.acked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<int>(type);
    map['priority'] = Variable<int>(priority);
    map['sender_id'] = Variable<String>(senderId);
    map['recipient_id'] = Variable<String>(recipientId);
    map['created_at'] = Variable<int>(createdAt);
    map['expires_at'] = Variable<int>(expiresAt);
    map['local_expiry'] = Variable<int>(localExpiry);
    map['purge_at'] = Variable<int>(purgeAt);
    map['received_at'] = Variable<int>(receivedAt);
    map['age_at_receipt'] = Variable<int>(ageAtReceipt);
    map['hop_count'] = Variable<int>(hopCount);
    map['max_hops'] = Variable<int>(maxHops);
    map['is_own'] = Variable<bool>(isOwn);
    map['for_me'] = Variable<bool>(forMe);
    if (!nullToAbsent || envelope != null) {
      map['envelope'] = Variable<Uint8List>(envelope);
    }
    map['size'] = Variable<int>(size);
    map['acked'] = Variable<bool>(acked);
    return map;
  }

  MessageInventoryCompanion toCompanion(bool nullToAbsent) {
    return MessageInventoryCompanion(
      id: Value(id),
      type: Value(type),
      priority: Value(priority),
      senderId: Value(senderId),
      recipientId: Value(recipientId),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
      localExpiry: Value(localExpiry),
      purgeAt: Value(purgeAt),
      receivedAt: Value(receivedAt),
      ageAtReceipt: Value(ageAtReceipt),
      hopCount: Value(hopCount),
      maxHops: Value(maxHops),
      isOwn: Value(isOwn),
      forMe: Value(forMe),
      envelope: envelope == null && nullToAbsent
          ? const Value.absent()
          : Value(envelope),
      size: Value(size),
      acked: Value(acked),
    );
  }

  factory InventoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InventoryRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<int>(json['type']),
      priority: serializer.fromJson<int>(json['priority']),
      senderId: serializer.fromJson<String>(json['senderId']),
      recipientId: serializer.fromJson<String>(json['recipientId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
      localExpiry: serializer.fromJson<int>(json['localExpiry']),
      purgeAt: serializer.fromJson<int>(json['purgeAt']),
      receivedAt: serializer.fromJson<int>(json['receivedAt']),
      ageAtReceipt: serializer.fromJson<int>(json['ageAtReceipt']),
      hopCount: serializer.fromJson<int>(json['hopCount']),
      maxHops: serializer.fromJson<int>(json['maxHops']),
      isOwn: serializer.fromJson<bool>(json['isOwn']),
      forMe: serializer.fromJson<bool>(json['forMe']),
      envelope: serializer.fromJson<Uint8List?>(json['envelope']),
      size: serializer.fromJson<int>(json['size']),
      acked: serializer.fromJson<bool>(json['acked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<int>(type),
      'priority': serializer.toJson<int>(priority),
      'senderId': serializer.toJson<String>(senderId),
      'recipientId': serializer.toJson<String>(recipientId),
      'createdAt': serializer.toJson<int>(createdAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
      'localExpiry': serializer.toJson<int>(localExpiry),
      'purgeAt': serializer.toJson<int>(purgeAt),
      'receivedAt': serializer.toJson<int>(receivedAt),
      'ageAtReceipt': serializer.toJson<int>(ageAtReceipt),
      'hopCount': serializer.toJson<int>(hopCount),
      'maxHops': serializer.toJson<int>(maxHops),
      'isOwn': serializer.toJson<bool>(isOwn),
      'forMe': serializer.toJson<bool>(forMe),
      'envelope': serializer.toJson<Uint8List?>(envelope),
      'size': serializer.toJson<int>(size),
      'acked': serializer.toJson<bool>(acked),
    };
  }

  InventoryRow copyWith({
    String? id,
    int? type,
    int? priority,
    String? senderId,
    String? recipientId,
    int? createdAt,
    int? expiresAt,
    int? localExpiry,
    int? purgeAt,
    int? receivedAt,
    int? ageAtReceipt,
    int? hopCount,
    int? maxHops,
    bool? isOwn,
    bool? forMe,
    Value<Uint8List?> envelope = const Value.absent(),
    int? size,
    bool? acked,
  }) => InventoryRow(
    id: id ?? this.id,
    type: type ?? this.type,
    priority: priority ?? this.priority,
    senderId: senderId ?? this.senderId,
    recipientId: recipientId ?? this.recipientId,
    createdAt: createdAt ?? this.createdAt,
    expiresAt: expiresAt ?? this.expiresAt,
    localExpiry: localExpiry ?? this.localExpiry,
    purgeAt: purgeAt ?? this.purgeAt,
    receivedAt: receivedAt ?? this.receivedAt,
    ageAtReceipt: ageAtReceipt ?? this.ageAtReceipt,
    hopCount: hopCount ?? this.hopCount,
    maxHops: maxHops ?? this.maxHops,
    isOwn: isOwn ?? this.isOwn,
    forMe: forMe ?? this.forMe,
    envelope: envelope.present ? envelope.value : this.envelope,
    size: size ?? this.size,
    acked: acked ?? this.acked,
  );
  InventoryRow copyWithCompanion(MessageInventoryCompanion data) {
    return InventoryRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      priority: data.priority.present ? data.priority.value : this.priority,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      recipientId: data.recipientId.present
          ? data.recipientId.value
          : this.recipientId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      localExpiry: data.localExpiry.present
          ? data.localExpiry.value
          : this.localExpiry,
      purgeAt: data.purgeAt.present ? data.purgeAt.value : this.purgeAt,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      ageAtReceipt: data.ageAtReceipt.present
          ? data.ageAtReceipt.value
          : this.ageAtReceipt,
      hopCount: data.hopCount.present ? data.hopCount.value : this.hopCount,
      maxHops: data.maxHops.present ? data.maxHops.value : this.maxHops,
      isOwn: data.isOwn.present ? data.isOwn.value : this.isOwn,
      forMe: data.forMe.present ? data.forMe.value : this.forMe,
      envelope: data.envelope.present ? data.envelope.value : this.envelope,
      size: data.size.present ? data.size.value : this.size,
      acked: data.acked.present ? data.acked.value : this.acked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InventoryRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('priority: $priority, ')
          ..write('senderId: $senderId, ')
          ..write('recipientId: $recipientId, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('localExpiry: $localExpiry, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('ageAtReceipt: $ageAtReceipt, ')
          ..write('hopCount: $hopCount, ')
          ..write('maxHops: $maxHops, ')
          ..write('isOwn: $isOwn, ')
          ..write('forMe: $forMe, ')
          ..write('envelope: $envelope, ')
          ..write('size: $size, ')
          ..write('acked: $acked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    priority,
    senderId,
    recipientId,
    createdAt,
    expiresAt,
    localExpiry,
    purgeAt,
    receivedAt,
    ageAtReceipt,
    hopCount,
    maxHops,
    isOwn,
    forMe,
    $driftBlobEquality.hash(envelope),
    size,
    acked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InventoryRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.priority == this.priority &&
          other.senderId == this.senderId &&
          other.recipientId == this.recipientId &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.localExpiry == this.localExpiry &&
          other.purgeAt == this.purgeAt &&
          other.receivedAt == this.receivedAt &&
          other.ageAtReceipt == this.ageAtReceipt &&
          other.hopCount == this.hopCount &&
          other.maxHops == this.maxHops &&
          other.isOwn == this.isOwn &&
          other.forMe == this.forMe &&
          $driftBlobEquality.equals(other.envelope, this.envelope) &&
          other.size == this.size &&
          other.acked == this.acked);
}

class MessageInventoryCompanion extends UpdateCompanion<InventoryRow> {
  final Value<String> id;
  final Value<int> type;
  final Value<int> priority;
  final Value<String> senderId;
  final Value<String> recipientId;
  final Value<int> createdAt;
  final Value<int> expiresAt;
  final Value<int> localExpiry;
  final Value<int> purgeAt;
  final Value<int> receivedAt;
  final Value<int> ageAtReceipt;
  final Value<int> hopCount;
  final Value<int> maxHops;
  final Value<bool> isOwn;
  final Value<bool> forMe;
  final Value<Uint8List?> envelope;
  final Value<int> size;
  final Value<bool> acked;
  final Value<int> rowid;
  const MessageInventoryCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.priority = const Value.absent(),
    this.senderId = const Value.absent(),
    this.recipientId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.localExpiry = const Value.absent(),
    this.purgeAt = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.ageAtReceipt = const Value.absent(),
    this.hopCount = const Value.absent(),
    this.maxHops = const Value.absent(),
    this.isOwn = const Value.absent(),
    this.forMe = const Value.absent(),
    this.envelope = const Value.absent(),
    this.size = const Value.absent(),
    this.acked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessageInventoryCompanion.insert({
    required String id,
    required int type,
    required int priority,
    required String senderId,
    required String recipientId,
    required int createdAt,
    required int expiresAt,
    required int localExpiry,
    required int purgeAt,
    required int receivedAt,
    required int ageAtReceipt,
    required int hopCount,
    required int maxHops,
    required bool isOwn,
    required bool forMe,
    this.envelope = const Value.absent(),
    required int size,
    this.acked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       priority = Value(priority),
       senderId = Value(senderId),
       recipientId = Value(recipientId),
       createdAt = Value(createdAt),
       expiresAt = Value(expiresAt),
       localExpiry = Value(localExpiry),
       purgeAt = Value(purgeAt),
       receivedAt = Value(receivedAt),
       ageAtReceipt = Value(ageAtReceipt),
       hopCount = Value(hopCount),
       maxHops = Value(maxHops),
       isOwn = Value(isOwn),
       forMe = Value(forMe),
       size = Value(size);
  static Insertable<InventoryRow> custom({
    Expression<String>? id,
    Expression<int>? type,
    Expression<int>? priority,
    Expression<String>? senderId,
    Expression<String>? recipientId,
    Expression<int>? createdAt,
    Expression<int>? expiresAt,
    Expression<int>? localExpiry,
    Expression<int>? purgeAt,
    Expression<int>? receivedAt,
    Expression<int>? ageAtReceipt,
    Expression<int>? hopCount,
    Expression<int>? maxHops,
    Expression<bool>? isOwn,
    Expression<bool>? forMe,
    Expression<Uint8List>? envelope,
    Expression<int>? size,
    Expression<bool>? acked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (priority != null) 'priority': priority,
      if (senderId != null) 'sender_id': senderId,
      if (recipientId != null) 'recipient_id': recipientId,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (localExpiry != null) 'local_expiry': localExpiry,
      if (purgeAt != null) 'purge_at': purgeAt,
      if (receivedAt != null) 'received_at': receivedAt,
      if (ageAtReceipt != null) 'age_at_receipt': ageAtReceipt,
      if (hopCount != null) 'hop_count': hopCount,
      if (maxHops != null) 'max_hops': maxHops,
      if (isOwn != null) 'is_own': isOwn,
      if (forMe != null) 'for_me': forMe,
      if (envelope != null) 'envelope': envelope,
      if (size != null) 'size': size,
      if (acked != null) 'acked': acked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessageInventoryCompanion copyWith({
    Value<String>? id,
    Value<int>? type,
    Value<int>? priority,
    Value<String>? senderId,
    Value<String>? recipientId,
    Value<int>? createdAt,
    Value<int>? expiresAt,
    Value<int>? localExpiry,
    Value<int>? purgeAt,
    Value<int>? receivedAt,
    Value<int>? ageAtReceipt,
    Value<int>? hopCount,
    Value<int>? maxHops,
    Value<bool>? isOwn,
    Value<bool>? forMe,
    Value<Uint8List?>? envelope,
    Value<int>? size,
    Value<bool>? acked,
    Value<int>? rowid,
  }) {
    return MessageInventoryCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      senderId: senderId ?? this.senderId,
      recipientId: recipientId ?? this.recipientId,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      localExpiry: localExpiry ?? this.localExpiry,
      purgeAt: purgeAt ?? this.purgeAt,
      receivedAt: receivedAt ?? this.receivedAt,
      ageAtReceipt: ageAtReceipt ?? this.ageAtReceipt,
      hopCount: hopCount ?? this.hopCount,
      maxHops: maxHops ?? this.maxHops,
      isOwn: isOwn ?? this.isOwn,
      forMe: forMe ?? this.forMe,
      envelope: envelope ?? this.envelope,
      size: size ?? this.size,
      acked: acked ?? this.acked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (recipientId.present) {
      map['recipient_id'] = Variable<String>(recipientId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (localExpiry.present) {
      map['local_expiry'] = Variable<int>(localExpiry.value);
    }
    if (purgeAt.present) {
      map['purge_at'] = Variable<int>(purgeAt.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<int>(receivedAt.value);
    }
    if (ageAtReceipt.present) {
      map['age_at_receipt'] = Variable<int>(ageAtReceipt.value);
    }
    if (hopCount.present) {
      map['hop_count'] = Variable<int>(hopCount.value);
    }
    if (maxHops.present) {
      map['max_hops'] = Variable<int>(maxHops.value);
    }
    if (isOwn.present) {
      map['is_own'] = Variable<bool>(isOwn.value);
    }
    if (forMe.present) {
      map['for_me'] = Variable<bool>(forMe.value);
    }
    if (envelope.present) {
      map['envelope'] = Variable<Uint8List>(envelope.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (acked.present) {
      map['acked'] = Variable<bool>(acked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessageInventoryCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('priority: $priority, ')
          ..write('senderId: $senderId, ')
          ..write('recipientId: $recipientId, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('localExpiry: $localExpiry, ')
          ..write('purgeAt: $purgeAt, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('ageAtReceipt: $ageAtReceipt, ')
          ..write('hopCount: $hopCount, ')
          ..write('maxHops: $maxHops, ')
          ..write('isOwn: $isOwn, ')
          ..write('forMe: $forMe, ')
          ..write('envelope: $envelope, ')
          ..write('size: $size, ')
          ..write('acked: $acked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ForwardingHistoryTable extends ForwardingHistory
    with TableInfo<$ForwardingHistoryTable, ForwardingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ForwardingHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peerIdMeta = const VerificationMeta('peerId');
  @override
  late final GeneratedColumn<String> peerId = GeneratedColumn<String>(
    'peer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<int> direction = GeneratedColumn<int>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [messageId, peerId, direction, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'forwarding_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ForwardingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('peer_id')) {
      context.handle(
        _peerIdMeta,
        peerId.isAcceptableOrUnknown(data['peer_id']!, _peerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_peerIdMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {messageId, peerId, direction};
  @override
  ForwardingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ForwardingRow(
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      peerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peer_id'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}direction'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $ForwardingHistoryTable createAlias(String alias) {
    return $ForwardingHistoryTable(attachedDatabase, alias);
  }
}

class ForwardingRow extends DataClass implements Insertable<ForwardingRow> {
  final String messageId;
  final String peerId;
  final int direction;
  final int at;
  const ForwardingRow({
    required this.messageId,
    required this.peerId,
    required this.direction,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['message_id'] = Variable<String>(messageId);
    map['peer_id'] = Variable<String>(peerId);
    map['direction'] = Variable<int>(direction);
    map['at'] = Variable<int>(at);
    return map;
  }

  ForwardingHistoryCompanion toCompanion(bool nullToAbsent) {
    return ForwardingHistoryCompanion(
      messageId: Value(messageId),
      peerId: Value(peerId),
      direction: Value(direction),
      at: Value(at),
    );
  }

  factory ForwardingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ForwardingRow(
      messageId: serializer.fromJson<String>(json['messageId']),
      peerId: serializer.fromJson<String>(json['peerId']),
      direction: serializer.fromJson<int>(json['direction']),
      at: serializer.fromJson<int>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'messageId': serializer.toJson<String>(messageId),
      'peerId': serializer.toJson<String>(peerId),
      'direction': serializer.toJson<int>(direction),
      'at': serializer.toJson<int>(at),
    };
  }

  ForwardingRow copyWith({
    String? messageId,
    String? peerId,
    int? direction,
    int? at,
  }) => ForwardingRow(
    messageId: messageId ?? this.messageId,
    peerId: peerId ?? this.peerId,
    direction: direction ?? this.direction,
    at: at ?? this.at,
  );
  ForwardingRow copyWithCompanion(ForwardingHistoryCompanion data) {
    return ForwardingRow(
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      peerId: data.peerId.present ? data.peerId.value : this.peerId,
      direction: data.direction.present ? data.direction.value : this.direction,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ForwardingRow(')
          ..write('messageId: $messageId, ')
          ..write('peerId: $peerId, ')
          ..write('direction: $direction, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(messageId, peerId, direction, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ForwardingRow &&
          other.messageId == this.messageId &&
          other.peerId == this.peerId &&
          other.direction == this.direction &&
          other.at == this.at);
}

class ForwardingHistoryCompanion extends UpdateCompanion<ForwardingRow> {
  final Value<String> messageId;
  final Value<String> peerId;
  final Value<int> direction;
  final Value<int> at;
  final Value<int> rowid;
  const ForwardingHistoryCompanion({
    this.messageId = const Value.absent(),
    this.peerId = const Value.absent(),
    this.direction = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ForwardingHistoryCompanion.insert({
    required String messageId,
    required String peerId,
    required int direction,
    required int at,
    this.rowid = const Value.absent(),
  }) : messageId = Value(messageId),
       peerId = Value(peerId),
       direction = Value(direction),
       at = Value(at);
  static Insertable<ForwardingRow> custom({
    Expression<String>? messageId,
    Expression<String>? peerId,
    Expression<int>? direction,
    Expression<int>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (messageId != null) 'message_id': messageId,
      if (peerId != null) 'peer_id': peerId,
      if (direction != null) 'direction': direction,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ForwardingHistoryCompanion copyWith({
    Value<String>? messageId,
    Value<String>? peerId,
    Value<int>? direction,
    Value<int>? at,
    Value<int>? rowid,
  }) {
    return ForwardingHistoryCompanion(
      messageId: messageId ?? this.messageId,
      peerId: peerId ?? this.peerId,
      direction: direction ?? this.direction,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (peerId.present) {
      map['peer_id'] = Variable<String>(peerId.value);
    }
    if (direction.present) {
      map['direction'] = Variable<int>(direction.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ForwardingHistoryCompanion(')
          ..write('messageId: $messageId, ')
          ..write('peerId: $peerId, ')
          ..write('direction: $direction, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeliveryAcksTable extends DeliveryAcks
    with TableInfo<$DeliveryAcksTable, DeliveryAck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeliveryAcksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<int> kind = GeneratedColumn<int>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromIdMeta = const VerificationMeta('fromId');
  @override
  late final GeneratedColumn<String> fromId = GeneratedColumn<String>(
    'from_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ackMessageIdMeta = const VerificationMeta(
    'ackMessageId',
  );
  @override
  late final GeneratedColumn<String> ackMessageId = GeneratedColumn<String>(
    'ack_message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    messageId,
    kind,
    fromId,
    ackMessageId,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'delivery_acks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeliveryAck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('from_id')) {
      context.handle(
        _fromIdMeta,
        fromId.isAcceptableOrUnknown(data['from_id']!, _fromIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fromIdMeta);
    }
    if (data.containsKey('ack_message_id')) {
      context.handle(
        _ackMessageIdMeta,
        ackMessageId.isAcceptableOrUnknown(
          data['ack_message_id']!,
          _ackMessageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ackMessageIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {messageId, kind};
  @override
  DeliveryAck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeliveryAck(
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kind'],
      )!,
      fromId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_id'],
      )!,
      ackMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ack_message_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $DeliveryAcksTable createAlias(String alias) {
    return $DeliveryAcksTable(attachedDatabase, alias);
  }
}

class DeliveryAck extends DataClass implements Insertable<DeliveryAck> {
  final String messageId;

  /// 0 delivery, 1 read.
  final int kind;
  final String fromId;
  final String ackMessageId;
  final int at;
  const DeliveryAck({
    required this.messageId,
    required this.kind,
    required this.fromId,
    required this.ackMessageId,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['message_id'] = Variable<String>(messageId);
    map['kind'] = Variable<int>(kind);
    map['from_id'] = Variable<String>(fromId);
    map['ack_message_id'] = Variable<String>(ackMessageId);
    map['at'] = Variable<int>(at);
    return map;
  }

  DeliveryAcksCompanion toCompanion(bool nullToAbsent) {
    return DeliveryAcksCompanion(
      messageId: Value(messageId),
      kind: Value(kind),
      fromId: Value(fromId),
      ackMessageId: Value(ackMessageId),
      at: Value(at),
    );
  }

  factory DeliveryAck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeliveryAck(
      messageId: serializer.fromJson<String>(json['messageId']),
      kind: serializer.fromJson<int>(json['kind']),
      fromId: serializer.fromJson<String>(json['fromId']),
      ackMessageId: serializer.fromJson<String>(json['ackMessageId']),
      at: serializer.fromJson<int>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'messageId': serializer.toJson<String>(messageId),
      'kind': serializer.toJson<int>(kind),
      'fromId': serializer.toJson<String>(fromId),
      'ackMessageId': serializer.toJson<String>(ackMessageId),
      'at': serializer.toJson<int>(at),
    };
  }

  DeliveryAck copyWith({
    String? messageId,
    int? kind,
    String? fromId,
    String? ackMessageId,
    int? at,
  }) => DeliveryAck(
    messageId: messageId ?? this.messageId,
    kind: kind ?? this.kind,
    fromId: fromId ?? this.fromId,
    ackMessageId: ackMessageId ?? this.ackMessageId,
    at: at ?? this.at,
  );
  DeliveryAck copyWithCompanion(DeliveryAcksCompanion data) {
    return DeliveryAck(
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      kind: data.kind.present ? data.kind.value : this.kind,
      fromId: data.fromId.present ? data.fromId.value : this.fromId,
      ackMessageId: data.ackMessageId.present
          ? data.ackMessageId.value
          : this.ackMessageId,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryAck(')
          ..write('messageId: $messageId, ')
          ..write('kind: $kind, ')
          ..write('fromId: $fromId, ')
          ..write('ackMessageId: $ackMessageId, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(messageId, kind, fromId, ackMessageId, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeliveryAck &&
          other.messageId == this.messageId &&
          other.kind == this.kind &&
          other.fromId == this.fromId &&
          other.ackMessageId == this.ackMessageId &&
          other.at == this.at);
}

class DeliveryAcksCompanion extends UpdateCompanion<DeliveryAck> {
  final Value<String> messageId;
  final Value<int> kind;
  final Value<String> fromId;
  final Value<String> ackMessageId;
  final Value<int> at;
  final Value<int> rowid;
  const DeliveryAcksCompanion({
    this.messageId = const Value.absent(),
    this.kind = const Value.absent(),
    this.fromId = const Value.absent(),
    this.ackMessageId = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeliveryAcksCompanion.insert({
    required String messageId,
    required int kind,
    required String fromId,
    required String ackMessageId,
    required int at,
    this.rowid = const Value.absent(),
  }) : messageId = Value(messageId),
       kind = Value(kind),
       fromId = Value(fromId),
       ackMessageId = Value(ackMessageId),
       at = Value(at);
  static Insertable<DeliveryAck> custom({
    Expression<String>? messageId,
    Expression<int>? kind,
    Expression<String>? fromId,
    Expression<String>? ackMessageId,
    Expression<int>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (messageId != null) 'message_id': messageId,
      if (kind != null) 'kind': kind,
      if (fromId != null) 'from_id': fromId,
      if (ackMessageId != null) 'ack_message_id': ackMessageId,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeliveryAcksCompanion copyWith({
    Value<String>? messageId,
    Value<int>? kind,
    Value<String>? fromId,
    Value<String>? ackMessageId,
    Value<int>? at,
    Value<int>? rowid,
  }) {
    return DeliveryAcksCompanion(
      messageId: messageId ?? this.messageId,
      kind: kind ?? this.kind,
      fromId: fromId ?? this.fromId,
      ackMessageId: ackMessageId ?? this.ackMessageId,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(kind.value);
    }
    if (fromId.present) {
      map['from_id'] = Variable<String>(fromId.value);
    }
    if (ackMessageId.present) {
      map['ack_message_id'] = Variable<String>(ackMessageId.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeliveryAcksCompanion(')
          ..write('messageId: $messageId, ')
          ..write('kind: $kind, ')
          ..write('fromId: $fromId, ')
          ..write('ackMessageId: $ackMessageId, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmergencyAlertsTable extends EmergencyAlerts
    with TableInfo<$EmergencyAlertsTable, EmergencyAlert> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmergencyAlertsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderNameMeta = const VerificationMeta(
    'senderName',
  );
  @override
  late final GeneratedColumn<String> senderName = GeneratedColumn<String>(
    'sender_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<int> category = GeneratedColumn<int>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _peopleCountMeta = const VerificationMeta(
    'peopleCount',
  );
  @override
  late final GeneratedColumn<int> peopleCount = GeneratedColumn<int>(
    'people_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMetersMeta = const VerificationMeta(
    'accuracyMeters',
  );
  @override
  late final GeneratedColumn<double> accuracyMeters = GeneratedColumn<double>(
    'accuracy_meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationCapturedAtMeta =
      const VerificationMeta('locationCapturedAt');
  @override
  late final GeneratedColumn<int> locationCapturedAt = GeneratedColumn<int>(
    'location_captured_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationSourceMeta = const VerificationMeta(
    'locationSource',
  );
  @override
  late final GeneratedColumn<int> locationSource = GeneratedColumn<int>(
    'location_source',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localExpiryMeta = const VerificationMeta(
    'localExpiry',
  );
  @override
  late final GeneratedColumn<int> localExpiry = GeneratedColumn<int>(
    'local_expiry',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusUpdatedAtMeta = const VerificationMeta(
    'statusUpdatedAt',
  );
  @override
  late final GeneratedColumn<int> statusUpdatedAt = GeneratedColumn<int>(
    'status_updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusNoteMeta = const VerificationMeta(
    'statusNote',
  );
  @override
  late final GeneratedColumn<String> statusNote = GeneratedColumn<String>(
    'status_note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isOwnMeta = const VerificationMeta('isOwn');
  @override
  late final GeneratedColumn<bool> isOwn = GeneratedColumn<bool>(
    'is_own',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_own" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hopCountMeta = const VerificationMeta(
    'hopCount',
  );
  @override
  late final GeneratedColumn<int> hopCount = GeneratedColumn<int>(
    'hop_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<int> receivedAt = GeneratedColumn<int>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    senderId,
    senderName,
    category,
    description,
    peopleCount,
    latitude,
    longitude,
    accuracyMeters,
    locationCapturedAt,
    locationSource,
    createdAt,
    expiresAt,
    localExpiry,
    status,
    statusUpdatedAt,
    statusNote,
    isOwn,
    hopCount,
    receivedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emergency_alerts';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmergencyAlert> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('sender_name')) {
      context.handle(
        _senderNameMeta,
        senderName.isAcceptableOrUnknown(data['sender_name']!, _senderNameMeta),
      );
    } else if (isInserting) {
      context.missing(_senderNameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('people_count')) {
      context.handle(
        _peopleCountMeta,
        peopleCount.isAcceptableOrUnknown(
          data['people_count']!,
          _peopleCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_peopleCountMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('accuracy_meters')) {
      context.handle(
        _accuracyMetersMeta,
        accuracyMeters.isAcceptableOrUnknown(
          data['accuracy_meters']!,
          _accuracyMetersMeta,
        ),
      );
    }
    if (data.containsKey('location_captured_at')) {
      context.handle(
        _locationCapturedAtMeta,
        locationCapturedAt.isAcceptableOrUnknown(
          data['location_captured_at']!,
          _locationCapturedAtMeta,
        ),
      );
    }
    if (data.containsKey('location_source')) {
      context.handle(
        _locationSourceMeta,
        locationSource.isAcceptableOrUnknown(
          data['location_source']!,
          _locationSourceMeta,
        ),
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
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('local_expiry')) {
      context.handle(
        _localExpiryMeta,
        localExpiry.isAcceptableOrUnknown(
          data['local_expiry']!,
          _localExpiryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localExpiryMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('status_updated_at')) {
      context.handle(
        _statusUpdatedAtMeta,
        statusUpdatedAt.isAcceptableOrUnknown(
          data['status_updated_at']!,
          _statusUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statusUpdatedAtMeta);
    }
    if (data.containsKey('status_note')) {
      context.handle(
        _statusNoteMeta,
        statusNote.isAcceptableOrUnknown(data['status_note']!, _statusNoteMeta),
      );
    }
    if (data.containsKey('is_own')) {
      context.handle(
        _isOwnMeta,
        isOwn.isAcceptableOrUnknown(data['is_own']!, _isOwnMeta),
      );
    } else if (isInserting) {
      context.missing(_isOwnMeta);
    }
    if (data.containsKey('hop_count')) {
      context.handle(
        _hopCountMeta,
        hopCount.isAcceptableOrUnknown(data['hop_count']!, _hopCountMeta),
      );
    } else if (isInserting) {
      context.missing(_hopCountMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmergencyAlert map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmergencyAlert(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      )!,
      senderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      peopleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}people_count'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      accuracyMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_meters'],
      ),
      locationCapturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_captured_at'],
      ),
      locationSource: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_source'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
      localExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_expiry'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      statusUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status_updated_at'],
      )!,
      statusNote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_note'],
      )!,
      isOwn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_own'],
      )!,
      hopCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hop_count'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at'],
      )!,
    );
  }

  @override
  $EmergencyAlertsTable createAlias(String alias) {
    return $EmergencyAlertsTable(attachedDatabase, alias);
  }
}

class EmergencyAlert extends DataClass implements Insertable<EmergencyAlert> {
  final String id;
  final String senderId;
  final String senderName;
  final int category;
  final String description;
  final int peopleCount;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final int? locationCapturedAt;
  final int? locationSource;
  final int createdAt;
  final int expiresAt;
  final int localExpiry;

  /// `SosStatus.code`.
  final int status;
  final int statusUpdatedAt;
  final String statusNote;
  final bool isOwn;
  final int hopCount;
  final int receivedAt;
  const EmergencyAlert({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.category,
    required this.description,
    required this.peopleCount,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.locationCapturedAt,
    this.locationSource,
    required this.createdAt,
    required this.expiresAt,
    required this.localExpiry,
    required this.status,
    required this.statusUpdatedAt,
    required this.statusNote,
    required this.isOwn,
    required this.hopCount,
    required this.receivedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sender_id'] = Variable<String>(senderId);
    map['sender_name'] = Variable<String>(senderName);
    map['category'] = Variable<int>(category);
    map['description'] = Variable<String>(description);
    map['people_count'] = Variable<int>(peopleCount);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracyMeters != null) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters);
    }
    if (!nullToAbsent || locationCapturedAt != null) {
      map['location_captured_at'] = Variable<int>(locationCapturedAt);
    }
    if (!nullToAbsent || locationSource != null) {
      map['location_source'] = Variable<int>(locationSource);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['expires_at'] = Variable<int>(expiresAt);
    map['local_expiry'] = Variable<int>(localExpiry);
    map['status'] = Variable<int>(status);
    map['status_updated_at'] = Variable<int>(statusUpdatedAt);
    map['status_note'] = Variable<String>(statusNote);
    map['is_own'] = Variable<bool>(isOwn);
    map['hop_count'] = Variable<int>(hopCount);
    map['received_at'] = Variable<int>(receivedAt);
    return map;
  }

  EmergencyAlertsCompanion toCompanion(bool nullToAbsent) {
    return EmergencyAlertsCompanion(
      id: Value(id),
      senderId: Value(senderId),
      senderName: Value(senderName),
      category: Value(category),
      description: Value(description),
      peopleCount: Value(peopleCount),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      accuracyMeters: accuracyMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyMeters),
      locationCapturedAt: locationCapturedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(locationCapturedAt),
      locationSource: locationSource == null && nullToAbsent
          ? const Value.absent()
          : Value(locationSource),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
      localExpiry: Value(localExpiry),
      status: Value(status),
      statusUpdatedAt: Value(statusUpdatedAt),
      statusNote: Value(statusNote),
      isOwn: Value(isOwn),
      hopCount: Value(hopCount),
      receivedAt: Value(receivedAt),
    );
  }

  factory EmergencyAlert.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmergencyAlert(
      id: serializer.fromJson<String>(json['id']),
      senderId: serializer.fromJson<String>(json['senderId']),
      senderName: serializer.fromJson<String>(json['senderName']),
      category: serializer.fromJson<int>(json['category']),
      description: serializer.fromJson<String>(json['description']),
      peopleCount: serializer.fromJson<int>(json['peopleCount']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracyMeters: serializer.fromJson<double?>(json['accuracyMeters']),
      locationCapturedAt: serializer.fromJson<int?>(json['locationCapturedAt']),
      locationSource: serializer.fromJson<int?>(json['locationSource']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
      localExpiry: serializer.fromJson<int>(json['localExpiry']),
      status: serializer.fromJson<int>(json['status']),
      statusUpdatedAt: serializer.fromJson<int>(json['statusUpdatedAt']),
      statusNote: serializer.fromJson<String>(json['statusNote']),
      isOwn: serializer.fromJson<bool>(json['isOwn']),
      hopCount: serializer.fromJson<int>(json['hopCount']),
      receivedAt: serializer.fromJson<int>(json['receivedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'senderId': serializer.toJson<String>(senderId),
      'senderName': serializer.toJson<String>(senderName),
      'category': serializer.toJson<int>(category),
      'description': serializer.toJson<String>(description),
      'peopleCount': serializer.toJson<int>(peopleCount),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracyMeters': serializer.toJson<double?>(accuracyMeters),
      'locationCapturedAt': serializer.toJson<int?>(locationCapturedAt),
      'locationSource': serializer.toJson<int?>(locationSource),
      'createdAt': serializer.toJson<int>(createdAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
      'localExpiry': serializer.toJson<int>(localExpiry),
      'status': serializer.toJson<int>(status),
      'statusUpdatedAt': serializer.toJson<int>(statusUpdatedAt),
      'statusNote': serializer.toJson<String>(statusNote),
      'isOwn': serializer.toJson<bool>(isOwn),
      'hopCount': serializer.toJson<int>(hopCount),
      'receivedAt': serializer.toJson<int>(receivedAt),
    };
  }

  EmergencyAlert copyWith({
    String? id,
    String? senderId,
    String? senderName,
    int? category,
    String? description,
    int? peopleCount,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> accuracyMeters = const Value.absent(),
    Value<int?> locationCapturedAt = const Value.absent(),
    Value<int?> locationSource = const Value.absent(),
    int? createdAt,
    int? expiresAt,
    int? localExpiry,
    int? status,
    int? statusUpdatedAt,
    String? statusNote,
    bool? isOwn,
    int? hopCount,
    int? receivedAt,
  }) => EmergencyAlert(
    id: id ?? this.id,
    senderId: senderId ?? this.senderId,
    senderName: senderName ?? this.senderName,
    category: category ?? this.category,
    description: description ?? this.description,
    peopleCount: peopleCount ?? this.peopleCount,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    accuracyMeters: accuracyMeters.present
        ? accuracyMeters.value
        : this.accuracyMeters,
    locationCapturedAt: locationCapturedAt.present
        ? locationCapturedAt.value
        : this.locationCapturedAt,
    locationSource: locationSource.present
        ? locationSource.value
        : this.locationSource,
    createdAt: createdAt ?? this.createdAt,
    expiresAt: expiresAt ?? this.expiresAt,
    localExpiry: localExpiry ?? this.localExpiry,
    status: status ?? this.status,
    statusUpdatedAt: statusUpdatedAt ?? this.statusUpdatedAt,
    statusNote: statusNote ?? this.statusNote,
    isOwn: isOwn ?? this.isOwn,
    hopCount: hopCount ?? this.hopCount,
    receivedAt: receivedAt ?? this.receivedAt,
  );
  EmergencyAlert copyWithCompanion(EmergencyAlertsCompanion data) {
    return EmergencyAlert(
      id: data.id.present ? data.id.value : this.id,
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      senderName: data.senderName.present
          ? data.senderName.value
          : this.senderName,
      category: data.category.present ? data.category.value : this.category,
      description: data.description.present
          ? data.description.value
          : this.description,
      peopleCount: data.peopleCount.present
          ? data.peopleCount.value
          : this.peopleCount,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyMeters: data.accuracyMeters.present
          ? data.accuracyMeters.value
          : this.accuracyMeters,
      locationCapturedAt: data.locationCapturedAt.present
          ? data.locationCapturedAt.value
          : this.locationCapturedAt,
      locationSource: data.locationSource.present
          ? data.locationSource.value
          : this.locationSource,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      localExpiry: data.localExpiry.present
          ? data.localExpiry.value
          : this.localExpiry,
      status: data.status.present ? data.status.value : this.status,
      statusUpdatedAt: data.statusUpdatedAt.present
          ? data.statusUpdatedAt.value
          : this.statusUpdatedAt,
      statusNote: data.statusNote.present
          ? data.statusNote.value
          : this.statusNote,
      isOwn: data.isOwn.present ? data.isOwn.value : this.isOwn,
      hopCount: data.hopCount.present ? data.hopCount.value : this.hopCount,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmergencyAlert(')
          ..write('id: $id, ')
          ..write('senderId: $senderId, ')
          ..write('senderName: $senderName, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('peopleCount: $peopleCount, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('locationCapturedAt: $locationCapturedAt, ')
          ..write('locationSource: $locationSource, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('localExpiry: $localExpiry, ')
          ..write('status: $status, ')
          ..write('statusUpdatedAt: $statusUpdatedAt, ')
          ..write('statusNote: $statusNote, ')
          ..write('isOwn: $isOwn, ')
          ..write('hopCount: $hopCount, ')
          ..write('receivedAt: $receivedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    senderId,
    senderName,
    category,
    description,
    peopleCount,
    latitude,
    longitude,
    accuracyMeters,
    locationCapturedAt,
    locationSource,
    createdAt,
    expiresAt,
    localExpiry,
    status,
    statusUpdatedAt,
    statusNote,
    isOwn,
    hopCount,
    receivedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmergencyAlert &&
          other.id == this.id &&
          other.senderId == this.senderId &&
          other.senderName == this.senderName &&
          other.category == this.category &&
          other.description == this.description &&
          other.peopleCount == this.peopleCount &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyMeters == this.accuracyMeters &&
          other.locationCapturedAt == this.locationCapturedAt &&
          other.locationSource == this.locationSource &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.localExpiry == this.localExpiry &&
          other.status == this.status &&
          other.statusUpdatedAt == this.statusUpdatedAt &&
          other.statusNote == this.statusNote &&
          other.isOwn == this.isOwn &&
          other.hopCount == this.hopCount &&
          other.receivedAt == this.receivedAt);
}

class EmergencyAlertsCompanion extends UpdateCompanion<EmergencyAlert> {
  final Value<String> id;
  final Value<String> senderId;
  final Value<String> senderName;
  final Value<int> category;
  final Value<String> description;
  final Value<int> peopleCount;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracyMeters;
  final Value<int?> locationCapturedAt;
  final Value<int?> locationSource;
  final Value<int> createdAt;
  final Value<int> expiresAt;
  final Value<int> localExpiry;
  final Value<int> status;
  final Value<int> statusUpdatedAt;
  final Value<String> statusNote;
  final Value<bool> isOwn;
  final Value<int> hopCount;
  final Value<int> receivedAt;
  final Value<int> rowid;
  const EmergencyAlertsCompanion({
    this.id = const Value.absent(),
    this.senderId = const Value.absent(),
    this.senderName = const Value.absent(),
    this.category = const Value.absent(),
    this.description = const Value.absent(),
    this.peopleCount = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.locationCapturedAt = const Value.absent(),
    this.locationSource = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.localExpiry = const Value.absent(),
    this.status = const Value.absent(),
    this.statusUpdatedAt = const Value.absent(),
    this.statusNote = const Value.absent(),
    this.isOwn = const Value.absent(),
    this.hopCount = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmergencyAlertsCompanion.insert({
    required String id,
    required String senderId,
    required String senderName,
    required int category,
    required String description,
    required int peopleCount,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.locationCapturedAt = const Value.absent(),
    this.locationSource = const Value.absent(),
    required int createdAt,
    required int expiresAt,
    required int localExpiry,
    required int status,
    required int statusUpdatedAt,
    this.statusNote = const Value.absent(),
    required bool isOwn,
    required int hopCount,
    required int receivedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       senderId = Value(senderId),
       senderName = Value(senderName),
       category = Value(category),
       description = Value(description),
       peopleCount = Value(peopleCount),
       createdAt = Value(createdAt),
       expiresAt = Value(expiresAt),
       localExpiry = Value(localExpiry),
       status = Value(status),
       statusUpdatedAt = Value(statusUpdatedAt),
       isOwn = Value(isOwn),
       hopCount = Value(hopCount),
       receivedAt = Value(receivedAt);
  static Insertable<EmergencyAlert> custom({
    Expression<String>? id,
    Expression<String>? senderId,
    Expression<String>? senderName,
    Expression<int>? category,
    Expression<String>? description,
    Expression<int>? peopleCount,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyMeters,
    Expression<int>? locationCapturedAt,
    Expression<int>? locationSource,
    Expression<int>? createdAt,
    Expression<int>? expiresAt,
    Expression<int>? localExpiry,
    Expression<int>? status,
    Expression<int>? statusUpdatedAt,
    Expression<String>? statusNote,
    Expression<bool>? isOwn,
    Expression<int>? hopCount,
    Expression<int>? receivedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (senderId != null) 'sender_id': senderId,
      if (senderName != null) 'sender_name': senderName,
      if (category != null) 'category': category,
      if (description != null) 'description': description,
      if (peopleCount != null) 'people_count': peopleCount,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracy_meters': accuracyMeters,
      if (locationCapturedAt != null)
        'location_captured_at': locationCapturedAt,
      if (locationSource != null) 'location_source': locationSource,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (localExpiry != null) 'local_expiry': localExpiry,
      if (status != null) 'status': status,
      if (statusUpdatedAt != null) 'status_updated_at': statusUpdatedAt,
      if (statusNote != null) 'status_note': statusNote,
      if (isOwn != null) 'is_own': isOwn,
      if (hopCount != null) 'hop_count': hopCount,
      if (receivedAt != null) 'received_at': receivedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmergencyAlertsCompanion copyWith({
    Value<String>? id,
    Value<String>? senderId,
    Value<String>? senderName,
    Value<int>? category,
    Value<String>? description,
    Value<int>? peopleCount,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? accuracyMeters,
    Value<int?>? locationCapturedAt,
    Value<int?>? locationSource,
    Value<int>? createdAt,
    Value<int>? expiresAt,
    Value<int>? localExpiry,
    Value<int>? status,
    Value<int>? statusUpdatedAt,
    Value<String>? statusNote,
    Value<bool>? isOwn,
    Value<int>? hopCount,
    Value<int>? receivedAt,
    Value<int>? rowid,
  }) {
    return EmergencyAlertsCompanion(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      category: category ?? this.category,
      description: description ?? this.description,
      peopleCount: peopleCount ?? this.peopleCount,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      locationCapturedAt: locationCapturedAt ?? this.locationCapturedAt,
      locationSource: locationSource ?? this.locationSource,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      localExpiry: localExpiry ?? this.localExpiry,
      status: status ?? this.status,
      statusUpdatedAt: statusUpdatedAt ?? this.statusUpdatedAt,
      statusNote: statusNote ?? this.statusNote,
      isOwn: isOwn ?? this.isOwn,
      hopCount: hopCount ?? this.hopCount,
      receivedAt: receivedAt ?? this.receivedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (senderName.present) {
      map['sender_name'] = Variable<String>(senderName.value);
    }
    if (category.present) {
      map['category'] = Variable<int>(category.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (peopleCount.present) {
      map['people_count'] = Variable<int>(peopleCount.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyMeters.present) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters.value);
    }
    if (locationCapturedAt.present) {
      map['location_captured_at'] = Variable<int>(locationCapturedAt.value);
    }
    if (locationSource.present) {
      map['location_source'] = Variable<int>(locationSource.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (localExpiry.present) {
      map['local_expiry'] = Variable<int>(localExpiry.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (statusUpdatedAt.present) {
      map['status_updated_at'] = Variable<int>(statusUpdatedAt.value);
    }
    if (statusNote.present) {
      map['status_note'] = Variable<String>(statusNote.value);
    }
    if (isOwn.present) {
      map['is_own'] = Variable<bool>(isOwn.value);
    }
    if (hopCount.present) {
      map['hop_count'] = Variable<int>(hopCount.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<int>(receivedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmergencyAlertsCompanion(')
          ..write('id: $id, ')
          ..write('senderId: $senderId, ')
          ..write('senderName: $senderName, ')
          ..write('category: $category, ')
          ..write('description: $description, ')
          ..write('peopleCount: $peopleCount, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('locationCapturedAt: $locationCapturedAt, ')
          ..write('locationSource: $locationSource, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('localExpiry: $localExpiry, ')
          ..write('status: $status, ')
          ..write('statusUpdatedAt: $statusUpdatedAt, ')
          ..write('statusNote: $statusNote, ')
          ..write('isOwn: $isOwn, ')
          ..write('hopCount: $hopCount, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmergencyResponsesTable extends EmergencyResponses
    with TableInfo<$EmergencyResponsesTable, EmergencyResponse> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmergencyResponsesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emergencyIdMeta = const VerificationMeta(
    'emergencyId',
  );
  @override
  late final GeneratedColumn<String> emergencyId = GeneratedColumn<String>(
    'emergency_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responderIdMeta = const VerificationMeta(
    'responderId',
  );
  @override
  late final GeneratedColumn<String> responderId = GeneratedColumn<String>(
    'responder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    emergencyId,
    responderId,
    status,
    note,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emergency_responses';
  @override
  VerificationContext validateIntegrity(
    Insertable<EmergencyResponse> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('emergency_id')) {
      context.handle(
        _emergencyIdMeta,
        emergencyId.isAcceptableOrUnknown(
          data['emergency_id']!,
          _emergencyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emergencyIdMeta);
    }
    if (data.containsKey('responder_id')) {
      context.handle(
        _responderIdMeta,
        responderId.isAcceptableOrUnknown(
          data['responder_id']!,
          _responderIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_responderIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EmergencyResponse map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EmergencyResponse(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      emergencyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emergency_id'],
      )!,
      responderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}responder_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $EmergencyResponsesTable createAlias(String alias) {
    return $EmergencyResponsesTable(attachedDatabase, alias);
  }
}

class EmergencyResponse extends DataClass
    implements Insertable<EmergencyResponse> {
  final String id;
  final String emergencyId;
  final String responderId;
  final int status;
  final String note;
  final int at;
  const EmergencyResponse({
    required this.id,
    required this.emergencyId,
    required this.responderId,
    required this.status,
    required this.note,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['emergency_id'] = Variable<String>(emergencyId);
    map['responder_id'] = Variable<String>(responderId);
    map['status'] = Variable<int>(status);
    map['note'] = Variable<String>(note);
    map['at'] = Variable<int>(at);
    return map;
  }

  EmergencyResponsesCompanion toCompanion(bool nullToAbsent) {
    return EmergencyResponsesCompanion(
      id: Value(id),
      emergencyId: Value(emergencyId),
      responderId: Value(responderId),
      status: Value(status),
      note: Value(note),
      at: Value(at),
    );
  }

  factory EmergencyResponse.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EmergencyResponse(
      id: serializer.fromJson<String>(json['id']),
      emergencyId: serializer.fromJson<String>(json['emergencyId']),
      responderId: serializer.fromJson<String>(json['responderId']),
      status: serializer.fromJson<int>(json['status']),
      note: serializer.fromJson<String>(json['note']),
      at: serializer.fromJson<int>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'emergencyId': serializer.toJson<String>(emergencyId),
      'responderId': serializer.toJson<String>(responderId),
      'status': serializer.toJson<int>(status),
      'note': serializer.toJson<String>(note),
      'at': serializer.toJson<int>(at),
    };
  }

  EmergencyResponse copyWith({
    String? id,
    String? emergencyId,
    String? responderId,
    int? status,
    String? note,
    int? at,
  }) => EmergencyResponse(
    id: id ?? this.id,
    emergencyId: emergencyId ?? this.emergencyId,
    responderId: responderId ?? this.responderId,
    status: status ?? this.status,
    note: note ?? this.note,
    at: at ?? this.at,
  );
  EmergencyResponse copyWithCompanion(EmergencyResponsesCompanion data) {
    return EmergencyResponse(
      id: data.id.present ? data.id.value : this.id,
      emergencyId: data.emergencyId.present
          ? data.emergencyId.value
          : this.emergencyId,
      responderId: data.responderId.present
          ? data.responderId.value
          : this.responderId,
      status: data.status.present ? data.status.value : this.status,
      note: data.note.present ? data.note.value : this.note,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EmergencyResponse(')
          ..write('id: $id, ')
          ..write('emergencyId: $emergencyId, ')
          ..write('responderId: $responderId, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, emergencyId, responderId, status, note, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmergencyResponse &&
          other.id == this.id &&
          other.emergencyId == this.emergencyId &&
          other.responderId == this.responderId &&
          other.status == this.status &&
          other.note == this.note &&
          other.at == this.at);
}

class EmergencyResponsesCompanion extends UpdateCompanion<EmergencyResponse> {
  final Value<String> id;
  final Value<String> emergencyId;
  final Value<String> responderId;
  final Value<int> status;
  final Value<String> note;
  final Value<int> at;
  final Value<int> rowid;
  const EmergencyResponsesCompanion({
    this.id = const Value.absent(),
    this.emergencyId = const Value.absent(),
    this.responderId = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmergencyResponsesCompanion.insert({
    required String id,
    required String emergencyId,
    required String responderId,
    required int status,
    required String note,
    required int at,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       emergencyId = Value(emergencyId),
       responderId = Value(responderId),
       status = Value(status),
       note = Value(note),
       at = Value(at);
  static Insertable<EmergencyResponse> custom({
    Expression<String>? id,
    Expression<String>? emergencyId,
    Expression<String>? responderId,
    Expression<int>? status,
    Expression<String>? note,
    Expression<int>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (emergencyId != null) 'emergency_id': emergencyId,
      if (responderId != null) 'responder_id': responderId,
      if (status != null) 'status': status,
      if (note != null) 'note': note,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmergencyResponsesCompanion copyWith({
    Value<String>? id,
    Value<String>? emergencyId,
    Value<String>? responderId,
    Value<int>? status,
    Value<String>? note,
    Value<int>? at,
    Value<int>? rowid,
  }) {
    return EmergencyResponsesCompanion(
      id: id ?? this.id,
      emergencyId: emergencyId ?? this.emergencyId,
      responderId: responderId ?? this.responderId,
      status: status ?? this.status,
      note: note ?? this.note,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (emergencyId.present) {
      map['emergency_id'] = Variable<String>(emergencyId.value);
    }
    if (responderId.present) {
      map['responder_id'] = Variable<String>(responderId.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmergencyResponsesCompanion(')
          ..write('id: $id, ')
          ..write('emergencyId: $emergencyId, ')
          ..write('responderId: $responderId, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SafetyStatusesTable extends SafetyStatuses
    with TableInfo<$SafetyStatusesTable, SafetyStatusRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SafetyStatusesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _senderIdMeta = const VerificationMeta(
    'senderId',
  );
  @override
  late final GeneratedColumn<String> senderId = GeneratedColumn<String>(
    'sender_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageIdMeta = const VerificationMeta(
    'messageId',
  );
  @override
  late final GeneratedColumn<String> messageId = GeneratedColumn<String>(
    'message_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderNameMeta = const VerificationMeta(
    'senderName',
  );
  @override
  late final GeneratedColumn<String> senderName = GeneratedColumn<String>(
    'sender_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accuracyMetersMeta = const VerificationMeta(
    'accuracyMeters',
  );
  @override
  late final GeneratedColumn<double> accuracyMeters = GeneratedColumn<double>(
    'accuracy_meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationCapturedAtMeta =
      const VerificationMeta('locationCapturedAt');
  @override
  late final GeneratedColumn<int> locationCapturedAt = GeneratedColumn<int>(
    'location_captured_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localExpiryMeta = const VerificationMeta(
    'localExpiry',
  );
  @override
  late final GeneratedColumn<int> localExpiry = GeneratedColumn<int>(
    'local_expiry',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receivedAtMeta = const VerificationMeta(
    'receivedAt',
  );
  @override
  late final GeneratedColumn<int> receivedAt = GeneratedColumn<int>(
    'received_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isOwnMeta = const VerificationMeta('isOwn');
  @override
  late final GeneratedColumn<bool> isOwn = GeneratedColumn<bool>(
    'is_own',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_own" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hopCountMeta = const VerificationMeta(
    'hopCount',
  );
  @override
  late final GeneratedColumn<int> hopCount = GeneratedColumn<int>(
    'hop_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    senderId,
    messageId,
    senderName,
    status,
    note,
    latitude,
    longitude,
    accuracyMeters,
    locationCapturedAt,
    createdAt,
    expiresAt,
    localExpiry,
    receivedAt,
    isOwn,
    hopCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'safety_statuses';
  @override
  VerificationContext validateIntegrity(
    Insertable<SafetyStatusRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sender_id')) {
      context.handle(
        _senderIdMeta,
        senderId.isAcceptableOrUnknown(data['sender_id']!, _senderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_senderIdMeta);
    }
    if (data.containsKey('message_id')) {
      context.handle(
        _messageIdMeta,
        messageId.isAcceptableOrUnknown(data['message_id']!, _messageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_messageIdMeta);
    }
    if (data.containsKey('sender_name')) {
      context.handle(
        _senderNameMeta,
        senderName.isAcceptableOrUnknown(data['sender_name']!, _senderNameMeta),
      );
    } else if (isInserting) {
      context.missing(_senderNameMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('accuracy_meters')) {
      context.handle(
        _accuracyMetersMeta,
        accuracyMeters.isAcceptableOrUnknown(
          data['accuracy_meters']!,
          _accuracyMetersMeta,
        ),
      );
    }
    if (data.containsKey('location_captured_at')) {
      context.handle(
        _locationCapturedAtMeta,
        locationCapturedAt.isAcceptableOrUnknown(
          data['location_captured_at']!,
          _locationCapturedAtMeta,
        ),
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
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('local_expiry')) {
      context.handle(
        _localExpiryMeta,
        localExpiry.isAcceptableOrUnknown(
          data['local_expiry']!,
          _localExpiryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localExpiryMeta);
    }
    if (data.containsKey('received_at')) {
      context.handle(
        _receivedAtMeta,
        receivedAt.isAcceptableOrUnknown(data['received_at']!, _receivedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedAtMeta);
    }
    if (data.containsKey('is_own')) {
      context.handle(
        _isOwnMeta,
        isOwn.isAcceptableOrUnknown(data['is_own']!, _isOwnMeta),
      );
    } else if (isInserting) {
      context.missing(_isOwnMeta);
    }
    if (data.containsKey('hop_count')) {
      context.handle(
        _hopCountMeta,
        hopCount.isAcceptableOrUnknown(data['hop_count']!, _hopCountMeta),
      );
    } else if (isInserting) {
      context.missing(_hopCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {senderId};
  @override
  SafetyStatusRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SafetyStatusRow(
      senderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_id'],
      )!,
      messageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message_id'],
      )!,
      senderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender_name'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      accuracyMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accuracy_meters'],
      ),
      locationCapturedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}location_captured_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expires_at'],
      )!,
      localExpiry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_expiry'],
      )!,
      receivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}received_at'],
      )!,
      isOwn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_own'],
      )!,
      hopCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hop_count'],
      )!,
    );
  }

  @override
  $SafetyStatusesTable createAlias(String alias) {
    return $SafetyStatusesTable(attachedDatabase, alias);
  }
}

class SafetyStatusRow extends DataClass implements Insertable<SafetyStatusRow> {
  final String senderId;
  final String messageId;
  final String senderName;
  final int status;
  final String note;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;
  final int? locationCapturedAt;
  final int createdAt;
  final int expiresAt;
  final int localExpiry;
  final int receivedAt;
  final bool isOwn;
  final int hopCount;
  const SafetyStatusRow({
    required this.senderId,
    required this.messageId,
    required this.senderName,
    required this.status,
    required this.note,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.locationCapturedAt,
    required this.createdAt,
    required this.expiresAt,
    required this.localExpiry,
    required this.receivedAt,
    required this.isOwn,
    required this.hopCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sender_id'] = Variable<String>(senderId);
    map['message_id'] = Variable<String>(messageId);
    map['sender_name'] = Variable<String>(senderName);
    map['status'] = Variable<int>(status);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || accuracyMeters != null) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters);
    }
    if (!nullToAbsent || locationCapturedAt != null) {
      map['location_captured_at'] = Variable<int>(locationCapturedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['expires_at'] = Variable<int>(expiresAt);
    map['local_expiry'] = Variable<int>(localExpiry);
    map['received_at'] = Variable<int>(receivedAt);
    map['is_own'] = Variable<bool>(isOwn);
    map['hop_count'] = Variable<int>(hopCount);
    return map;
  }

  SafetyStatusesCompanion toCompanion(bool nullToAbsent) {
    return SafetyStatusesCompanion(
      senderId: Value(senderId),
      messageId: Value(messageId),
      senderName: Value(senderName),
      status: Value(status),
      note: Value(note),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      accuracyMeters: accuracyMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(accuracyMeters),
      locationCapturedAt: locationCapturedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(locationCapturedAt),
      createdAt: Value(createdAt),
      expiresAt: Value(expiresAt),
      localExpiry: Value(localExpiry),
      receivedAt: Value(receivedAt),
      isOwn: Value(isOwn),
      hopCount: Value(hopCount),
    );
  }

  factory SafetyStatusRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SafetyStatusRow(
      senderId: serializer.fromJson<String>(json['senderId']),
      messageId: serializer.fromJson<String>(json['messageId']),
      senderName: serializer.fromJson<String>(json['senderName']),
      status: serializer.fromJson<int>(json['status']),
      note: serializer.fromJson<String>(json['note']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      accuracyMeters: serializer.fromJson<double?>(json['accuracyMeters']),
      locationCapturedAt: serializer.fromJson<int?>(json['locationCapturedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      expiresAt: serializer.fromJson<int>(json['expiresAt']),
      localExpiry: serializer.fromJson<int>(json['localExpiry']),
      receivedAt: serializer.fromJson<int>(json['receivedAt']),
      isOwn: serializer.fromJson<bool>(json['isOwn']),
      hopCount: serializer.fromJson<int>(json['hopCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'senderId': serializer.toJson<String>(senderId),
      'messageId': serializer.toJson<String>(messageId),
      'senderName': serializer.toJson<String>(senderName),
      'status': serializer.toJson<int>(status),
      'note': serializer.toJson<String>(note),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'accuracyMeters': serializer.toJson<double?>(accuracyMeters),
      'locationCapturedAt': serializer.toJson<int?>(locationCapturedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'expiresAt': serializer.toJson<int>(expiresAt),
      'localExpiry': serializer.toJson<int>(localExpiry),
      'receivedAt': serializer.toJson<int>(receivedAt),
      'isOwn': serializer.toJson<bool>(isOwn),
      'hopCount': serializer.toJson<int>(hopCount),
    };
  }

  SafetyStatusRow copyWith({
    String? senderId,
    String? messageId,
    String? senderName,
    int? status,
    String? note,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<double?> accuracyMeters = const Value.absent(),
    Value<int?> locationCapturedAt = const Value.absent(),
    int? createdAt,
    int? expiresAt,
    int? localExpiry,
    int? receivedAt,
    bool? isOwn,
    int? hopCount,
  }) => SafetyStatusRow(
    senderId: senderId ?? this.senderId,
    messageId: messageId ?? this.messageId,
    senderName: senderName ?? this.senderName,
    status: status ?? this.status,
    note: note ?? this.note,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    accuracyMeters: accuracyMeters.present
        ? accuracyMeters.value
        : this.accuracyMeters,
    locationCapturedAt: locationCapturedAt.present
        ? locationCapturedAt.value
        : this.locationCapturedAt,
    createdAt: createdAt ?? this.createdAt,
    expiresAt: expiresAt ?? this.expiresAt,
    localExpiry: localExpiry ?? this.localExpiry,
    receivedAt: receivedAt ?? this.receivedAt,
    isOwn: isOwn ?? this.isOwn,
    hopCount: hopCount ?? this.hopCount,
  );
  SafetyStatusRow copyWithCompanion(SafetyStatusesCompanion data) {
    return SafetyStatusRow(
      senderId: data.senderId.present ? data.senderId.value : this.senderId,
      messageId: data.messageId.present ? data.messageId.value : this.messageId,
      senderName: data.senderName.present
          ? data.senderName.value
          : this.senderName,
      status: data.status.present ? data.status.value : this.status,
      note: data.note.present ? data.note.value : this.note,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      accuracyMeters: data.accuracyMeters.present
          ? data.accuracyMeters.value
          : this.accuracyMeters,
      locationCapturedAt: data.locationCapturedAt.present
          ? data.locationCapturedAt.value
          : this.locationCapturedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      localExpiry: data.localExpiry.present
          ? data.localExpiry.value
          : this.localExpiry,
      receivedAt: data.receivedAt.present
          ? data.receivedAt.value
          : this.receivedAt,
      isOwn: data.isOwn.present ? data.isOwn.value : this.isOwn,
      hopCount: data.hopCount.present ? data.hopCount.value : this.hopCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SafetyStatusRow(')
          ..write('senderId: $senderId, ')
          ..write('messageId: $messageId, ')
          ..write('senderName: $senderName, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('locationCapturedAt: $locationCapturedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('localExpiry: $localExpiry, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('isOwn: $isOwn, ')
          ..write('hopCount: $hopCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    senderId,
    messageId,
    senderName,
    status,
    note,
    latitude,
    longitude,
    accuracyMeters,
    locationCapturedAt,
    createdAt,
    expiresAt,
    localExpiry,
    receivedAt,
    isOwn,
    hopCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SafetyStatusRow &&
          other.senderId == this.senderId &&
          other.messageId == this.messageId &&
          other.senderName == this.senderName &&
          other.status == this.status &&
          other.note == this.note &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.accuracyMeters == this.accuracyMeters &&
          other.locationCapturedAt == this.locationCapturedAt &&
          other.createdAt == this.createdAt &&
          other.expiresAt == this.expiresAt &&
          other.localExpiry == this.localExpiry &&
          other.receivedAt == this.receivedAt &&
          other.isOwn == this.isOwn &&
          other.hopCount == this.hopCount);
}

class SafetyStatusesCompanion extends UpdateCompanion<SafetyStatusRow> {
  final Value<String> senderId;
  final Value<String> messageId;
  final Value<String> senderName;
  final Value<int> status;
  final Value<String> note;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<double?> accuracyMeters;
  final Value<int?> locationCapturedAt;
  final Value<int> createdAt;
  final Value<int> expiresAt;
  final Value<int> localExpiry;
  final Value<int> receivedAt;
  final Value<bool> isOwn;
  final Value<int> hopCount;
  final Value<int> rowid;
  const SafetyStatusesCompanion({
    this.senderId = const Value.absent(),
    this.messageId = const Value.absent(),
    this.senderName = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.locationCapturedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.localExpiry = const Value.absent(),
    this.receivedAt = const Value.absent(),
    this.isOwn = const Value.absent(),
    this.hopCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SafetyStatusesCompanion.insert({
    required String senderId,
    required String messageId,
    required String senderName,
    required int status,
    required String note,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.accuracyMeters = const Value.absent(),
    this.locationCapturedAt = const Value.absent(),
    required int createdAt,
    required int expiresAt,
    required int localExpiry,
    required int receivedAt,
    required bool isOwn,
    required int hopCount,
    this.rowid = const Value.absent(),
  }) : senderId = Value(senderId),
       messageId = Value(messageId),
       senderName = Value(senderName),
       status = Value(status),
       note = Value(note),
       createdAt = Value(createdAt),
       expiresAt = Value(expiresAt),
       localExpiry = Value(localExpiry),
       receivedAt = Value(receivedAt),
       isOwn = Value(isOwn),
       hopCount = Value(hopCount);
  static Insertable<SafetyStatusRow> custom({
    Expression<String>? senderId,
    Expression<String>? messageId,
    Expression<String>? senderName,
    Expression<int>? status,
    Expression<String>? note,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? accuracyMeters,
    Expression<int>? locationCapturedAt,
    Expression<int>? createdAt,
    Expression<int>? expiresAt,
    Expression<int>? localExpiry,
    Expression<int>? receivedAt,
    Expression<bool>? isOwn,
    Expression<int>? hopCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (senderId != null) 'sender_id': senderId,
      if (messageId != null) 'message_id': messageId,
      if (senderName != null) 'sender_name': senderName,
      if (status != null) 'status': status,
      if (note != null) 'note': note,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (accuracyMeters != null) 'accuracy_meters': accuracyMeters,
      if (locationCapturedAt != null)
        'location_captured_at': locationCapturedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (localExpiry != null) 'local_expiry': localExpiry,
      if (receivedAt != null) 'received_at': receivedAt,
      if (isOwn != null) 'is_own': isOwn,
      if (hopCount != null) 'hop_count': hopCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SafetyStatusesCompanion copyWith({
    Value<String>? senderId,
    Value<String>? messageId,
    Value<String>? senderName,
    Value<int>? status,
    Value<String>? note,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<double?>? accuracyMeters,
    Value<int?>? locationCapturedAt,
    Value<int>? createdAt,
    Value<int>? expiresAt,
    Value<int>? localExpiry,
    Value<int>? receivedAt,
    Value<bool>? isOwn,
    Value<int>? hopCount,
    Value<int>? rowid,
  }) {
    return SafetyStatusesCompanion(
      senderId: senderId ?? this.senderId,
      messageId: messageId ?? this.messageId,
      senderName: senderName ?? this.senderName,
      status: status ?? this.status,
      note: note ?? this.note,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      locationCapturedAt: locationCapturedAt ?? this.locationCapturedAt,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      localExpiry: localExpiry ?? this.localExpiry,
      receivedAt: receivedAt ?? this.receivedAt,
      isOwn: isOwn ?? this.isOwn,
      hopCount: hopCount ?? this.hopCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (senderId.present) {
      map['sender_id'] = Variable<String>(senderId.value);
    }
    if (messageId.present) {
      map['message_id'] = Variable<String>(messageId.value);
    }
    if (senderName.present) {
      map['sender_name'] = Variable<String>(senderName.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (accuracyMeters.present) {
      map['accuracy_meters'] = Variable<double>(accuracyMeters.value);
    }
    if (locationCapturedAt.present) {
      map['location_captured_at'] = Variable<int>(locationCapturedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (localExpiry.present) {
      map['local_expiry'] = Variable<int>(localExpiry.value);
    }
    if (receivedAt.present) {
      map['received_at'] = Variable<int>(receivedAt.value);
    }
    if (isOwn.present) {
      map['is_own'] = Variable<bool>(isOwn.value);
    }
    if (hopCount.present) {
      map['hop_count'] = Variable<int>(hopCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SafetyStatusesCompanion(')
          ..write('senderId: $senderId, ')
          ..write('messageId: $messageId, ')
          ..write('senderName: $senderName, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('accuracyMeters: $accuracyMeters, ')
          ..write('locationCapturedAt: $locationCapturedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('localExpiry: $localExpiry, ')
          ..write('receivedAt: $receivedAt, ')
          ..write('isOwn: $isOwn, ')
          ..write('hopCount: $hopCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NetworkEventsTable extends NetworkEvents
    with TableInfo<$NetworkEventsTable, NetworkEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NetworkEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _peerIdMeta = const VerificationMeta('peerId');
  @override
  late final GeneratedColumn<String> peerId = GeneratedColumn<String>(
    'peer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, at, kind, peerId, detail];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'network_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<NetworkEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('peer_id')) {
      context.handle(
        _peerIdMeta,
        peerId.isAcceptableOrUnknown(data['peer_id']!, _peerIdMeta),
      );
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NetworkEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NetworkEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      peerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}peer_id'],
      ),
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      )!,
    );
  }

  @override
  $NetworkEventsTable createAlias(String alias) {
    return $NetworkEventsTable(attachedDatabase, alias);
  }
}

class NetworkEvent extends DataClass implements Insertable<NetworkEvent> {
  final int id;
  final int at;
  final String kind;
  final String? peerId;
  final String detail;
  const NetworkEvent({
    required this.id,
    required this.at,
    required this.kind,
    this.peerId,
    required this.detail,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<int>(at);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || peerId != null) {
      map['peer_id'] = Variable<String>(peerId);
    }
    map['detail'] = Variable<String>(detail);
    return map;
  }

  NetworkEventsCompanion toCompanion(bool nullToAbsent) {
    return NetworkEventsCompanion(
      id: Value(id),
      at: Value(at),
      kind: Value(kind),
      peerId: peerId == null && nullToAbsent
          ? const Value.absent()
          : Value(peerId),
      detail: Value(detail),
    );
  }

  factory NetworkEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NetworkEvent(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<int>(json['at']),
      kind: serializer.fromJson<String>(json['kind']),
      peerId: serializer.fromJson<String?>(json['peerId']),
      detail: serializer.fromJson<String>(json['detail']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<int>(at),
      'kind': serializer.toJson<String>(kind),
      'peerId': serializer.toJson<String?>(peerId),
      'detail': serializer.toJson<String>(detail),
    };
  }

  NetworkEvent copyWith({
    int? id,
    int? at,
    String? kind,
    Value<String?> peerId = const Value.absent(),
    String? detail,
  }) => NetworkEvent(
    id: id ?? this.id,
    at: at ?? this.at,
    kind: kind ?? this.kind,
    peerId: peerId.present ? peerId.value : this.peerId,
    detail: detail ?? this.detail,
  );
  NetworkEvent copyWithCompanion(NetworkEventsCompanion data) {
    return NetworkEvent(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      kind: data.kind.present ? data.kind.value : this.kind,
      peerId: data.peerId.present ? data.peerId.value : this.peerId,
      detail: data.detail.present ? data.detail.value : this.detail,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NetworkEvent(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('kind: $kind, ')
          ..write('peerId: $peerId, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, at, kind, peerId, detail);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NetworkEvent &&
          other.id == this.id &&
          other.at == this.at &&
          other.kind == this.kind &&
          other.peerId == this.peerId &&
          other.detail == this.detail);
}

class NetworkEventsCompanion extends UpdateCompanion<NetworkEvent> {
  final Value<int> id;
  final Value<int> at;
  final Value<String> kind;
  final Value<String?> peerId;
  final Value<String> detail;
  const NetworkEventsCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.kind = const Value.absent(),
    this.peerId = const Value.absent(),
    this.detail = const Value.absent(),
  });
  NetworkEventsCompanion.insert({
    this.id = const Value.absent(),
    required int at,
    required String kind,
    this.peerId = const Value.absent(),
    this.detail = const Value.absent(),
  }) : at = Value(at),
       kind = Value(kind);
  static Insertable<NetworkEvent> custom({
    Expression<int>? id,
    Expression<int>? at,
    Expression<String>? kind,
    Expression<String>? peerId,
    Expression<String>? detail,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (kind != null) 'kind': kind,
      if (peerId != null) 'peer_id': peerId,
      if (detail != null) 'detail': detail,
    });
  }

  NetworkEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? at,
    Value<String>? kind,
    Value<String?>? peerId,
    Value<String>? detail,
  }) {
    return NetworkEventsCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      kind: kind ?? this.kind,
      peerId: peerId ?? this.peerId,
      detail: detail ?? this.detail,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (peerId.present) {
      map['peer_id'] = Variable<String>(peerId.value);
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NetworkEventsCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('kind: $kind, ')
          ..write('peerId: $peerId, ')
          ..write('detail: $detail')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $IdentityMetaTable identityMeta = $IdentityMetaTable(this);
  late final $ContactsTable contacts = $ContactsTable(this);
  late final $PeersTable peers = $PeersTable(this);
  late final $ConversationsTable conversations = $ConversationsTable(this);
  late final $ChatMessagesTable chatMessages = $ChatMessagesTable(this);
  late final $MessageInventoryTable messageInventory = $MessageInventoryTable(
    this,
  );
  late final $ForwardingHistoryTable forwardingHistory =
      $ForwardingHistoryTable(this);
  late final $DeliveryAcksTable deliveryAcks = $DeliveryAcksTable(this);
  late final $EmergencyAlertsTable emergencyAlerts = $EmergencyAlertsTable(
    this,
  );
  late final $EmergencyResponsesTable emergencyResponses =
      $EmergencyResponsesTable(this);
  late final $SafetyStatusesTable safetyStatuses = $SafetyStatusesTable(this);
  late final $NetworkEventsTable networkEvents = $NetworkEventsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final Index peersLastSeen = Index(
    'peers_last_seen',
    'CREATE INDEX peers_last_seen ON peers (last_seen)',
  );
  late final Index messagesConversation = Index(
    'messages_conversation',
    'CREATE INDEX messages_conversation ON messages (conversation_id, created_at)',
  );
  late final Index messagesState = Index(
    'messages_state',
    'CREATE INDEX messages_state ON messages (state)',
  );
  late final Index inventoryRelay = Index(
    'inventory_relay',
    'CREATE INDEX inventory_relay ON message_inventory (priority, created_at)',
  );
  late final Index inventoryPurge = Index(
    'inventory_purge',
    'CREATE INDEX inventory_purge ON message_inventory (purge_at)',
  );
  late final Index inventoryLocalExpiry = Index(
    'inventory_local_expiry',
    'CREATE INDEX inventory_local_expiry ON message_inventory (local_expiry)',
  );
  late final Index forwardingPeer = Index(
    'forwarding_peer',
    'CREATE INDEX forwarding_peer ON forwarding_history (peer_id)',
  );
  late final Index emergencyStatus = Index(
    'emergency_status',
    'CREATE INDEX emergency_status ON emergency_alerts (status, created_at)',
  );
  late final Index responsesEmergency = Index(
    'responses_emergency',
    'CREATE INDEX responses_emergency ON emergency_responses (emergency_id)',
  );
  late final Index networkEventsAt = Index(
    'network_events_at',
    'CREATE INDEX network_events_at ON network_events (at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    identityMeta,
    contacts,
    peers,
    conversations,
    chatMessages,
    messageInventory,
    forwardingHistory,
    deliveryAcks,
    emergencyAlerts,
    emergencyResponses,
    safetyStatuses,
    networkEvents,
    appSettings,
    peersLastSeen,
    messagesConversation,
    messagesState,
    inventoryRelay,
    inventoryPurge,
    inventoryLocalExpiry,
    forwardingPeer,
    emergencyStatus,
    responsesEmergency,
    networkEventsAt,
  ];
}

typedef $$IdentityMetaTableCreateCompanionBuilder =
    IdentityMetaCompanion Function({
      Value<int> id,
      required String deviceId,
      required String displayName,
      required Uint8List edPublic,
      required Uint8List xPublic,
      required int createdAt,
    });
typedef $$IdentityMetaTableUpdateCompanionBuilder =
    IdentityMetaCompanion Function({
      Value<int> id,
      Value<String> deviceId,
      Value<String> displayName,
      Value<Uint8List> edPublic,
      Value<Uint8List> xPublic,
      Value<int> createdAt,
    });

class $$IdentityMetaTableFilterComposer
    extends Composer<_$AppDatabase, $IdentityMetaTable> {
  $$IdentityMetaTableFilterComposer({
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

  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get edPublic => $composableBuilder(
    column: $table.edPublic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get xPublic => $composableBuilder(
    column: $table.xPublic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IdentityMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $IdentityMetaTable> {
  $$IdentityMetaTableOrderingComposer({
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

  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get edPublic => $composableBuilder(
    column: $table.edPublic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get xPublic => $composableBuilder(
    column: $table.xPublic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IdentityMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $IdentityMetaTable> {
  $$IdentityMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get edPublic =>
      $composableBuilder(column: $table.edPublic, builder: (column) => column);

  GeneratedColumn<Uint8List> get xPublic =>
      $composableBuilder(column: $table.xPublic, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$IdentityMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IdentityMetaTable,
          IdentityMetaRow,
          $$IdentityMetaTableFilterComposer,
          $$IdentityMetaTableOrderingComposer,
          $$IdentityMetaTableAnnotationComposer,
          $$IdentityMetaTableCreateCompanionBuilder,
          $$IdentityMetaTableUpdateCompanionBuilder,
          (
            IdentityMetaRow,
            BaseReferences<_$AppDatabase, $IdentityMetaTable, IdentityMetaRow>,
          ),
          IdentityMetaRow,
          PrefetchHooks Function()
        > {
  $$IdentityMetaTableTableManager(_$AppDatabase db, $IdentityMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IdentityMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IdentityMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IdentityMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<Uint8List> edPublic = const Value.absent(),
                Value<Uint8List> xPublic = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => IdentityMetaCompanion(
                id: id,
                deviceId: deviceId,
                displayName: displayName,
                edPublic: edPublic,
                xPublic: xPublic,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String deviceId,
                required String displayName,
                required Uint8List edPublic,
                required Uint8List xPublic,
                required int createdAt,
              }) => IdentityMetaCompanion.insert(
                id: id,
                deviceId: deviceId,
                displayName: displayName,
                edPublic: edPublic,
                xPublic: xPublic,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IdentityMetaTable, IdentityMetaRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $IdentityMetaTable,
                    IdentityMetaRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IdentityMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IdentityMetaTable,
      IdentityMetaRow,
      $$IdentityMetaTableFilterComposer,
      $$IdentityMetaTableOrderingComposer,
      $$IdentityMetaTableAnnotationComposer,
      $$IdentityMetaTableCreateCompanionBuilder,
      $$IdentityMetaTableUpdateCompanionBuilder,
      (
        IdentityMetaRow,
        BaseReferences<_$AppDatabase, $IdentityMetaTable, IdentityMetaRow>,
      ),
      IdentityMetaRow,
      PrefetchHooks Function()
    >;
typedef $$ContactsTableCreateCompanionBuilder = ContactsCompanion Function({
  required String deviceId,
  required Uint8List edPublic,
  required Uint8List xPublic,
  required String displayName,
  Value<bool> verified,
  Value<bool> blocked,
  Value<bool> muted,
  required int addedAt,
  Value<int?> verifiedAt,
  Value<int> rowid,
});
typedef $$ContactsTableUpdateCompanionBuilder = ContactsCompanion Function({
  Value<String> deviceId,
  Value<Uint8List> edPublic,
  Value<Uint8List> xPublic,
  Value<String> displayName,
  Value<bool> verified,
  Value<bool> blocked,
  Value<bool> muted,
  Value<int> addedAt,
  Value<int?> verifiedAt,
  Value<int> rowid,
});

class $$ContactsTableFilterComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get edPublic => $composableBuilder(
    column: $table.edPublic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get xPublic => $composableBuilder(
    column: $table.xPublic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blocked => $composableBuilder(
    column: $table.blocked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContactsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get edPublic => $composableBuilder(
    column: $table.edPublic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get xPublic => $composableBuilder(
    column: $table.xPublic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get verified => $composableBuilder(
    column: $table.verified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blocked => $composableBuilder(
    column: $table.blocked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get muted => $composableBuilder(
    column: $table.muted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<Uint8List> get edPublic =>
      $composableBuilder(column: $table.edPublic, builder: (column) => column);

  GeneratedColumn<Uint8List> get xPublic =>
      $composableBuilder(column: $table.xPublic, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get verified =>
      $composableBuilder(column: $table.verified, builder: (column) => column);

  GeneratedColumn<bool> get blocked =>
      $composableBuilder(column: $table.blocked, builder: (column) => column);

  GeneratedColumn<bool> get muted =>
      $composableBuilder(column: $table.muted, builder: (column) => column);

  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<int> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => column,
  );
}

class $$ContactsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContactsTable,
          Contact,
          $$ContactsTableFilterComposer,
          $$ContactsTableOrderingComposer,
          $$ContactsTableAnnotationComposer,
          $$ContactsTableCreateCompanionBuilder,
          $$ContactsTableUpdateCompanionBuilder,
          (Contact, BaseReferences<_$AppDatabase, $ContactsTable, Contact>),
          Contact,
          PrefetchHooks Function()
        > {
  $$ContactsTableTableManager(_$AppDatabase db, $ContactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> deviceId = const Value.absent(),
                Value<Uint8List> edPublic = const Value.absent(),
                Value<Uint8List> xPublic = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<bool> verified = const Value.absent(),
                Value<bool> blocked = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<int?> verifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactsCompanion(
                deviceId: deviceId,
                edPublic: edPublic,
                xPublic: xPublic,
                displayName: displayName,
                verified: verified,
                blocked: blocked,
                muted: muted,
                addedAt: addedAt,
                verifiedAt: verifiedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deviceId,
                required Uint8List edPublic,
                required Uint8List xPublic,
                required String displayName,
                Value<bool> verified = const Value.absent(),
                Value<bool> blocked = const Value.absent(),
                Value<bool> muted = const Value.absent(),
                required int addedAt,
                Value<int?> verifiedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactsCompanion.insert(
                deviceId: deviceId,
                edPublic: edPublic,
                xPublic: xPublic,
                displayName: displayName,
                verified: verified,
                blocked: blocked,
                muted: muted,
                addedAt: addedAt,
                verifiedAt: verifiedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactsTable, Contact>(table),
                  BaseReferences<_$AppDatabase, $ContactsTable, Contact>(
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

typedef $$ContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContactsTable,
      Contact,
      $$ContactsTableFilterComposer,
      $$ContactsTableOrderingComposer,
      $$ContactsTableAnnotationComposer,
      $$ContactsTableCreateCompanionBuilder,
      $$ContactsTableUpdateCompanionBuilder,
      (Contact, BaseReferences<_$AppDatabase, $ContactsTable, Contact>),
      Contact,
      PrefetchHooks Function()
    >;
typedef $$PeersTableCreateCompanionBuilder = PeersCompanion Function({
  required String deviceId,
  required Uint8List edPublic,
  Value<Uint8List?> xPublic,
  required String displayName,
  Value<String?> endpointId,
  Value<bool> connected,
  Value<bool> authenticated,
  required int firstSeen,
  required int lastSeen,
  Value<int?> lastSyncAt,
  Value<int?> protocolVersion,
  Value<int?> capabilities,
  Value<int?> hopDistance,
  Value<String?> reportedBy,
  Value<int?> clockOffsetMs,
  Value<int> rowid,
});
typedef $$PeersTableUpdateCompanionBuilder = PeersCompanion Function({
  Value<String> deviceId,
  Value<Uint8List> edPublic,
  Value<Uint8List?> xPublic,
  Value<String> displayName,
  Value<String?> endpointId,
  Value<bool> connected,
  Value<bool> authenticated,
  Value<int> firstSeen,
  Value<int> lastSeen,
  Value<int?> lastSyncAt,
  Value<int?> protocolVersion,
  Value<int?> capabilities,
  Value<int?> hopDistance,
  Value<String?> reportedBy,
  Value<int?> clockOffsetMs,
  Value<int> rowid,
});

class $$PeersTableFilterComposer extends Composer<_$AppDatabase, $PeersTable> {
  $$PeersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get edPublic => $composableBuilder(
    column: $table.edPublic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get xPublic => $composableBuilder(
    column: $table.xPublic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endpointId => $composableBuilder(
    column: $table.endpointId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get connected => $composableBuilder(
    column: $table.connected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get authenticated => $composableBuilder(
    column: $table.authenticated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capabilities => $composableBuilder(
    column: $table.capabilities,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hopDistance => $composableBuilder(
    column: $table.hopDistance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportedBy => $composableBuilder(
    column: $table.reportedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clockOffsetMs => $composableBuilder(
    column: $table.clockOffsetMs,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PeersTableOrderingComposer
    extends Composer<_$AppDatabase, $PeersTable> {
  $$PeersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get deviceId => $composableBuilder(
    column: $table.deviceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get edPublic => $composableBuilder(
    column: $table.edPublic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get xPublic => $composableBuilder(
    column: $table.xPublic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endpointId => $composableBuilder(
    column: $table.endpointId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get connected => $composableBuilder(
    column: $table.connected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get authenticated => $composableBuilder(
    column: $table.authenticated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstSeen => $composableBuilder(
    column: $table.firstSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSeen => $composableBuilder(
    column: $table.lastSeen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capabilities => $composableBuilder(
    column: $table.capabilities,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hopDistance => $composableBuilder(
    column: $table.hopDistance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportedBy => $composableBuilder(
    column: $table.reportedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clockOffsetMs => $composableBuilder(
    column: $table.clockOffsetMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PeersTable> {
  $$PeersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get deviceId =>
      $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<Uint8List> get edPublic =>
      $composableBuilder(column: $table.edPublic, builder: (column) => column);

  GeneratedColumn<Uint8List> get xPublic =>
      $composableBuilder(column: $table.xPublic, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endpointId => $composableBuilder(
    column: $table.endpointId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get connected =>
      $composableBuilder(column: $table.connected, builder: (column) => column);

  GeneratedColumn<bool> get authenticated => $composableBuilder(
    column: $table.authenticated,
    builder: (column) => column,
  );

  GeneratedColumn<int> get firstSeen =>
      $composableBuilder(column: $table.firstSeen, builder: (column) => column);

  GeneratedColumn<int> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<int> get lastSyncAt => $composableBuilder(
    column: $table.lastSyncAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get protocolVersion => $composableBuilder(
    column: $table.protocolVersion,
    builder: (column) => column,
  );

  GeneratedColumn<int> get capabilities => $composableBuilder(
    column: $table.capabilities,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hopDistance => $composableBuilder(
    column: $table.hopDistance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reportedBy => $composableBuilder(
    column: $table.reportedBy,
    builder: (column) => column,
  );

  GeneratedColumn<int> get clockOffsetMs => $composableBuilder(
    column: $table.clockOffsetMs,
    builder: (column) => column,
  );
}

class $$PeersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PeersTable,
          Peer,
          $$PeersTableFilterComposer,
          $$PeersTableOrderingComposer,
          $$PeersTableAnnotationComposer,
          $$PeersTableCreateCompanionBuilder,
          $$PeersTableUpdateCompanionBuilder,
          (Peer, BaseReferences<_$AppDatabase, $PeersTable, Peer>),
          Peer,
          PrefetchHooks Function()
        > {
  $$PeersTableTableManager(_$AppDatabase db, $PeersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> deviceId = const Value.absent(),
                Value<Uint8List> edPublic = const Value.absent(),
                Value<Uint8List?> xPublic = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> endpointId = const Value.absent(),
                Value<bool> connected = const Value.absent(),
                Value<bool> authenticated = const Value.absent(),
                Value<int> firstSeen = const Value.absent(),
                Value<int> lastSeen = const Value.absent(),
                Value<int?> lastSyncAt = const Value.absent(),
                Value<int?> protocolVersion = const Value.absent(),
                Value<int?> capabilities = const Value.absent(),
                Value<int?> hopDistance = const Value.absent(),
                Value<String?> reportedBy = const Value.absent(),
                Value<int?> clockOffsetMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeersCompanion(
                deviceId: deviceId,
                edPublic: edPublic,
                xPublic: xPublic,
                displayName: displayName,
                endpointId: endpointId,
                connected: connected,
                authenticated: authenticated,
                firstSeen: firstSeen,
                lastSeen: lastSeen,
                lastSyncAt: lastSyncAt,
                protocolVersion: protocolVersion,
                capabilities: capabilities,
                hopDistance: hopDistance,
                reportedBy: reportedBy,
                clockOffsetMs: clockOffsetMs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deviceId,
                required Uint8List edPublic,
                Value<Uint8List?> xPublic = const Value.absent(),
                required String displayName,
                Value<String?> endpointId = const Value.absent(),
                Value<bool> connected = const Value.absent(),
                Value<bool> authenticated = const Value.absent(),
                required int firstSeen,
                required int lastSeen,
                Value<int?> lastSyncAt = const Value.absent(),
                Value<int?> protocolVersion = const Value.absent(),
                Value<int?> capabilities = const Value.absent(),
                Value<int?> hopDistance = const Value.absent(),
                Value<String?> reportedBy = const Value.absent(),
                Value<int?> clockOffsetMs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PeersCompanion.insert(
                deviceId: deviceId,
                edPublic: edPublic,
                xPublic: xPublic,
                displayName: displayName,
                endpointId: endpointId,
                connected: connected,
                authenticated: authenticated,
                firstSeen: firstSeen,
                lastSeen: lastSeen,
                lastSyncAt: lastSyncAt,
                protocolVersion: protocolVersion,
                capabilities: capabilities,
                hopDistance: hopDistance,
                reportedBy: reportedBy,
                clockOffsetMs: clockOffsetMs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeersTable, Peer>(table),
                  BaseReferences<_$AppDatabase, $PeersTable, Peer>(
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

typedef $$PeersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PeersTable,
      Peer,
      $$PeersTableFilterComposer,
      $$PeersTableOrderingComposer,
      $$PeersTableAnnotationComposer,
      $$PeersTableCreateCompanionBuilder,
      $$PeersTableUpdateCompanionBuilder,
      (Peer, BaseReferences<_$AppDatabase, $PeersTable, Peer>),
      Peer,
      PrefetchHooks Function()
    >;
typedef $$ConversationsTableCreateCompanionBuilder =
    ConversationsCompanion Function({
      required String id,
      Value<bool> isPublic,
      required int lastMessageAt,
      Value<String> lastPreview,
      Value<int> unreadCount,
      Value<int> rowid,
    });
typedef $$ConversationsTableUpdateCompanionBuilder =
    ConversationsCompanion Function({
      Value<String> id,
      Value<bool> isPublic,
      Value<int> lastMessageAt,
      Value<String> lastPreview,
      Value<int> unreadCount,
      Value<int> rowid,
    });

class $$ConversationsTableFilterComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPublic => $composableBuilder(
    column: $table.isPublic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastMessageAt => $composableBuilder(
    column: $table.lastMessageAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPreview => $composableBuilder(
    column: $table.lastPreview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConversationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPublic => $composableBuilder(
    column: $table.isPublic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastMessageAt => $composableBuilder(
    column: $table.lastMessageAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPreview => $composableBuilder(
    column: $table.lastPreview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConversationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isPublic =>
      $composableBuilder(column: $table.isPublic, builder: (column) => column);

  GeneratedColumn<int> get lastMessageAt => $composableBuilder(
    column: $table.lastMessageAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPreview => $composableBuilder(
    column: $table.lastPreview,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unreadCount => $composableBuilder(
    column: $table.unreadCount,
    builder: (column) => column,
  );
}

class $$ConversationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConversationsTable,
          Conversation,
          $$ConversationsTableFilterComposer,
          $$ConversationsTableOrderingComposer,
          $$ConversationsTableAnnotationComposer,
          $$ConversationsTableCreateCompanionBuilder,
          $$ConversationsTableUpdateCompanionBuilder,
          (
            Conversation,
            BaseReferences<_$AppDatabase, $ConversationsTable, Conversation>,
          ),
          Conversation,
          PrefetchHooks Function()
        > {
  $$ConversationsTableTableManager(_$AppDatabase db, $ConversationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> isPublic = const Value.absent(),
                Value<int> lastMessageAt = const Value.absent(),
                Value<String> lastPreview = const Value.absent(),
                Value<int> unreadCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion(
                id: id,
                isPublic: isPublic,
                lastMessageAt: lastMessageAt,
                lastPreview: lastPreview,
                unreadCount: unreadCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> isPublic = const Value.absent(),
                required int lastMessageAt,
                Value<String> lastPreview = const Value.absent(),
                Value<int> unreadCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion.insert(
                id: id,
                isPublic: isPublic,
                lastMessageAt: lastMessageAt,
                lastPreview: lastPreview,
                unreadCount: unreadCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConversationsTable, Conversation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ConversationsTable,
                    Conversation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConversationsTable,
      Conversation,
      $$ConversationsTableFilterComposer,
      $$ConversationsTableOrderingComposer,
      $$ConversationsTableAnnotationComposer,
      $$ConversationsTableCreateCompanionBuilder,
      $$ConversationsTableUpdateCompanionBuilder,
      (
        Conversation,
        BaseReferences<_$AppDatabase, $ConversationsTable, Conversation>,
      ),
      Conversation,
      PrefetchHooks Function()
    >;
typedef $$ChatMessagesTableCreateCompanionBuilder =
    ChatMessagesCompanion Function({
      required String id,
      required String conversationId,
      required String senderId,
      Value<String> senderName,
      required bool outgoing,
      Value<int> kind,
      required String body,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyMeters,
      Value<int?> locationCapturedAt,
      Value<int?> locationSource,
      required int state,
      required int createdAt,
      required int expiresAt,
      required int receivedAt,
      Value<int?> hopCount,
      Value<int?> deliveredAt,
      Value<int?> readAt,
      Value<bool> readLocally,
      Value<bool> readAckSent,
      Value<String?> failureReason,
      Value<int> rowid,
    });
typedef $$ChatMessagesTableUpdateCompanionBuilder =
    ChatMessagesCompanion Function({
      Value<String> id,
      Value<String> conversationId,
      Value<String> senderId,
      Value<String> senderName,
      Value<bool> outgoing,
      Value<int> kind,
      Value<String> body,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyMeters,
      Value<int?> locationCapturedAt,
      Value<int?> locationSource,
      Value<int> state,
      Value<int> createdAt,
      Value<int> expiresAt,
      Value<int> receivedAt,
      Value<int?> hopCount,
      Value<int?> deliveredAt,
      Value<int?> readAt,
      Value<bool> readLocally,
      Value<bool> readAckSent,
      Value<String?> failureReason,
      Value<int> rowid,
    });

class $$ChatMessagesTableFilterComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get outgoing => $composableBuilder(
    column: $table.outgoing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get locationCapturedAt => $composableBuilder(
    column: $table.locationCapturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get locationSource => $composableBuilder(
    column: $table.locationSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hopCount => $composableBuilder(
    column: $table.hopCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get readLocally => $composableBuilder(
    column: $table.readLocally,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get readAckSent => $composableBuilder(
    column: $table.readAckSent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChatMessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get outgoing => $composableBuilder(
    column: $table.outgoing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get locationCapturedAt => $composableBuilder(
    column: $table.locationCapturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get locationSource => $composableBuilder(
    column: $table.locationSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hopCount => $composableBuilder(
    column: $table.hopCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get readLocally => $composableBuilder(
    column: $table.readLocally,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get readAckSent => $composableBuilder(
    column: $table.readAckSent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChatMessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChatMessagesTable> {
  $$ChatMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get outgoing =>
      $composableBuilder(column: $table.outgoing, builder: (column) => column);

  GeneratedColumn<int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get locationCapturedAt => $composableBuilder(
    column: $table.locationCapturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get locationSource => $composableBuilder(
    column: $table.locationSource,
    builder: (column) => column,
  );

  GeneratedColumn<int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hopCount =>
      $composableBuilder(column: $table.hopCount, builder: (column) => column);

  GeneratedColumn<int> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);

  GeneratedColumn<bool> get readLocally => $composableBuilder(
    column: $table.readLocally,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get readAckSent => $composableBuilder(
    column: $table.readAckSent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get failureReason => $composableBuilder(
    column: $table.failureReason,
    builder: (column) => column,
  );
}

class $$ChatMessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChatMessagesTable,
          ChatMessage,
          $$ChatMessagesTableFilterComposer,
          $$ChatMessagesTableOrderingComposer,
          $$ChatMessagesTableAnnotationComposer,
          $$ChatMessagesTableCreateCompanionBuilder,
          $$ChatMessagesTableUpdateCompanionBuilder,
          (
            ChatMessage,
            BaseReferences<_$AppDatabase, $ChatMessagesTable, ChatMessage>,
          ),
          ChatMessage,
          PrefetchHooks Function()
        > {
  $$ChatMessagesTableTableManager(_$AppDatabase db, $ChatMessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChatMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChatMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChatMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> senderId = const Value.absent(),
                Value<String> senderName = const Value.absent(),
                Value<bool> outgoing = const Value.absent(),
                Value<int> kind = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyMeters = const Value.absent(),
                Value<int?> locationCapturedAt = const Value.absent(),
                Value<int?> locationSource = const Value.absent(),
                Value<int> state = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> receivedAt = const Value.absent(),
                Value<int?> hopCount = const Value.absent(),
                Value<int?> deliveredAt = const Value.absent(),
                Value<int?> readAt = const Value.absent(),
                Value<bool> readLocally = const Value.absent(),
                Value<bool> readAckSent = const Value.absent(),
                Value<String?> failureReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatMessagesCompanion(
                id: id,
                conversationId: conversationId,
                senderId: senderId,
                senderName: senderName,
                outgoing: outgoing,
                kind: kind,
                body: body,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                locationCapturedAt: locationCapturedAt,
                locationSource: locationSource,
                state: state,
                createdAt: createdAt,
                expiresAt: expiresAt,
                receivedAt: receivedAt,
                hopCount: hopCount,
                deliveredAt: deliveredAt,
                readAt: readAt,
                readLocally: readLocally,
                readAckSent: readAckSent,
                failureReason: failureReason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationId,
                required String senderId,
                Value<String> senderName = const Value.absent(),
                required bool outgoing,
                Value<int> kind = const Value.absent(),
                required String body,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyMeters = const Value.absent(),
                Value<int?> locationCapturedAt = const Value.absent(),
                Value<int?> locationSource = const Value.absent(),
                required int state,
                required int createdAt,
                required int expiresAt,
                required int receivedAt,
                Value<int?> hopCount = const Value.absent(),
                Value<int?> deliveredAt = const Value.absent(),
                Value<int?> readAt = const Value.absent(),
                Value<bool> readLocally = const Value.absent(),
                Value<bool> readAckSent = const Value.absent(),
                Value<String?> failureReason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChatMessagesCompanion.insert(
                id: id,
                conversationId: conversationId,
                senderId: senderId,
                senderName: senderName,
                outgoing: outgoing,
                kind: kind,
                body: body,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                locationCapturedAt: locationCapturedAt,
                locationSource: locationSource,
                state: state,
                createdAt: createdAt,
                expiresAt: expiresAt,
                receivedAt: receivedAt,
                hopCount: hopCount,
                deliveredAt: deliveredAt,
                readAt: readAt,
                readLocally: readLocally,
                readAckSent: readAckSent,
                failureReason: failureReason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChatMessagesTable, ChatMessage>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ChatMessagesTable,
                    ChatMessage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChatMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChatMessagesTable,
      ChatMessage,
      $$ChatMessagesTableFilterComposer,
      $$ChatMessagesTableOrderingComposer,
      $$ChatMessagesTableAnnotationComposer,
      $$ChatMessagesTableCreateCompanionBuilder,
      $$ChatMessagesTableUpdateCompanionBuilder,
      (
        ChatMessage,
        BaseReferences<_$AppDatabase, $ChatMessagesTable, ChatMessage>,
      ),
      ChatMessage,
      PrefetchHooks Function()
    >;
typedef $$MessageInventoryTableCreateCompanionBuilder =
    MessageInventoryCompanion Function({
      required String id,
      required int type,
      required int priority,
      required String senderId,
      required String recipientId,
      required int createdAt,
      required int expiresAt,
      required int localExpiry,
      required int purgeAt,
      required int receivedAt,
      required int ageAtReceipt,
      required int hopCount,
      required int maxHops,
      required bool isOwn,
      required bool forMe,
      Value<Uint8List?> envelope,
      required int size,
      Value<bool> acked,
      Value<int> rowid,
    });
typedef $$MessageInventoryTableUpdateCompanionBuilder =
    MessageInventoryCompanion Function({
      Value<String> id,
      Value<int> type,
      Value<int> priority,
      Value<String> senderId,
      Value<String> recipientId,
      Value<int> createdAt,
      Value<int> expiresAt,
      Value<int> localExpiry,
      Value<int> purgeAt,
      Value<int> receivedAt,
      Value<int> ageAtReceipt,
      Value<int> hopCount,
      Value<int> maxHops,
      Value<bool> isOwn,
      Value<bool> forMe,
      Value<Uint8List?> envelope,
      Value<int> size,
      Value<bool> acked,
      Value<int> rowid,
    });

class $$MessageInventoryTableFilterComposer
    extends Composer<_$AppDatabase, $MessageInventoryTable> {
  $$MessageInventoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localExpiry => $composableBuilder(
    column: $table.localExpiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ageAtReceipt => $composableBuilder(
    column: $table.ageAtReceipt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hopCount => $composableBuilder(
    column: $table.hopCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxHops => $composableBuilder(
    column: $table.maxHops,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOwn => $composableBuilder(
    column: $table.isOwn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get forMe => $composableBuilder(
    column: $table.forMe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get envelope => $composableBuilder(
    column: $table.envelope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get acked => $composableBuilder(
    column: $table.acked,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MessageInventoryTableOrderingComposer
    extends Composer<_$AppDatabase, $MessageInventoryTable> {
  $$MessageInventoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localExpiry => $composableBuilder(
    column: $table.localExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get purgeAt => $composableBuilder(
    column: $table.purgeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ageAtReceipt => $composableBuilder(
    column: $table.ageAtReceipt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hopCount => $composableBuilder(
    column: $table.hopCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxHops => $composableBuilder(
    column: $table.maxHops,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOwn => $composableBuilder(
    column: $table.isOwn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get forMe => $composableBuilder(
    column: $table.forMe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get envelope => $composableBuilder(
    column: $table.envelope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get acked => $composableBuilder(
    column: $table.acked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessageInventoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessageInventoryTable> {
  $$MessageInventoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get recipientId => $composableBuilder(
    column: $table.recipientId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get localExpiry => $composableBuilder(
    column: $table.localExpiry,
    builder: (column) => column,
  );

  GeneratedColumn<int> get purgeAt =>
      $composableBuilder(column: $table.purgeAt, builder: (column) => column);

  GeneratedColumn<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ageAtReceipt => $composableBuilder(
    column: $table.ageAtReceipt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hopCount =>
      $composableBuilder(column: $table.hopCount, builder: (column) => column);

  GeneratedColumn<int> get maxHops =>
      $composableBuilder(column: $table.maxHops, builder: (column) => column);

  GeneratedColumn<bool> get isOwn =>
      $composableBuilder(column: $table.isOwn, builder: (column) => column);

  GeneratedColumn<bool> get forMe =>
      $composableBuilder(column: $table.forMe, builder: (column) => column);

  GeneratedColumn<Uint8List> get envelope =>
      $composableBuilder(column: $table.envelope, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<bool> get acked =>
      $composableBuilder(column: $table.acked, builder: (column) => column);
}

class $$MessageInventoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessageInventoryTable,
          InventoryRow,
          $$MessageInventoryTableFilterComposer,
          $$MessageInventoryTableOrderingComposer,
          $$MessageInventoryTableAnnotationComposer,
          $$MessageInventoryTableCreateCompanionBuilder,
          $$MessageInventoryTableUpdateCompanionBuilder,
          (
            InventoryRow,
            BaseReferences<_$AppDatabase, $MessageInventoryTable, InventoryRow>,
          ),
          InventoryRow,
          PrefetchHooks Function()
        > {
  $$MessageInventoryTableTableManager(
    _$AppDatabase db,
    $MessageInventoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessageInventoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessageInventoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessageInventoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<String> senderId = const Value.absent(),
                Value<String> recipientId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> localExpiry = const Value.absent(),
                Value<int> purgeAt = const Value.absent(),
                Value<int> receivedAt = const Value.absent(),
                Value<int> ageAtReceipt = const Value.absent(),
                Value<int> hopCount = const Value.absent(),
                Value<int> maxHops = const Value.absent(),
                Value<bool> isOwn = const Value.absent(),
                Value<bool> forMe = const Value.absent(),
                Value<Uint8List?> envelope = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<bool> acked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageInventoryCompanion(
                id: id,
                type: type,
                priority: priority,
                senderId: senderId,
                recipientId: recipientId,
                createdAt: createdAt,
                expiresAt: expiresAt,
                localExpiry: localExpiry,
                purgeAt: purgeAt,
                receivedAt: receivedAt,
                ageAtReceipt: ageAtReceipt,
                hopCount: hopCount,
                maxHops: maxHops,
                isOwn: isOwn,
                forMe: forMe,
                envelope: envelope,
                size: size,
                acked: acked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int type,
                required int priority,
                required String senderId,
                required String recipientId,
                required int createdAt,
                required int expiresAt,
                required int localExpiry,
                required int purgeAt,
                required int receivedAt,
                required int ageAtReceipt,
                required int hopCount,
                required int maxHops,
                required bool isOwn,
                required bool forMe,
                Value<Uint8List?> envelope = const Value.absent(),
                required int size,
                Value<bool> acked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageInventoryCompanion.insert(
                id: id,
                type: type,
                priority: priority,
                senderId: senderId,
                recipientId: recipientId,
                createdAt: createdAt,
                expiresAt: expiresAt,
                localExpiry: localExpiry,
                purgeAt: purgeAt,
                receivedAt: receivedAt,
                ageAtReceipt: ageAtReceipt,
                hopCount: hopCount,
                maxHops: maxHops,
                isOwn: isOwn,
                forMe: forMe,
                envelope: envelope,
                size: size,
                acked: acked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessageInventoryTable, InventoryRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MessageInventoryTable,
                    InventoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MessageInventoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessageInventoryTable,
      InventoryRow,
      $$MessageInventoryTableFilterComposer,
      $$MessageInventoryTableOrderingComposer,
      $$MessageInventoryTableAnnotationComposer,
      $$MessageInventoryTableCreateCompanionBuilder,
      $$MessageInventoryTableUpdateCompanionBuilder,
      (
        InventoryRow,
        BaseReferences<_$AppDatabase, $MessageInventoryTable, InventoryRow>,
      ),
      InventoryRow,
      PrefetchHooks Function()
    >;
typedef $$ForwardingHistoryTableCreateCompanionBuilder =
    ForwardingHistoryCompanion Function({
      required String messageId,
      required String peerId,
      required int direction,
      required int at,
      Value<int> rowid,
    });
typedef $$ForwardingHistoryTableUpdateCompanionBuilder =
    ForwardingHistoryCompanion Function({
      Value<String> messageId,
      Value<String> peerId,
      Value<int> direction,
      Value<int> at,
      Value<int> rowid,
    });

class $$ForwardingHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $ForwardingHistoryTable> {
  $$ForwardingHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peerId => $composableBuilder(
    column: $table.peerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ForwardingHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $ForwardingHistoryTable> {
  $$ForwardingHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peerId => $composableBuilder(
    column: $table.peerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ForwardingHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $ForwardingHistoryTable> {
  $$ForwardingHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get peerId =>
      $composableBuilder(column: $table.peerId, builder: (column) => column);

  GeneratedColumn<int> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$ForwardingHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ForwardingHistoryTable,
          ForwardingRow,
          $$ForwardingHistoryTableFilterComposer,
          $$ForwardingHistoryTableOrderingComposer,
          $$ForwardingHistoryTableAnnotationComposer,
          $$ForwardingHistoryTableCreateCompanionBuilder,
          $$ForwardingHistoryTableUpdateCompanionBuilder,
          (
            ForwardingRow,
            BaseReferences<
              _$AppDatabase,
              $ForwardingHistoryTable,
              ForwardingRow
            >,
          ),
          ForwardingRow,
          PrefetchHooks Function()
        > {
  $$ForwardingHistoryTableTableManager(
    _$AppDatabase db,
    $ForwardingHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ForwardingHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ForwardingHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ForwardingHistoryTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> messageId = const Value.absent(),
                Value<String> peerId = const Value.absent(),
                Value<int> direction = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ForwardingHistoryCompanion(
                messageId: messageId,
                peerId: peerId,
                direction: direction,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String messageId,
                required String peerId,
                required int direction,
                required int at,
                Value<int> rowid = const Value.absent(),
              }) => ForwardingHistoryCompanion.insert(
                messageId: messageId,
                peerId: peerId,
                direction: direction,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ForwardingHistoryTable, ForwardingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ForwardingHistoryTable,
                    ForwardingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ForwardingHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ForwardingHistoryTable,
      ForwardingRow,
      $$ForwardingHistoryTableFilterComposer,
      $$ForwardingHistoryTableOrderingComposer,
      $$ForwardingHistoryTableAnnotationComposer,
      $$ForwardingHistoryTableCreateCompanionBuilder,
      $$ForwardingHistoryTableUpdateCompanionBuilder,
      (
        ForwardingRow,
        BaseReferences<_$AppDatabase, $ForwardingHistoryTable, ForwardingRow>,
      ),
      ForwardingRow,
      PrefetchHooks Function()
    >;
typedef $$DeliveryAcksTableCreateCompanionBuilder =
    DeliveryAcksCompanion Function({
      required String messageId,
      required int kind,
      required String fromId,
      required String ackMessageId,
      required int at,
      Value<int> rowid,
    });
typedef $$DeliveryAcksTableUpdateCompanionBuilder =
    DeliveryAcksCompanion Function({
      Value<String> messageId,
      Value<int> kind,
      Value<String> fromId,
      Value<String> ackMessageId,
      Value<int> at,
      Value<int> rowid,
    });

class $$DeliveryAcksTableFilterComposer
    extends Composer<_$AppDatabase, $DeliveryAcksTable> {
  $$DeliveryAcksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromId => $composableBuilder(
    column: $table.fromId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ackMessageId => $composableBuilder(
    column: $table.ackMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DeliveryAcksTableOrderingComposer
    extends Composer<_$AppDatabase, $DeliveryAcksTable> {
  $$DeliveryAcksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromId => $composableBuilder(
    column: $table.fromId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ackMessageId => $composableBuilder(
    column: $table.ackMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DeliveryAcksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeliveryAcksTable> {
  $$DeliveryAcksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get fromId =>
      $composableBuilder(column: $table.fromId, builder: (column) => column);

  GeneratedColumn<String> get ackMessageId => $composableBuilder(
    column: $table.ackMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$DeliveryAcksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeliveryAcksTable,
          DeliveryAck,
          $$DeliveryAcksTableFilterComposer,
          $$DeliveryAcksTableOrderingComposer,
          $$DeliveryAcksTableAnnotationComposer,
          $$DeliveryAcksTableCreateCompanionBuilder,
          $$DeliveryAcksTableUpdateCompanionBuilder,
          (
            DeliveryAck,
            BaseReferences<_$AppDatabase, $DeliveryAcksTable, DeliveryAck>,
          ),
          DeliveryAck,
          PrefetchHooks Function()
        > {
  $$DeliveryAcksTableTableManager(_$AppDatabase db, $DeliveryAcksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeliveryAcksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeliveryAcksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeliveryAcksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> messageId = const Value.absent(),
                Value<int> kind = const Value.absent(),
                Value<String> fromId = const Value.absent(),
                Value<String> ackMessageId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeliveryAcksCompanion(
                messageId: messageId,
                kind: kind,
                fromId: fromId,
                ackMessageId: ackMessageId,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String messageId,
                required int kind,
                required String fromId,
                required String ackMessageId,
                required int at,
                Value<int> rowid = const Value.absent(),
              }) => DeliveryAcksCompanion.insert(
                messageId: messageId,
                kind: kind,
                fromId: fromId,
                ackMessageId: ackMessageId,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeliveryAcksTable, DeliveryAck>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DeliveryAcksTable,
                    DeliveryAck
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DeliveryAcksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeliveryAcksTable,
      DeliveryAck,
      $$DeliveryAcksTableFilterComposer,
      $$DeliveryAcksTableOrderingComposer,
      $$DeliveryAcksTableAnnotationComposer,
      $$DeliveryAcksTableCreateCompanionBuilder,
      $$DeliveryAcksTableUpdateCompanionBuilder,
      (
        DeliveryAck,
        BaseReferences<_$AppDatabase, $DeliveryAcksTable, DeliveryAck>,
      ),
      DeliveryAck,
      PrefetchHooks Function()
    >;
typedef $$EmergencyAlertsTableCreateCompanionBuilder =
    EmergencyAlertsCompanion Function({
      required String id,
      required String senderId,
      required String senderName,
      required int category,
      required String description,
      required int peopleCount,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyMeters,
      Value<int?> locationCapturedAt,
      Value<int?> locationSource,
      required int createdAt,
      required int expiresAt,
      required int localExpiry,
      required int status,
      required int statusUpdatedAt,
      Value<String> statusNote,
      required bool isOwn,
      required int hopCount,
      required int receivedAt,
      Value<int> rowid,
    });
typedef $$EmergencyAlertsTableUpdateCompanionBuilder =
    EmergencyAlertsCompanion Function({
      Value<String> id,
      Value<String> senderId,
      Value<String> senderName,
      Value<int> category,
      Value<String> description,
      Value<int> peopleCount,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyMeters,
      Value<int?> locationCapturedAt,
      Value<int?> locationSource,
      Value<int> createdAt,
      Value<int> expiresAt,
      Value<int> localExpiry,
      Value<int> status,
      Value<int> statusUpdatedAt,
      Value<String> statusNote,
      Value<bool> isOwn,
      Value<int> hopCount,
      Value<int> receivedAt,
      Value<int> rowid,
    });

class $$EmergencyAlertsTableFilterComposer
    extends Composer<_$AppDatabase, $EmergencyAlertsTable> {
  $$EmergencyAlertsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get peopleCount => $composableBuilder(
    column: $table.peopleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get locationCapturedAt => $composableBuilder(
    column: $table.locationCapturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get locationSource => $composableBuilder(
    column: $table.locationSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localExpiry => $composableBuilder(
    column: $table.localExpiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statusUpdatedAt => $composableBuilder(
    column: $table.statusUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusNote => $composableBuilder(
    column: $table.statusNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOwn => $composableBuilder(
    column: $table.isOwn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hopCount => $composableBuilder(
    column: $table.hopCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EmergencyAlertsTableOrderingComposer
    extends Composer<_$AppDatabase, $EmergencyAlertsTable> {
  $$EmergencyAlertsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get peopleCount => $composableBuilder(
    column: $table.peopleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get locationCapturedAt => $composableBuilder(
    column: $table.locationCapturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get locationSource => $composableBuilder(
    column: $table.locationSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localExpiry => $composableBuilder(
    column: $table.localExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statusUpdatedAt => $composableBuilder(
    column: $table.statusUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusNote => $composableBuilder(
    column: $table.statusNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOwn => $composableBuilder(
    column: $table.isOwn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hopCount => $composableBuilder(
    column: $table.hopCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EmergencyAlertsTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmergencyAlertsTable> {
  $$EmergencyAlertsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get peopleCount => $composableBuilder(
    column: $table.peopleCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get locationCapturedAt => $composableBuilder(
    column: $table.locationCapturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get locationSource => $composableBuilder(
    column: $table.locationSource,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get localExpiry => $composableBuilder(
    column: $table.localExpiry,
    builder: (column) => column,
  );

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get statusUpdatedAt => $composableBuilder(
    column: $table.statusUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusNote => $composableBuilder(
    column: $table.statusNote,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOwn =>
      $composableBuilder(column: $table.isOwn, builder: (column) => column);

  GeneratedColumn<int> get hopCount =>
      $composableBuilder(column: $table.hopCount, builder: (column) => column);

  GeneratedColumn<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );
}

class $$EmergencyAlertsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmergencyAlertsTable,
          EmergencyAlert,
          $$EmergencyAlertsTableFilterComposer,
          $$EmergencyAlertsTableOrderingComposer,
          $$EmergencyAlertsTableAnnotationComposer,
          $$EmergencyAlertsTableCreateCompanionBuilder,
          $$EmergencyAlertsTableUpdateCompanionBuilder,
          (
            EmergencyAlert,
            BaseReferences<
              _$AppDatabase,
              $EmergencyAlertsTable,
              EmergencyAlert
            >,
          ),
          EmergencyAlert,
          PrefetchHooks Function()
        > {
  $$EmergencyAlertsTableTableManager(
    _$AppDatabase db,
    $EmergencyAlertsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmergencyAlertsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmergencyAlertsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmergencyAlertsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> senderId = const Value.absent(),
                Value<String> senderName = const Value.absent(),
                Value<int> category = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> peopleCount = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyMeters = const Value.absent(),
                Value<int?> locationCapturedAt = const Value.absent(),
                Value<int?> locationSource = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> localExpiry = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<int> statusUpdatedAt = const Value.absent(),
                Value<String> statusNote = const Value.absent(),
                Value<bool> isOwn = const Value.absent(),
                Value<int> hopCount = const Value.absent(),
                Value<int> receivedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmergencyAlertsCompanion(
                id: id,
                senderId: senderId,
                senderName: senderName,
                category: category,
                description: description,
                peopleCount: peopleCount,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                locationCapturedAt: locationCapturedAt,
                locationSource: locationSource,
                createdAt: createdAt,
                expiresAt: expiresAt,
                localExpiry: localExpiry,
                status: status,
                statusUpdatedAt: statusUpdatedAt,
                statusNote: statusNote,
                isOwn: isOwn,
                hopCount: hopCount,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String senderId,
                required String senderName,
                required int category,
                required String description,
                required int peopleCount,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyMeters = const Value.absent(),
                Value<int?> locationCapturedAt = const Value.absent(),
                Value<int?> locationSource = const Value.absent(),
                required int createdAt,
                required int expiresAt,
                required int localExpiry,
                required int status,
                required int statusUpdatedAt,
                Value<String> statusNote = const Value.absent(),
                required bool isOwn,
                required int hopCount,
                required int receivedAt,
                Value<int> rowid = const Value.absent(),
              }) => EmergencyAlertsCompanion.insert(
                id: id,
                senderId: senderId,
                senderName: senderName,
                category: category,
                description: description,
                peopleCount: peopleCount,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                locationCapturedAt: locationCapturedAt,
                locationSource: locationSource,
                createdAt: createdAt,
                expiresAt: expiresAt,
                localExpiry: localExpiry,
                status: status,
                statusUpdatedAt: statusUpdatedAt,
                statusNote: statusNote,
                isOwn: isOwn,
                hopCount: hopCount,
                receivedAt: receivedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmergencyAlertsTable, EmergencyAlert>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $EmergencyAlertsTable,
                    EmergencyAlert
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EmergencyAlertsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmergencyAlertsTable,
      EmergencyAlert,
      $$EmergencyAlertsTableFilterComposer,
      $$EmergencyAlertsTableOrderingComposer,
      $$EmergencyAlertsTableAnnotationComposer,
      $$EmergencyAlertsTableCreateCompanionBuilder,
      $$EmergencyAlertsTableUpdateCompanionBuilder,
      (
        EmergencyAlert,
        BaseReferences<_$AppDatabase, $EmergencyAlertsTable, EmergencyAlert>,
      ),
      EmergencyAlert,
      PrefetchHooks Function()
    >;
typedef $$EmergencyResponsesTableCreateCompanionBuilder =
    EmergencyResponsesCompanion Function({
      required String id,
      required String emergencyId,
      required String responderId,
      required int status,
      required String note,
      required int at,
      Value<int> rowid,
    });
typedef $$EmergencyResponsesTableUpdateCompanionBuilder =
    EmergencyResponsesCompanion Function({
      Value<String> id,
      Value<String> emergencyId,
      Value<String> responderId,
      Value<int> status,
      Value<String> note,
      Value<int> at,
      Value<int> rowid,
    });

class $$EmergencyResponsesTableFilterComposer
    extends Composer<_$AppDatabase, $EmergencyResponsesTable> {
  $$EmergencyResponsesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emergencyId => $composableBuilder(
    column: $table.emergencyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get responderId => $composableBuilder(
    column: $table.responderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EmergencyResponsesTableOrderingComposer
    extends Composer<_$AppDatabase, $EmergencyResponsesTable> {
  $$EmergencyResponsesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emergencyId => $composableBuilder(
    column: $table.emergencyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get responderId => $composableBuilder(
    column: $table.responderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EmergencyResponsesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmergencyResponsesTable> {
  $$EmergencyResponsesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get emergencyId => $composableBuilder(
    column: $table.emergencyId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get responderId => $composableBuilder(
    column: $table.responderId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$EmergencyResponsesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmergencyResponsesTable,
          EmergencyResponse,
          $$EmergencyResponsesTableFilterComposer,
          $$EmergencyResponsesTableOrderingComposer,
          $$EmergencyResponsesTableAnnotationComposer,
          $$EmergencyResponsesTableCreateCompanionBuilder,
          $$EmergencyResponsesTableUpdateCompanionBuilder,
          (
            EmergencyResponse,
            BaseReferences<
              _$AppDatabase,
              $EmergencyResponsesTable,
              EmergencyResponse
            >,
          ),
          EmergencyResponse,
          PrefetchHooks Function()
        > {
  $$EmergencyResponsesTableTableManager(
    _$AppDatabase db,
    $EmergencyResponsesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmergencyResponsesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmergencyResponsesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmergencyResponsesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> emergencyId = const Value.absent(),
                Value<String> responderId = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmergencyResponsesCompanion(
                id: id,
                emergencyId: emergencyId,
                responderId: responderId,
                status: status,
                note: note,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String emergencyId,
                required String responderId,
                required int status,
                required String note,
                required int at,
                Value<int> rowid = const Value.absent(),
              }) => EmergencyResponsesCompanion.insert(
                id: id,
                emergencyId: emergencyId,
                responderId: responderId,
                status: status,
                note: note,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmergencyResponsesTable, EmergencyResponse>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $EmergencyResponsesTable,
                    EmergencyResponse
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EmergencyResponsesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmergencyResponsesTable,
      EmergencyResponse,
      $$EmergencyResponsesTableFilterComposer,
      $$EmergencyResponsesTableOrderingComposer,
      $$EmergencyResponsesTableAnnotationComposer,
      $$EmergencyResponsesTableCreateCompanionBuilder,
      $$EmergencyResponsesTableUpdateCompanionBuilder,
      (
        EmergencyResponse,
        BaseReferences<
          _$AppDatabase,
          $EmergencyResponsesTable,
          EmergencyResponse
        >,
      ),
      EmergencyResponse,
      PrefetchHooks Function()
    >;
typedef $$SafetyStatusesTableCreateCompanionBuilder =
    SafetyStatusesCompanion Function({
      required String senderId,
      required String messageId,
      required String senderName,
      required int status,
      required String note,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyMeters,
      Value<int?> locationCapturedAt,
      required int createdAt,
      required int expiresAt,
      required int localExpiry,
      required int receivedAt,
      required bool isOwn,
      required int hopCount,
      Value<int> rowid,
    });
typedef $$SafetyStatusesTableUpdateCompanionBuilder =
    SafetyStatusesCompanion Function({
      Value<String> senderId,
      Value<String> messageId,
      Value<String> senderName,
      Value<int> status,
      Value<String> note,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<double?> accuracyMeters,
      Value<int?> locationCapturedAt,
      Value<int> createdAt,
      Value<int> expiresAt,
      Value<int> localExpiry,
      Value<int> receivedAt,
      Value<bool> isOwn,
      Value<int> hopCount,
      Value<int> rowid,
    });

class $$SafetyStatusesTableFilterComposer
    extends Composer<_$AppDatabase, $SafetyStatusesTable> {
  $$SafetyStatusesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get locationCapturedAt => $composableBuilder(
    column: $table.locationCapturedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localExpiry => $composableBuilder(
    column: $table.localExpiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isOwn => $composableBuilder(
    column: $table.isOwn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hopCount => $composableBuilder(
    column: $table.hopCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SafetyStatusesTableOrderingComposer
    extends Composer<_$AppDatabase, $SafetyStatusesTable> {
  $$SafetyStatusesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get senderId => $composableBuilder(
    column: $table.senderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get messageId => $composableBuilder(
    column: $table.messageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get locationCapturedAt => $composableBuilder(
    column: $table.locationCapturedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localExpiry => $composableBuilder(
    column: $table.localExpiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isOwn => $composableBuilder(
    column: $table.isOwn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hopCount => $composableBuilder(
    column: $table.hopCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SafetyStatusesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SafetyStatusesTable> {
  $$SafetyStatusesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get senderId =>
      $composableBuilder(column: $table.senderId, builder: (column) => column);

  GeneratedColumn<String> get messageId =>
      $composableBuilder(column: $table.messageId, builder: (column) => column);

  GeneratedColumn<String> get senderName => $composableBuilder(
    column: $table.senderName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get accuracyMeters => $composableBuilder(
    column: $table.accuracyMeters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get locationCapturedAt => $composableBuilder(
    column: $table.locationCapturedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get localExpiry => $composableBuilder(
    column: $table.localExpiry,
    builder: (column) => column,
  );

  GeneratedColumn<int> get receivedAt => $composableBuilder(
    column: $table.receivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isOwn =>
      $composableBuilder(column: $table.isOwn, builder: (column) => column);

  GeneratedColumn<int> get hopCount =>
      $composableBuilder(column: $table.hopCount, builder: (column) => column);
}

class $$SafetyStatusesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SafetyStatusesTable,
          SafetyStatusRow,
          $$SafetyStatusesTableFilterComposer,
          $$SafetyStatusesTableOrderingComposer,
          $$SafetyStatusesTableAnnotationComposer,
          $$SafetyStatusesTableCreateCompanionBuilder,
          $$SafetyStatusesTableUpdateCompanionBuilder,
          (
            SafetyStatusRow,
            BaseReferences<
              _$AppDatabase,
              $SafetyStatusesTable,
              SafetyStatusRow
            >,
          ),
          SafetyStatusRow,
          PrefetchHooks Function()
        > {
  $$SafetyStatusesTableTableManager(
    _$AppDatabase db,
    $SafetyStatusesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SafetyStatusesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SafetyStatusesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SafetyStatusesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> senderId = const Value.absent(),
                Value<String> messageId = const Value.absent(),
                Value<String> senderName = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyMeters = const Value.absent(),
                Value<int?> locationCapturedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> expiresAt = const Value.absent(),
                Value<int> localExpiry = const Value.absent(),
                Value<int> receivedAt = const Value.absent(),
                Value<bool> isOwn = const Value.absent(),
                Value<int> hopCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SafetyStatusesCompanion(
                senderId: senderId,
                messageId: messageId,
                senderName: senderName,
                status: status,
                note: note,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                locationCapturedAt: locationCapturedAt,
                createdAt: createdAt,
                expiresAt: expiresAt,
                localExpiry: localExpiry,
                receivedAt: receivedAt,
                isOwn: isOwn,
                hopCount: hopCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String senderId,
                required String messageId,
                required String senderName,
                required int status,
                required String note,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<double?> accuracyMeters = const Value.absent(),
                Value<int?> locationCapturedAt = const Value.absent(),
                required int createdAt,
                required int expiresAt,
                required int localExpiry,
                required int receivedAt,
                required bool isOwn,
                required int hopCount,
                Value<int> rowid = const Value.absent(),
              }) => SafetyStatusesCompanion.insert(
                senderId: senderId,
                messageId: messageId,
                senderName: senderName,
                status: status,
                note: note,
                latitude: latitude,
                longitude: longitude,
                accuracyMeters: accuracyMeters,
                locationCapturedAt: locationCapturedAt,
                createdAt: createdAt,
                expiresAt: expiresAt,
                localExpiry: localExpiry,
                receivedAt: receivedAt,
                isOwn: isOwn,
                hopCount: hopCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SafetyStatusesTable, SafetyStatusRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SafetyStatusesTable,
                    SafetyStatusRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SafetyStatusesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SafetyStatusesTable,
      SafetyStatusRow,
      $$SafetyStatusesTableFilterComposer,
      $$SafetyStatusesTableOrderingComposer,
      $$SafetyStatusesTableAnnotationComposer,
      $$SafetyStatusesTableCreateCompanionBuilder,
      $$SafetyStatusesTableUpdateCompanionBuilder,
      (
        SafetyStatusRow,
        BaseReferences<_$AppDatabase, $SafetyStatusesTable, SafetyStatusRow>,
      ),
      SafetyStatusRow,
      PrefetchHooks Function()
    >;
typedef $$NetworkEventsTableCreateCompanionBuilder =
    NetworkEventsCompanion Function({
      Value<int> id,
      required int at,
      required String kind,
      Value<String?> peerId,
      Value<String> detail,
    });
typedef $$NetworkEventsTableUpdateCompanionBuilder =
    NetworkEventsCompanion Function({
      Value<int> id,
      Value<int> at,
      Value<String> kind,
      Value<String?> peerId,
      Value<String> detail,
    });

class $$NetworkEventsTableFilterComposer
    extends Composer<_$AppDatabase, $NetworkEventsTable> {
  $$NetworkEventsTableFilterComposer({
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

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get peerId => $composableBuilder(
    column: $table.peerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NetworkEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $NetworkEventsTable> {
  $$NetworkEventsTableOrderingComposer({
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

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get peerId => $composableBuilder(
    column: $table.peerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NetworkEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NetworkEventsTable> {
  $$NetworkEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get peerId =>
      $composableBuilder(column: $table.peerId, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);
}

class $$NetworkEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NetworkEventsTable,
          NetworkEvent,
          $$NetworkEventsTableFilterComposer,
          $$NetworkEventsTableOrderingComposer,
          $$NetworkEventsTableAnnotationComposer,
          $$NetworkEventsTableCreateCompanionBuilder,
          $$NetworkEventsTableUpdateCompanionBuilder,
          (
            NetworkEvent,
            BaseReferences<_$AppDatabase, $NetworkEventsTable, NetworkEvent>,
          ),
          NetworkEvent,
          PrefetchHooks Function()
        > {
  $$NetworkEventsTableTableManager(_$AppDatabase db, $NetworkEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NetworkEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NetworkEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NetworkEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> peerId = const Value.absent(),
                Value<String> detail = const Value.absent(),
              }) => NetworkEventsCompanion(
                id: id,
                at: at,
                kind: kind,
                peerId: peerId,
                detail: detail,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int at,
                required String kind,
                Value<String?> peerId = const Value.absent(),
                Value<String> detail = const Value.absent(),
              }) => NetworkEventsCompanion.insert(
                id: id,
                at: at,
                kind: kind,
                peerId: peerId,
                detail: detail,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NetworkEventsTable, NetworkEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $NetworkEventsTable,
                    NetworkEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NetworkEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NetworkEventsTable,
      NetworkEvent,
      $$NetworkEventsTableFilterComposer,
      $$NetworkEventsTableOrderingComposer,
      $$NetworkEventsTableAnnotationComposer,
      $$NetworkEventsTableCreateCompanionBuilder,
      $$NetworkEventsTableUpdateCompanionBuilder,
      (
        NetworkEvent,
        BaseReferences<_$AppDatabase, $NetworkEventsTable, NetworkEvent>,
      ),
      NetworkEvent,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$IdentityMetaTableTableManager get identityMeta =>
      $$IdentityMetaTableTableManager(_db, _db.identityMeta);
  $$ContactsTableTableManager get contacts =>
      $$ContactsTableTableManager(_db, _db.contacts);
  $$PeersTableTableManager get peers =>
      $$PeersTableTableManager(_db, _db.peers);
  $$ConversationsTableTableManager get conversations =>
      $$ConversationsTableTableManager(_db, _db.conversations);
  $$ChatMessagesTableTableManager get chatMessages =>
      $$ChatMessagesTableTableManager(_db, _db.chatMessages);
  $$MessageInventoryTableTableManager get messageInventory =>
      $$MessageInventoryTableTableManager(_db, _db.messageInventory);
  $$ForwardingHistoryTableTableManager get forwardingHistory =>
      $$ForwardingHistoryTableTableManager(_db, _db.forwardingHistory);
  $$DeliveryAcksTableTableManager get deliveryAcks =>
      $$DeliveryAcksTableTableManager(_db, _db.deliveryAcks);
  $$EmergencyAlertsTableTableManager get emergencyAlerts =>
      $$EmergencyAlertsTableTableManager(_db, _db.emergencyAlerts);
  $$EmergencyResponsesTableTableManager get emergencyResponses =>
      $$EmergencyResponsesTableTableManager(_db, _db.emergencyResponses);
  $$SafetyStatusesTableTableManager get safetyStatuses =>
      $$SafetyStatusesTableTableManager(_db, _db.safetyStatuses);
  $$NetworkEventsTableTableManager get networkEvents =>
      $$NetworkEventsTableTableManager(_db, _db.networkEvents);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
