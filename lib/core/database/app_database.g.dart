// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ServerProfilesTable extends ServerProfiles
    with TableInfo<$ServerProfilesTable, ServerProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServerProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _hostMeta = const VerificationMeta('host');
  @override
  late final GeneratedColumn<String> host = GeneratedColumn<String>(
    'host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portMeta = const VerificationMeta('port');
  @override
  late final GeneratedColumn<int> port = GeneratedColumn<int>(
    'port',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(22),
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authTypeMeta = const VerificationMeta(
    'authType',
  );
  @override
  late final GeneratedColumn<String> authType = GeneratedColumn<String>(
    'auth_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sshKeyIdMeta = const VerificationMeta(
    'sshKeyId',
  );
  @override
  late final GeneratedColumn<String> sshKeyId = GeneratedColumn<String>(
    'ssh_key_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _passwordSecretRefMeta = const VerificationMeta(
    'passwordSecretRef',
  );
  @override
  late final GeneratedColumn<String> passwordSecretRef =
      GeneratedColumn<String>(
        'password_secret_ref',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _detectedOsMeta = const VerificationMeta(
    'detectedOs',
  );
  @override
  late final GeneratedColumn<String> detectedOs = GeneratedColumn<String>(
    'detected_os',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detectedShellMeta = const VerificationMeta(
    'detectedShell',
  );
  @override
  late final GeneratedColumn<String> detectedShell = GeneratedColumn<String>(
    'detected_shell',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastConnectedAtMeta = const VerificationMeta(
    'lastConnectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastConnectedAt =
      GeneratedColumn<DateTime>(
        'last_connected_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    host,
    port,
    username,
    authType,
    sshKeyId,
    passwordSecretRef,
    detectedOs,
    detectedShell,
    lastConnectedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'server_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ServerProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('host')) {
      context.handle(
        _hostMeta,
        host.isAcceptableOrUnknown(data['host']!, _hostMeta),
      );
    } else if (isInserting) {
      context.missing(_hostMeta);
    }
    if (data.containsKey('port')) {
      context.handle(
        _portMeta,
        port.isAcceptableOrUnknown(data['port']!, _portMeta),
      );
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('auth_type')) {
      context.handle(
        _authTypeMeta,
        authType.isAcceptableOrUnknown(data['auth_type']!, _authTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_authTypeMeta);
    }
    if (data.containsKey('ssh_key_id')) {
      context.handle(
        _sshKeyIdMeta,
        sshKeyId.isAcceptableOrUnknown(data['ssh_key_id']!, _sshKeyIdMeta),
      );
    }
    if (data.containsKey('password_secret_ref')) {
      context.handle(
        _passwordSecretRefMeta,
        passwordSecretRef.isAcceptableOrUnknown(
          data['password_secret_ref']!,
          _passwordSecretRefMeta,
        ),
      );
    }
    if (data.containsKey('detected_os')) {
      context.handle(
        _detectedOsMeta,
        detectedOs.isAcceptableOrUnknown(data['detected_os']!, _detectedOsMeta),
      );
    }
    if (data.containsKey('detected_shell')) {
      context.handle(
        _detectedShellMeta,
        detectedShell.isAcceptableOrUnknown(
          data['detected_shell']!,
          _detectedShellMeta,
        ),
      );
    }
    if (data.containsKey('last_connected_at')) {
      context.handle(
        _lastConnectedAtMeta,
        lastConnectedAt.isAcceptableOrUnknown(
          data['last_connected_at']!,
          _lastConnectedAtMeta,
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ServerProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ServerProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      host: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host'],
      )!,
      port: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}port'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      authType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_type'],
      )!,
      sshKeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ssh_key_id'],
      ),
      passwordSecretRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_secret_ref'],
      ),
      detectedOs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detected_os'],
      ),
      detectedShell: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detected_shell'],
      ),
      lastConnectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_connected_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ServerProfilesTable createAlias(String alias) {
    return $ServerProfilesTable(attachedDatabase, alias);
  }
}

class ServerProfile extends DataClass implements Insertable<ServerProfile> {
  final String id;
  final String name;
  final String host;
  final int port;
  final String username;
  final String authType;
  final String? sshKeyId;
  final String? passwordSecretRef;
  final String? detectedOs;
  final String? detectedShell;
  final DateTime? lastConnectedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ServerProfile({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.username,
    required this.authType,
    this.sshKeyId,
    this.passwordSecretRef,
    this.detectedOs,
    this.detectedShell,
    this.lastConnectedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['host'] = Variable<String>(host);
    map['port'] = Variable<int>(port);
    map['username'] = Variable<String>(username);
    map['auth_type'] = Variable<String>(authType);
    if (!nullToAbsent || sshKeyId != null) {
      map['ssh_key_id'] = Variable<String>(sshKeyId);
    }
    if (!nullToAbsent || passwordSecretRef != null) {
      map['password_secret_ref'] = Variable<String>(passwordSecretRef);
    }
    if (!nullToAbsent || detectedOs != null) {
      map['detected_os'] = Variable<String>(detectedOs);
    }
    if (!nullToAbsent || detectedShell != null) {
      map['detected_shell'] = Variable<String>(detectedShell);
    }
    if (!nullToAbsent || lastConnectedAt != null) {
      map['last_connected_at'] = Variable<DateTime>(lastConnectedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ServerProfilesCompanion toCompanion(bool nullToAbsent) {
    return ServerProfilesCompanion(
      id: Value(id),
      name: Value(name),
      host: Value(host),
      port: Value(port),
      username: Value(username),
      authType: Value(authType),
      sshKeyId: sshKeyId == null && nullToAbsent
          ? const Value.absent()
          : Value(sshKeyId),
      passwordSecretRef: passwordSecretRef == null && nullToAbsent
          ? const Value.absent()
          : Value(passwordSecretRef),
      detectedOs: detectedOs == null && nullToAbsent
          ? const Value.absent()
          : Value(detectedOs),
      detectedShell: detectedShell == null && nullToAbsent
          ? const Value.absent()
          : Value(detectedShell),
      lastConnectedAt: lastConnectedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastConnectedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ServerProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ServerProfile(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      host: serializer.fromJson<String>(json['host']),
      port: serializer.fromJson<int>(json['port']),
      username: serializer.fromJson<String>(json['username']),
      authType: serializer.fromJson<String>(json['authType']),
      sshKeyId: serializer.fromJson<String?>(json['sshKeyId']),
      passwordSecretRef: serializer.fromJson<String?>(
        json['passwordSecretRef'],
      ),
      detectedOs: serializer.fromJson<String?>(json['detectedOs']),
      detectedShell: serializer.fromJson<String?>(json['detectedShell']),
      lastConnectedAt: serializer.fromJson<DateTime?>(json['lastConnectedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'host': serializer.toJson<String>(host),
      'port': serializer.toJson<int>(port),
      'username': serializer.toJson<String>(username),
      'authType': serializer.toJson<String>(authType),
      'sshKeyId': serializer.toJson<String?>(sshKeyId),
      'passwordSecretRef': serializer.toJson<String?>(passwordSecretRef),
      'detectedOs': serializer.toJson<String?>(detectedOs),
      'detectedShell': serializer.toJson<String?>(detectedShell),
      'lastConnectedAt': serializer.toJson<DateTime?>(lastConnectedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ServerProfile copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    String? username,
    String? authType,
    Value<String?> sshKeyId = const Value.absent(),
    Value<String?> passwordSecretRef = const Value.absent(),
    Value<String?> detectedOs = const Value.absent(),
    Value<String?> detectedShell = const Value.absent(),
    Value<DateTime?> lastConnectedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ServerProfile(
    id: id ?? this.id,
    name: name ?? this.name,
    host: host ?? this.host,
    port: port ?? this.port,
    username: username ?? this.username,
    authType: authType ?? this.authType,
    sshKeyId: sshKeyId.present ? sshKeyId.value : this.sshKeyId,
    passwordSecretRef: passwordSecretRef.present
        ? passwordSecretRef.value
        : this.passwordSecretRef,
    detectedOs: detectedOs.present ? detectedOs.value : this.detectedOs,
    detectedShell: detectedShell.present
        ? detectedShell.value
        : this.detectedShell,
    lastConnectedAt: lastConnectedAt.present
        ? lastConnectedAt.value
        : this.lastConnectedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ServerProfile copyWithCompanion(ServerProfilesCompanion data) {
    return ServerProfile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      host: data.host.present ? data.host.value : this.host,
      port: data.port.present ? data.port.value : this.port,
      username: data.username.present ? data.username.value : this.username,
      authType: data.authType.present ? data.authType.value : this.authType,
      sshKeyId: data.sshKeyId.present ? data.sshKeyId.value : this.sshKeyId,
      passwordSecretRef: data.passwordSecretRef.present
          ? data.passwordSecretRef.value
          : this.passwordSecretRef,
      detectedOs: data.detectedOs.present
          ? data.detectedOs.value
          : this.detectedOs,
      detectedShell: data.detectedShell.present
          ? data.detectedShell.value
          : this.detectedShell,
      lastConnectedAt: data.lastConnectedAt.present
          ? data.lastConnectedAt.value
          : this.lastConnectedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ServerProfile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('username: $username, ')
          ..write('authType: $authType, ')
          ..write('sshKeyId: $sshKeyId, ')
          ..write('passwordSecretRef: $passwordSecretRef, ')
          ..write('detectedOs: $detectedOs, ')
          ..write('detectedShell: $detectedShell, ')
          ..write('lastConnectedAt: $lastConnectedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    host,
    port,
    username,
    authType,
    sshKeyId,
    passwordSecretRef,
    detectedOs,
    detectedShell,
    lastConnectedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ServerProfile &&
          other.id == this.id &&
          other.name == this.name &&
          other.host == this.host &&
          other.port == this.port &&
          other.username == this.username &&
          other.authType == this.authType &&
          other.sshKeyId == this.sshKeyId &&
          other.passwordSecretRef == this.passwordSecretRef &&
          other.detectedOs == this.detectedOs &&
          other.detectedShell == this.detectedShell &&
          other.lastConnectedAt == this.lastConnectedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ServerProfilesCompanion extends UpdateCompanion<ServerProfile> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> host;
  final Value<int> port;
  final Value<String> username;
  final Value<String> authType;
  final Value<String?> sshKeyId;
  final Value<String?> passwordSecretRef;
  final Value<String?> detectedOs;
  final Value<String?> detectedShell;
  final Value<DateTime?> lastConnectedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ServerProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.host = const Value.absent(),
    this.port = const Value.absent(),
    this.username = const Value.absent(),
    this.authType = const Value.absent(),
    this.sshKeyId = const Value.absent(),
    this.passwordSecretRef = const Value.absent(),
    this.detectedOs = const Value.absent(),
    this.detectedShell = const Value.absent(),
    this.lastConnectedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServerProfilesCompanion.insert({
    required String id,
    required String name,
    required String host,
    this.port = const Value.absent(),
    required String username,
    required String authType,
    this.sshKeyId = const Value.absent(),
    this.passwordSecretRef = const Value.absent(),
    this.detectedOs = const Value.absent(),
    this.detectedShell = const Value.absent(),
    this.lastConnectedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       host = Value(host),
       username = Value(username),
       authType = Value(authType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ServerProfile> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? host,
    Expression<int>? port,
    Expression<String>? username,
    Expression<String>? authType,
    Expression<String>? sshKeyId,
    Expression<String>? passwordSecretRef,
    Expression<String>? detectedOs,
    Expression<String>? detectedShell,
    Expression<DateTime>? lastConnectedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (host != null) 'host': host,
      if (port != null) 'port': port,
      if (username != null) 'username': username,
      if (authType != null) 'auth_type': authType,
      if (sshKeyId != null) 'ssh_key_id': sshKeyId,
      if (passwordSecretRef != null) 'password_secret_ref': passwordSecretRef,
      if (detectedOs != null) 'detected_os': detectedOs,
      if (detectedShell != null) 'detected_shell': detectedShell,
      if (lastConnectedAt != null) 'last_connected_at': lastConnectedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServerProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? host,
    Value<int>? port,
    Value<String>? username,
    Value<String>? authType,
    Value<String?>? sshKeyId,
    Value<String?>? passwordSecretRef,
    Value<String?>? detectedOs,
    Value<String?>? detectedShell,
    Value<DateTime?>? lastConnectedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ServerProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      username: username ?? this.username,
      authType: authType ?? this.authType,
      sshKeyId: sshKeyId ?? this.sshKeyId,
      passwordSecretRef: passwordSecretRef ?? this.passwordSecretRef,
      detectedOs: detectedOs ?? this.detectedOs,
      detectedShell: detectedShell ?? this.detectedShell,
      lastConnectedAt: lastConnectedAt ?? this.lastConnectedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (host.present) {
      map['host'] = Variable<String>(host.value);
    }
    if (port.present) {
      map['port'] = Variable<int>(port.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (authType.present) {
      map['auth_type'] = Variable<String>(authType.value);
    }
    if (sshKeyId.present) {
      map['ssh_key_id'] = Variable<String>(sshKeyId.value);
    }
    if (passwordSecretRef.present) {
      map['password_secret_ref'] = Variable<String>(passwordSecretRef.value);
    }
    if (detectedOs.present) {
      map['detected_os'] = Variable<String>(detectedOs.value);
    }
    if (detectedShell.present) {
      map['detected_shell'] = Variable<String>(detectedShell.value);
    }
    if (lastConnectedAt.present) {
      map['last_connected_at'] = Variable<DateTime>(lastConnectedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServerProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('host: $host, ')
          ..write('port: $port, ')
          ..write('username: $username, ')
          ..write('authType: $authType, ')
          ..write('sshKeyId: $sshKeyId, ')
          ..write('passwordSecretRef: $passwordSecretRef, ')
          ..write('detectedOs: $detectedOs, ')
          ..write('detectedShell: $detectedShell, ')
          ..write('lastConnectedAt: $lastConnectedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SshKeysTable extends SshKeys with TableInfo<$SshKeysTable, SshKey> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SshKeysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _keyTypeMeta = const VerificationMeta(
    'keyType',
  );
  @override
  late final GeneratedColumn<String> keyType = GeneratedColumn<String>(
    'key_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicKeyMeta = const VerificationMeta(
    'publicKey',
  );
  @override
  late final GeneratedColumn<String> publicKey = GeneratedColumn<String>(
    'public_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fingerprintMeta = const VerificationMeta(
    'fingerprint',
  );
  @override
  late final GeneratedColumn<String> fingerprint = GeneratedColumn<String>(
    'fingerprint',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _privateKeySecretRefMeta =
      const VerificationMeta('privateKeySecretRef');
  @override
  late final GeneratedColumn<String> privateKeySecretRef =
      GeneratedColumn<String>(
        'private_key_secret_ref',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _hasPassphraseMeta = const VerificationMeta(
    'hasPassphrase',
  );
  @override
  late final GeneratedColumn<bool> hasPassphrase = GeneratedColumn<bool>(
    'has_passphrase',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_passphrase" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _passphraseSecretRefMeta =
      const VerificationMeta('passphraseSecretRef');
  @override
  late final GeneratedColumn<String> passphraseSecretRef =
      GeneratedColumn<String>(
        'passphrase_secret_ref',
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
    name,
    keyType,
    publicKey,
    fingerprint,
    privateKeySecretRef,
    hasPassphrase,
    passphraseSecretRef,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ssh_keys';
  @override
  VerificationContext validateIntegrity(
    Insertable<SshKey> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('key_type')) {
      context.handle(
        _keyTypeMeta,
        keyType.isAcceptableOrUnknown(data['key_type']!, _keyTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_keyTypeMeta);
    }
    if (data.containsKey('public_key')) {
      context.handle(
        _publicKeyMeta,
        publicKey.isAcceptableOrUnknown(data['public_key']!, _publicKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_publicKeyMeta);
    }
    if (data.containsKey('fingerprint')) {
      context.handle(
        _fingerprintMeta,
        fingerprint.isAcceptableOrUnknown(
          data['fingerprint']!,
          _fingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintMeta);
    }
    if (data.containsKey('private_key_secret_ref')) {
      context.handle(
        _privateKeySecretRefMeta,
        privateKeySecretRef.isAcceptableOrUnknown(
          data['private_key_secret_ref']!,
          _privateKeySecretRefMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_privateKeySecretRefMeta);
    }
    if (data.containsKey('has_passphrase')) {
      context.handle(
        _hasPassphraseMeta,
        hasPassphrase.isAcceptableOrUnknown(
          data['has_passphrase']!,
          _hasPassphraseMeta,
        ),
      );
    }
    if (data.containsKey('passphrase_secret_ref')) {
      context.handle(
        _passphraseSecretRefMeta,
        passphraseSecretRef.isAcceptableOrUnknown(
          data['passphrase_secret_ref']!,
          _passphraseSecretRefMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SshKey map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SshKey(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      keyType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_type'],
      )!,
      publicKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}public_key'],
      )!,
      fingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint'],
      )!,
      privateKeySecretRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}private_key_secret_ref'],
      )!,
      hasPassphrase: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_passphrase'],
      )!,
      passphraseSecretRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}passphrase_secret_ref'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SshKeysTable createAlias(String alias) {
    return $SshKeysTable(attachedDatabase, alias);
  }
}

class SshKey extends DataClass implements Insertable<SshKey> {
  final String id;
  final String name;
  final String keyType;
  final String publicKey;
  final String fingerprint;
  final String privateKeySecretRef;
  final bool hasPassphrase;
  final String? passphraseSecretRef;
  final DateTime createdAt;
  const SshKey({
    required this.id,
    required this.name,
    required this.keyType,
    required this.publicKey,
    required this.fingerprint,
    required this.privateKeySecretRef,
    required this.hasPassphrase,
    this.passphraseSecretRef,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['key_type'] = Variable<String>(keyType);
    map['public_key'] = Variable<String>(publicKey);
    map['fingerprint'] = Variable<String>(fingerprint);
    map['private_key_secret_ref'] = Variable<String>(privateKeySecretRef);
    map['has_passphrase'] = Variable<bool>(hasPassphrase);
    if (!nullToAbsent || passphraseSecretRef != null) {
      map['passphrase_secret_ref'] = Variable<String>(passphraseSecretRef);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SshKeysCompanion toCompanion(bool nullToAbsent) {
    return SshKeysCompanion(
      id: Value(id),
      name: Value(name),
      keyType: Value(keyType),
      publicKey: Value(publicKey),
      fingerprint: Value(fingerprint),
      privateKeySecretRef: Value(privateKeySecretRef),
      hasPassphrase: Value(hasPassphrase),
      passphraseSecretRef: passphraseSecretRef == null && nullToAbsent
          ? const Value.absent()
          : Value(passphraseSecretRef),
      createdAt: Value(createdAt),
    );
  }

  factory SshKey.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SshKey(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      keyType: serializer.fromJson<String>(json['keyType']),
      publicKey: serializer.fromJson<String>(json['publicKey']),
      fingerprint: serializer.fromJson<String>(json['fingerprint']),
      privateKeySecretRef: serializer.fromJson<String>(
        json['privateKeySecretRef'],
      ),
      hasPassphrase: serializer.fromJson<bool>(json['hasPassphrase']),
      passphraseSecretRef: serializer.fromJson<String?>(
        json['passphraseSecretRef'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'keyType': serializer.toJson<String>(keyType),
      'publicKey': serializer.toJson<String>(publicKey),
      'fingerprint': serializer.toJson<String>(fingerprint),
      'privateKeySecretRef': serializer.toJson<String>(privateKeySecretRef),
      'hasPassphrase': serializer.toJson<bool>(hasPassphrase),
      'passphraseSecretRef': serializer.toJson<String?>(passphraseSecretRef),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SshKey copyWith({
    String? id,
    String? name,
    String? keyType,
    String? publicKey,
    String? fingerprint,
    String? privateKeySecretRef,
    bool? hasPassphrase,
    Value<String?> passphraseSecretRef = const Value.absent(),
    DateTime? createdAt,
  }) => SshKey(
    id: id ?? this.id,
    name: name ?? this.name,
    keyType: keyType ?? this.keyType,
    publicKey: publicKey ?? this.publicKey,
    fingerprint: fingerprint ?? this.fingerprint,
    privateKeySecretRef: privateKeySecretRef ?? this.privateKeySecretRef,
    hasPassphrase: hasPassphrase ?? this.hasPassphrase,
    passphraseSecretRef: passphraseSecretRef.present
        ? passphraseSecretRef.value
        : this.passphraseSecretRef,
    createdAt: createdAt ?? this.createdAt,
  );
  SshKey copyWithCompanion(SshKeysCompanion data) {
    return SshKey(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      keyType: data.keyType.present ? data.keyType.value : this.keyType,
      publicKey: data.publicKey.present ? data.publicKey.value : this.publicKey,
      fingerprint: data.fingerprint.present
          ? data.fingerprint.value
          : this.fingerprint,
      privateKeySecretRef: data.privateKeySecretRef.present
          ? data.privateKeySecretRef.value
          : this.privateKeySecretRef,
      hasPassphrase: data.hasPassphrase.present
          ? data.hasPassphrase.value
          : this.hasPassphrase,
      passphraseSecretRef: data.passphraseSecretRef.present
          ? data.passphraseSecretRef.value
          : this.passphraseSecretRef,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SshKey(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('keyType: $keyType, ')
          ..write('publicKey: $publicKey, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('privateKeySecretRef: $privateKeySecretRef, ')
          ..write('hasPassphrase: $hasPassphrase, ')
          ..write('passphraseSecretRef: $passphraseSecretRef, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    keyType,
    publicKey,
    fingerprint,
    privateKeySecretRef,
    hasPassphrase,
    passphraseSecretRef,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SshKey &&
          other.id == this.id &&
          other.name == this.name &&
          other.keyType == this.keyType &&
          other.publicKey == this.publicKey &&
          other.fingerprint == this.fingerprint &&
          other.privateKeySecretRef == this.privateKeySecretRef &&
          other.hasPassphrase == this.hasPassphrase &&
          other.passphraseSecretRef == this.passphraseSecretRef &&
          other.createdAt == this.createdAt);
}

class SshKeysCompanion extends UpdateCompanion<SshKey> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> keyType;
  final Value<String> publicKey;
  final Value<String> fingerprint;
  final Value<String> privateKeySecretRef;
  final Value<bool> hasPassphrase;
  final Value<String?> passphraseSecretRef;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SshKeysCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.keyType = const Value.absent(),
    this.publicKey = const Value.absent(),
    this.fingerprint = const Value.absent(),
    this.privateKeySecretRef = const Value.absent(),
    this.hasPassphrase = const Value.absent(),
    this.passphraseSecretRef = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SshKeysCompanion.insert({
    required String id,
    required String name,
    required String keyType,
    required String publicKey,
    required String fingerprint,
    required String privateKeySecretRef,
    this.hasPassphrase = const Value.absent(),
    this.passphraseSecretRef = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       keyType = Value(keyType),
       publicKey = Value(publicKey),
       fingerprint = Value(fingerprint),
       privateKeySecretRef = Value(privateKeySecretRef),
       createdAt = Value(createdAt);
  static Insertable<SshKey> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? keyType,
    Expression<String>? publicKey,
    Expression<String>? fingerprint,
    Expression<String>? privateKeySecretRef,
    Expression<bool>? hasPassphrase,
    Expression<String>? passphraseSecretRef,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (keyType != null) 'key_type': keyType,
      if (publicKey != null) 'public_key': publicKey,
      if (fingerprint != null) 'fingerprint': fingerprint,
      if (privateKeySecretRef != null)
        'private_key_secret_ref': privateKeySecretRef,
      if (hasPassphrase != null) 'has_passphrase': hasPassphrase,
      if (passphraseSecretRef != null)
        'passphrase_secret_ref': passphraseSecretRef,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SshKeysCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? keyType,
    Value<String>? publicKey,
    Value<String>? fingerprint,
    Value<String>? privateKeySecretRef,
    Value<bool>? hasPassphrase,
    Value<String?>? passphraseSecretRef,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SshKeysCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      keyType: keyType ?? this.keyType,
      publicKey: publicKey ?? this.publicKey,
      fingerprint: fingerprint ?? this.fingerprint,
      privateKeySecretRef: privateKeySecretRef ?? this.privateKeySecretRef,
      hasPassphrase: hasPassphrase ?? this.hasPassphrase,
      passphraseSecretRef: passphraseSecretRef ?? this.passphraseSecretRef,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (keyType.present) {
      map['key_type'] = Variable<String>(keyType.value);
    }
    if (publicKey.present) {
      map['public_key'] = Variable<String>(publicKey.value);
    }
    if (fingerprint.present) {
      map['fingerprint'] = Variable<String>(fingerprint.value);
    }
    if (privateKeySecretRef.present) {
      map['private_key_secret_ref'] = Variable<String>(
        privateKeySecretRef.value,
      );
    }
    if (hasPassphrase.present) {
      map['has_passphrase'] = Variable<bool>(hasPassphrase.value);
    }
    if (passphraseSecretRef.present) {
      map['passphrase_secret_ref'] = Variable<String>(
        passphraseSecretRef.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SshKeysCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('keyType: $keyType, ')
          ..write('publicKey: $publicKey, ')
          ..write('fingerprint: $fingerprint, ')
          ..write('privateKeySecretRef: $privateKeySecretRef, ')
          ..write('hasPassphrase: $hasPassphrase, ')
          ..write('passphraseSecretRef: $passphraseSecretRef, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KnownHostsTable extends KnownHosts
    with TableInfo<$KnownHostsTable, KnownHost> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KnownHostsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hostPortMeta = const VerificationMeta(
    'hostPort',
  );
  @override
  late final GeneratedColumn<String> hostPort = GeneratedColumn<String>(
    'host_port',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyTypeMeta = const VerificationMeta(
    'keyType',
  );
  @override
  late final GeneratedColumn<String> keyType = GeneratedColumn<String>(
    'key_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fingerprintSha256Meta = const VerificationMeta(
    'fingerprintSha256',
  );
  @override
  late final GeneratedColumn<String> fingerprintSha256 =
      GeneratedColumn<String>(
        'fingerprint_sha256',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _trustedAtMeta = const VerificationMeta(
    'trustedAt',
  );
  @override
  late final GeneratedColumn<DateTime> trustedAt = GeneratedColumn<DateTime>(
    'trusted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    hostPort,
    keyType,
    fingerprintSha256,
    trustedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'known_hosts';
  @override
  VerificationContext validateIntegrity(
    Insertable<KnownHost> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('host_port')) {
      context.handle(
        _hostPortMeta,
        hostPort.isAcceptableOrUnknown(data['host_port']!, _hostPortMeta),
      );
    } else if (isInserting) {
      context.missing(_hostPortMeta);
    }
    if (data.containsKey('key_type')) {
      context.handle(
        _keyTypeMeta,
        keyType.isAcceptableOrUnknown(data['key_type']!, _keyTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_keyTypeMeta);
    }
    if (data.containsKey('fingerprint_sha256')) {
      context.handle(
        _fingerprintSha256Meta,
        fingerprintSha256.isAcceptableOrUnknown(
          data['fingerprint_sha256']!,
          _fingerprintSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fingerprintSha256Meta);
    }
    if (data.containsKey('trusted_at')) {
      context.handle(
        _trustedAtMeta,
        trustedAt.isAcceptableOrUnknown(data['trusted_at']!, _trustedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_trustedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {hostPort};
  @override
  KnownHost map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KnownHost(
      hostPort: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host_port'],
      )!,
      keyType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key_type'],
      )!,
      fingerprintSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fingerprint_sha256'],
      )!,
      trustedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}trusted_at'],
      )!,
    );
  }

  @override
  $KnownHostsTable createAlias(String alias) {
    return $KnownHostsTable(attachedDatabase, alias);
  }
}

class KnownHost extends DataClass implements Insertable<KnownHost> {
  final String hostPort;
  final String keyType;
  final String fingerprintSha256;
  final DateTime trustedAt;
  const KnownHost({
    required this.hostPort,
    required this.keyType,
    required this.fingerprintSha256,
    required this.trustedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['host_port'] = Variable<String>(hostPort);
    map['key_type'] = Variable<String>(keyType);
    map['fingerprint_sha256'] = Variable<String>(fingerprintSha256);
    map['trusted_at'] = Variable<DateTime>(trustedAt);
    return map;
  }

  KnownHostsCompanion toCompanion(bool nullToAbsent) {
    return KnownHostsCompanion(
      hostPort: Value(hostPort),
      keyType: Value(keyType),
      fingerprintSha256: Value(fingerprintSha256),
      trustedAt: Value(trustedAt),
    );
  }

  factory KnownHost.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KnownHost(
      hostPort: serializer.fromJson<String>(json['hostPort']),
      keyType: serializer.fromJson<String>(json['keyType']),
      fingerprintSha256: serializer.fromJson<String>(json['fingerprintSha256']),
      trustedAt: serializer.fromJson<DateTime>(json['trustedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hostPort': serializer.toJson<String>(hostPort),
      'keyType': serializer.toJson<String>(keyType),
      'fingerprintSha256': serializer.toJson<String>(fingerprintSha256),
      'trustedAt': serializer.toJson<DateTime>(trustedAt),
    };
  }

  KnownHost copyWith({
    String? hostPort,
    String? keyType,
    String? fingerprintSha256,
    DateTime? trustedAt,
  }) => KnownHost(
    hostPort: hostPort ?? this.hostPort,
    keyType: keyType ?? this.keyType,
    fingerprintSha256: fingerprintSha256 ?? this.fingerprintSha256,
    trustedAt: trustedAt ?? this.trustedAt,
  );
  KnownHost copyWithCompanion(KnownHostsCompanion data) {
    return KnownHost(
      hostPort: data.hostPort.present ? data.hostPort.value : this.hostPort,
      keyType: data.keyType.present ? data.keyType.value : this.keyType,
      fingerprintSha256: data.fingerprintSha256.present
          ? data.fingerprintSha256.value
          : this.fingerprintSha256,
      trustedAt: data.trustedAt.present ? data.trustedAt.value : this.trustedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KnownHost(')
          ..write('hostPort: $hostPort, ')
          ..write('keyType: $keyType, ')
          ..write('fingerprintSha256: $fingerprintSha256, ')
          ..write('trustedAt: $trustedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(hostPort, keyType, fingerprintSha256, trustedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KnownHost &&
          other.hostPort == this.hostPort &&
          other.keyType == this.keyType &&
          other.fingerprintSha256 == this.fingerprintSha256 &&
          other.trustedAt == this.trustedAt);
}

class KnownHostsCompanion extends UpdateCompanion<KnownHost> {
  final Value<String> hostPort;
  final Value<String> keyType;
  final Value<String> fingerprintSha256;
  final Value<DateTime> trustedAt;
  final Value<int> rowid;
  const KnownHostsCompanion({
    this.hostPort = const Value.absent(),
    this.keyType = const Value.absent(),
    this.fingerprintSha256 = const Value.absent(),
    this.trustedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KnownHostsCompanion.insert({
    required String hostPort,
    required String keyType,
    required String fingerprintSha256,
    required DateTime trustedAt,
    this.rowid = const Value.absent(),
  }) : hostPort = Value(hostPort),
       keyType = Value(keyType),
       fingerprintSha256 = Value(fingerprintSha256),
       trustedAt = Value(trustedAt);
  static Insertable<KnownHost> custom({
    Expression<String>? hostPort,
    Expression<String>? keyType,
    Expression<String>? fingerprintSha256,
    Expression<DateTime>? trustedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hostPort != null) 'host_port': hostPort,
      if (keyType != null) 'key_type': keyType,
      if (fingerprintSha256 != null) 'fingerprint_sha256': fingerprintSha256,
      if (trustedAt != null) 'trusted_at': trustedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KnownHostsCompanion copyWith({
    Value<String>? hostPort,
    Value<String>? keyType,
    Value<String>? fingerprintSha256,
    Value<DateTime>? trustedAt,
    Value<int>? rowid,
  }) {
    return KnownHostsCompanion(
      hostPort: hostPort ?? this.hostPort,
      keyType: keyType ?? this.keyType,
      fingerprintSha256: fingerprintSha256 ?? this.fingerprintSha256,
      trustedAt: trustedAt ?? this.trustedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hostPort.present) {
      map['host_port'] = Variable<String>(hostPort.value);
    }
    if (keyType.present) {
      map['key_type'] = Variable<String>(keyType.value);
    }
    if (fingerprintSha256.present) {
      map['fingerprint_sha256'] = Variable<String>(fingerprintSha256.value);
    }
    if (trustedAt.present) {
      map['trusted_at'] = Variable<DateTime>(trustedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KnownHostsCompanion(')
          ..write('hostPort: $hostPort, ')
          ..write('keyType: $keyType, ')
          ..write('fingerprintSha256: $fingerprintSha256, ')
          ..write('trustedAt: $trustedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LessonProgressesTable extends LessonProgresses
    with TableInfo<$LessonProgressesTable, LessonProgress> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonProgressesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<String> lessonId = GeneratedColumn<String>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _lastServerIdMeta = const VerificationMeta(
    'lastServerId',
  );
  @override
  late final GeneratedColumn<String> lastServerId = GeneratedColumn<String>(
    'last_server_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('not_started'),
  );
  static const VerificationMeta _currentStepIndexMeta = const VerificationMeta(
    'currentStepIndex',
  );
  @override
  late final GeneratedColumn<int> currentStepIndex = GeneratedColumn<int>(
    'current_step_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedStepsCountMeta =
      const VerificationMeta('completedStepsCount');
  @override
  late final GeneratedColumn<int> completedStepsCount = GeneratedColumn<int>(
    'completed_steps_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalStepsCountMeta = const VerificationMeta(
    'totalStepsCount',
  );
  @override
  late final GeneratedColumn<int> totalStepsCount = GeneratedColumn<int>(
    'total_steps_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalTimeSecondsMeta = const VerificationMeta(
    'totalTimeSeconds',
  );
  @override
  late final GeneratedColumn<int> totalTimeSeconds = GeneratedColumn<int>(
    'total_time_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lessonId,
    lastServerId,
    status,
    currentStepIndex,
    completedStepsCount,
    totalStepsCount,
    totalTimeSeconds,
    startedAt,
    completedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_progresses';
  @override
  VerificationContext validateIntegrity(
    Insertable<LessonProgress> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('last_server_id')) {
      context.handle(
        _lastServerIdMeta,
        lastServerId.isAcceptableOrUnknown(
          data['last_server_id']!,
          _lastServerIdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('current_step_index')) {
      context.handle(
        _currentStepIndexMeta,
        currentStepIndex.isAcceptableOrUnknown(
          data['current_step_index']!,
          _currentStepIndexMeta,
        ),
      );
    }
    if (data.containsKey('completed_steps_count')) {
      context.handle(
        _completedStepsCountMeta,
        completedStepsCount.isAcceptableOrUnknown(
          data['completed_steps_count']!,
          _completedStepsCountMeta,
        ),
      );
    }
    if (data.containsKey('total_steps_count')) {
      context.handle(
        _totalStepsCountMeta,
        totalStepsCount.isAcceptableOrUnknown(
          data['total_steps_count']!,
          _totalStepsCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalStepsCountMeta);
    }
    if (data.containsKey('total_time_seconds')) {
      context.handle(
        _totalTimeSecondsMeta,
        totalTimeSeconds.isAcceptableOrUnknown(
          data['total_time_seconds']!,
          _totalTimeSecondsMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LessonProgress map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LessonProgress(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_id'],
      )!,
      lastServerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_server_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      currentStepIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_step_index'],
      )!,
      completedStepsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_steps_count'],
      )!,
      totalStepsCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_steps_count'],
      )!,
      totalTimeSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_time_seconds'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LessonProgressesTable createAlias(String alias) {
    return $LessonProgressesTable(attachedDatabase, alias);
  }
}

class LessonProgress extends DataClass implements Insertable<LessonProgress> {
  final String id;
  final String lessonId;
  final String? lastServerId;
  final String status;
  final int currentStepIndex;
  final int completedStepsCount;
  final int totalStepsCount;
  final int totalTimeSeconds;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime updatedAt;
  const LessonProgress({
    required this.id,
    required this.lessonId,
    this.lastServerId,
    required this.status,
    required this.currentStepIndex,
    required this.completedStepsCount,
    required this.totalStepsCount,
    required this.totalTimeSeconds,
    this.startedAt,
    this.completedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['lesson_id'] = Variable<String>(lessonId);
    if (!nullToAbsent || lastServerId != null) {
      map['last_server_id'] = Variable<String>(lastServerId);
    }
    map['status'] = Variable<String>(status);
    map['current_step_index'] = Variable<int>(currentStepIndex);
    map['completed_steps_count'] = Variable<int>(completedStepsCount);
    map['total_steps_count'] = Variable<int>(totalStepsCount);
    map['total_time_seconds'] = Variable<int>(totalTimeSeconds);
    if (!nullToAbsent || startedAt != null) {
      map['started_at'] = Variable<DateTime>(startedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LessonProgressesCompanion toCompanion(bool nullToAbsent) {
    return LessonProgressesCompanion(
      id: Value(id),
      lessonId: Value(lessonId),
      lastServerId: lastServerId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastServerId),
      status: Value(status),
      currentStepIndex: Value(currentStepIndex),
      completedStepsCount: Value(completedStepsCount),
      totalStepsCount: Value(totalStepsCount),
      totalTimeSeconds: Value(totalTimeSeconds),
      startedAt: startedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LessonProgress.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LessonProgress(
      id: serializer.fromJson<String>(json['id']),
      lessonId: serializer.fromJson<String>(json['lessonId']),
      lastServerId: serializer.fromJson<String?>(json['lastServerId']),
      status: serializer.fromJson<String>(json['status']),
      currentStepIndex: serializer.fromJson<int>(json['currentStepIndex']),
      completedStepsCount: serializer.fromJson<int>(
        json['completedStepsCount'],
      ),
      totalStepsCount: serializer.fromJson<int>(json['totalStepsCount']),
      totalTimeSeconds: serializer.fromJson<int>(json['totalTimeSeconds']),
      startedAt: serializer.fromJson<DateTime?>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'lessonId': serializer.toJson<String>(lessonId),
      'lastServerId': serializer.toJson<String?>(lastServerId),
      'status': serializer.toJson<String>(status),
      'currentStepIndex': serializer.toJson<int>(currentStepIndex),
      'completedStepsCount': serializer.toJson<int>(completedStepsCount),
      'totalStepsCount': serializer.toJson<int>(totalStepsCount),
      'totalTimeSeconds': serializer.toJson<int>(totalTimeSeconds),
      'startedAt': serializer.toJson<DateTime?>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LessonProgress copyWith({
    String? id,
    String? lessonId,
    Value<String?> lastServerId = const Value.absent(),
    String? status,
    int? currentStepIndex,
    int? completedStepsCount,
    int? totalStepsCount,
    int? totalTimeSeconds,
    Value<DateTime?> startedAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => LessonProgress(
    id: id ?? this.id,
    lessonId: lessonId ?? this.lessonId,
    lastServerId: lastServerId.present ? lastServerId.value : this.lastServerId,
    status: status ?? this.status,
    currentStepIndex: currentStepIndex ?? this.currentStepIndex,
    completedStepsCount: completedStepsCount ?? this.completedStepsCount,
    totalStepsCount: totalStepsCount ?? this.totalStepsCount,
    totalTimeSeconds: totalTimeSeconds ?? this.totalTimeSeconds,
    startedAt: startedAt.present ? startedAt.value : this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LessonProgress copyWithCompanion(LessonProgressesCompanion data) {
    return LessonProgress(
      id: data.id.present ? data.id.value : this.id,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      lastServerId: data.lastServerId.present
          ? data.lastServerId.value
          : this.lastServerId,
      status: data.status.present ? data.status.value : this.status,
      currentStepIndex: data.currentStepIndex.present
          ? data.currentStepIndex.value
          : this.currentStepIndex,
      completedStepsCount: data.completedStepsCount.present
          ? data.completedStepsCount.value
          : this.completedStepsCount,
      totalStepsCount: data.totalStepsCount.present
          ? data.totalStepsCount.value
          : this.totalStepsCount,
      totalTimeSeconds: data.totalTimeSeconds.present
          ? data.totalTimeSeconds.value
          : this.totalTimeSeconds,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgress(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('lastServerId: $lastServerId, ')
          ..write('status: $status, ')
          ..write('currentStepIndex: $currentStepIndex, ')
          ..write('completedStepsCount: $completedStepsCount, ')
          ..write('totalStepsCount: $totalStepsCount, ')
          ..write('totalTimeSeconds: $totalTimeSeconds, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lessonId,
    lastServerId,
    status,
    currentStepIndex,
    completedStepsCount,
    totalStepsCount,
    totalTimeSeconds,
    startedAt,
    completedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LessonProgress &&
          other.id == this.id &&
          other.lessonId == this.lessonId &&
          other.lastServerId == this.lastServerId &&
          other.status == this.status &&
          other.currentStepIndex == this.currentStepIndex &&
          other.completedStepsCount == this.completedStepsCount &&
          other.totalStepsCount == this.totalStepsCount &&
          other.totalTimeSeconds == this.totalTimeSeconds &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.updatedAt == this.updatedAt);
}

class LessonProgressesCompanion extends UpdateCompanion<LessonProgress> {
  final Value<String> id;
  final Value<String> lessonId;
  final Value<String?> lastServerId;
  final Value<String> status;
  final Value<int> currentStepIndex;
  final Value<int> completedStepsCount;
  final Value<int> totalStepsCount;
  final Value<int> totalTimeSeconds;
  final Value<DateTime?> startedAt;
  final Value<DateTime?> completedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LessonProgressesCompanion({
    this.id = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.lastServerId = const Value.absent(),
    this.status = const Value.absent(),
    this.currentStepIndex = const Value.absent(),
    this.completedStepsCount = const Value.absent(),
    this.totalStepsCount = const Value.absent(),
    this.totalTimeSeconds = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LessonProgressesCompanion.insert({
    required String id,
    required String lessonId,
    this.lastServerId = const Value.absent(),
    this.status = const Value.absent(),
    this.currentStepIndex = const Value.absent(),
    this.completedStepsCount = const Value.absent(),
    required int totalStepsCount,
    this.totalTimeSeconds = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       lessonId = Value(lessonId),
       totalStepsCount = Value(totalStepsCount),
       updatedAt = Value(updatedAt);
  static Insertable<LessonProgress> custom({
    Expression<String>? id,
    Expression<String>? lessonId,
    Expression<String>? lastServerId,
    Expression<String>? status,
    Expression<int>? currentStepIndex,
    Expression<int>? completedStepsCount,
    Expression<int>? totalStepsCount,
    Expression<int>? totalTimeSeconds,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lessonId != null) 'lesson_id': lessonId,
      if (lastServerId != null) 'last_server_id': lastServerId,
      if (status != null) 'status': status,
      if (currentStepIndex != null) 'current_step_index': currentStepIndex,
      if (completedStepsCount != null)
        'completed_steps_count': completedStepsCount,
      if (totalStepsCount != null) 'total_steps_count': totalStepsCount,
      if (totalTimeSeconds != null) 'total_time_seconds': totalTimeSeconds,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LessonProgressesCompanion copyWith({
    Value<String>? id,
    Value<String>? lessonId,
    Value<String?>? lastServerId,
    Value<String>? status,
    Value<int>? currentStepIndex,
    Value<int>? completedStepsCount,
    Value<int>? totalStepsCount,
    Value<int>? totalTimeSeconds,
    Value<DateTime?>? startedAt,
    Value<DateTime?>? completedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LessonProgressesCompanion(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      lastServerId: lastServerId ?? this.lastServerId,
      status: status ?? this.status,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      completedStepsCount: completedStepsCount ?? this.completedStepsCount,
      totalStepsCount: totalStepsCount ?? this.totalStepsCount,
      totalTimeSeconds: totalTimeSeconds ?? this.totalTimeSeconds,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<String>(lessonId.value);
    }
    if (lastServerId.present) {
      map['last_server_id'] = Variable<String>(lastServerId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (currentStepIndex.present) {
      map['current_step_index'] = Variable<int>(currentStepIndex.value);
    }
    if (completedStepsCount.present) {
      map['completed_steps_count'] = Variable<int>(completedStepsCount.value);
    }
    if (totalStepsCount.present) {
      map['total_steps_count'] = Variable<int>(totalStepsCount.value);
    }
    if (totalTimeSeconds.present) {
      map['total_time_seconds'] = Variable<int>(totalTimeSeconds.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonProgressesCompanion(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('lastServerId: $lastServerId, ')
          ..write('status: $status, ')
          ..write('currentStepIndex: $currentStepIndex, ')
          ..write('completedStepsCount: $completedStepsCount, ')
          ..write('totalStepsCount: $totalStepsCount, ')
          ..write('totalTimeSeconds: $totalTimeSeconds, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StepAttemptsTable extends StepAttempts
    with TableInfo<$StepAttemptsTable, StepAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepAttemptsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _lessonProgressIdMeta = const VerificationMeta(
    'lessonProgressId',
  );
  @override
  late final GeneratedColumn<String> lessonProgressId = GeneratedColumn<String>(
    'lesson_progress_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepIdMeta = const VerificationMeta('stepId');
  @override
  late final GeneratedColumn<String> stepId = GeneratedColumn<String>(
    'step_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _executedCommandMeta = const VerificationMeta(
    'executedCommand',
  );
  @override
  late final GeneratedColumn<String> executedCommand = GeneratedColumn<String>(
    'executed_command',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passedMeta = const VerificationMeta('passed');
  @override
  late final GeneratedColumn<bool> passed = GeneratedColumn<bool>(
    'passed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("passed" IN (0, 1))',
    ),
  );
  static const VerificationMeta _hintsUsedMeta = const VerificationMeta(
    'hintsUsed',
  );
  @override
  late final GeneratedColumn<int> hintsUsed = GeneratedColumn<int>(
    'hints_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    lessonProgressId,
    stepId,
    executedCommand,
    passed,
    hintsUsed,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'step_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<StepAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lesson_progress_id')) {
      context.handle(
        _lessonProgressIdMeta,
        lessonProgressId.isAcceptableOrUnknown(
          data['lesson_progress_id']!,
          _lessonProgressIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lessonProgressIdMeta);
    }
    if (data.containsKey('step_id')) {
      context.handle(
        _stepIdMeta,
        stepId.isAcceptableOrUnknown(data['step_id']!, _stepIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIdMeta);
    }
    if (data.containsKey('executed_command')) {
      context.handle(
        _executedCommandMeta,
        executedCommand.isAcceptableOrUnknown(
          data['executed_command']!,
          _executedCommandMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_executedCommandMeta);
    }
    if (data.containsKey('passed')) {
      context.handle(
        _passedMeta,
        passed.isAcceptableOrUnknown(data['passed']!, _passedMeta),
      );
    } else if (isInserting) {
      context.missing(_passedMeta);
    }
    if (data.containsKey('hints_used')) {
      context.handle(
        _hintsUsedMeta,
        hintsUsed.isAcceptableOrUnknown(data['hints_used']!, _hintsUsedMeta),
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
  StepAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lessonProgressId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_progress_id'],
      )!,
      stepId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step_id'],
      )!,
      executedCommand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}executed_command'],
      )!,
      passed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}passed'],
      )!,
      hintsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hints_used'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StepAttemptsTable createAlias(String alias) {
    return $StepAttemptsTable(attachedDatabase, alias);
  }
}

class StepAttempt extends DataClass implements Insertable<StepAttempt> {
  final int id;
  final String lessonProgressId;
  final String stepId;
  final String executedCommand;
  final bool passed;
  final int hintsUsed;
  final DateTime createdAt;
  const StepAttempt({
    required this.id,
    required this.lessonProgressId,
    required this.stepId,
    required this.executedCommand,
    required this.passed,
    required this.hintsUsed,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lesson_progress_id'] = Variable<String>(lessonProgressId);
    map['step_id'] = Variable<String>(stepId);
    map['executed_command'] = Variable<String>(executedCommand);
    map['passed'] = Variable<bool>(passed);
    map['hints_used'] = Variable<int>(hintsUsed);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StepAttemptsCompanion toCompanion(bool nullToAbsent) {
    return StepAttemptsCompanion(
      id: Value(id),
      lessonProgressId: Value(lessonProgressId),
      stepId: Value(stepId),
      executedCommand: Value(executedCommand),
      passed: Value(passed),
      hintsUsed: Value(hintsUsed),
      createdAt: Value(createdAt),
    );
  }

  factory StepAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepAttempt(
      id: serializer.fromJson<int>(json['id']),
      lessonProgressId: serializer.fromJson<String>(json['lessonProgressId']),
      stepId: serializer.fromJson<String>(json['stepId']),
      executedCommand: serializer.fromJson<String>(json['executedCommand']),
      passed: serializer.fromJson<bool>(json['passed']),
      hintsUsed: serializer.fromJson<int>(json['hintsUsed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lessonProgressId': serializer.toJson<String>(lessonProgressId),
      'stepId': serializer.toJson<String>(stepId),
      'executedCommand': serializer.toJson<String>(executedCommand),
      'passed': serializer.toJson<bool>(passed),
      'hintsUsed': serializer.toJson<int>(hintsUsed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StepAttempt copyWith({
    int? id,
    String? lessonProgressId,
    String? stepId,
    String? executedCommand,
    bool? passed,
    int? hintsUsed,
    DateTime? createdAt,
  }) => StepAttempt(
    id: id ?? this.id,
    lessonProgressId: lessonProgressId ?? this.lessonProgressId,
    stepId: stepId ?? this.stepId,
    executedCommand: executedCommand ?? this.executedCommand,
    passed: passed ?? this.passed,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    createdAt: createdAt ?? this.createdAt,
  );
  StepAttempt copyWithCompanion(StepAttemptsCompanion data) {
    return StepAttempt(
      id: data.id.present ? data.id.value : this.id,
      lessonProgressId: data.lessonProgressId.present
          ? data.lessonProgressId.value
          : this.lessonProgressId,
      stepId: data.stepId.present ? data.stepId.value : this.stepId,
      executedCommand: data.executedCommand.present
          ? data.executedCommand.value
          : this.executedCommand,
      passed: data.passed.present ? data.passed.value : this.passed,
      hintsUsed: data.hintsUsed.present ? data.hintsUsed.value : this.hintsUsed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepAttempt(')
          ..write('id: $id, ')
          ..write('lessonProgressId: $lessonProgressId, ')
          ..write('stepId: $stepId, ')
          ..write('executedCommand: $executedCommand, ')
          ..write('passed: $passed, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lessonProgressId,
    stepId,
    executedCommand,
    passed,
    hintsUsed,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepAttempt &&
          other.id == this.id &&
          other.lessonProgressId == this.lessonProgressId &&
          other.stepId == this.stepId &&
          other.executedCommand == this.executedCommand &&
          other.passed == this.passed &&
          other.hintsUsed == this.hintsUsed &&
          other.createdAt == this.createdAt);
}

class StepAttemptsCompanion extends UpdateCompanion<StepAttempt> {
  final Value<int> id;
  final Value<String> lessonProgressId;
  final Value<String> stepId;
  final Value<String> executedCommand;
  final Value<bool> passed;
  final Value<int> hintsUsed;
  final Value<DateTime> createdAt;
  const StepAttemptsCompanion({
    this.id = const Value.absent(),
    this.lessonProgressId = const Value.absent(),
    this.stepId = const Value.absent(),
    this.executedCommand = const Value.absent(),
    this.passed = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StepAttemptsCompanion.insert({
    this.id = const Value.absent(),
    required String lessonProgressId,
    required String stepId,
    required String executedCommand,
    required bool passed,
    this.hintsUsed = const Value.absent(),
    required DateTime createdAt,
  }) : lessonProgressId = Value(lessonProgressId),
       stepId = Value(stepId),
       executedCommand = Value(executedCommand),
       passed = Value(passed),
       createdAt = Value(createdAt);
  static Insertable<StepAttempt> custom({
    Expression<int>? id,
    Expression<String>? lessonProgressId,
    Expression<String>? stepId,
    Expression<String>? executedCommand,
    Expression<bool>? passed,
    Expression<int>? hintsUsed,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lessonProgressId != null) 'lesson_progress_id': lessonProgressId,
      if (stepId != null) 'step_id': stepId,
      if (executedCommand != null) 'executed_command': executedCommand,
      if (passed != null) 'passed': passed,
      if (hintsUsed != null) 'hints_used': hintsUsed,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StepAttemptsCompanion copyWith({
    Value<int>? id,
    Value<String>? lessonProgressId,
    Value<String>? stepId,
    Value<String>? executedCommand,
    Value<bool>? passed,
    Value<int>? hintsUsed,
    Value<DateTime>? createdAt,
  }) {
    return StepAttemptsCompanion(
      id: id ?? this.id,
      lessonProgressId: lessonProgressId ?? this.lessonProgressId,
      stepId: stepId ?? this.stepId,
      executedCommand: executedCommand ?? this.executedCommand,
      passed: passed ?? this.passed,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lessonProgressId.present) {
      map['lesson_progress_id'] = Variable<String>(lessonProgressId.value);
    }
    if (stepId.present) {
      map['step_id'] = Variable<String>(stepId.value);
    }
    if (executedCommand.present) {
      map['executed_command'] = Variable<String>(executedCommand.value);
    }
    if (passed.present) {
      map['passed'] = Variable<bool>(passed.value);
    }
    if (hintsUsed.present) {
      map['hints_used'] = Variable<int>(hintsUsed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('lessonProgressId: $lessonProgressId, ')
          ..write('stepId: $stepId, ')
          ..write('executedCommand: $executedCommand, ')
          ..write('passed: $passed, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CommandBookmarksTable extends CommandBookmarks
    with TableInfo<$CommandBookmarksTable, CommandBookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommandBookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commandMeta = const VerificationMeta(
    'command',
  );
  @override
  late final GeneratedColumn<String> command = GeneratedColumn<String>(
    'command',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _sourceLessonIdMeta = const VerificationMeta(
    'sourceLessonId',
  );
  @override
  late final GeneratedColumn<String> sourceLessonId = GeneratedColumn<String>(
    'source_lesson_id',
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
    command,
    description,
    sourceLessonId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'command_bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommandBookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('command')) {
      context.handle(
        _commandMeta,
        command.isAcceptableOrUnknown(data['command']!, _commandMeta),
      );
    } else if (isInserting) {
      context.missing(_commandMeta);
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
    if (data.containsKey('source_lesson_id')) {
      context.handle(
        _sourceLessonIdMeta,
        sourceLessonId.isAcceptableOrUnknown(
          data['source_lesson_id']!,
          _sourceLessonIdMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommandBookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommandBookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      command: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      sourceLessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_lesson_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CommandBookmarksTable createAlias(String alias) {
    return $CommandBookmarksTable(attachedDatabase, alias);
  }
}

class CommandBookmark extends DataClass implements Insertable<CommandBookmark> {
  final String id;
  final String command;
  final String description;
  final String? sourceLessonId;
  final DateTime createdAt;
  const CommandBookmark({
    required this.id,
    required this.command,
    required this.description,
    this.sourceLessonId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['command'] = Variable<String>(command);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || sourceLessonId != null) {
      map['source_lesson_id'] = Variable<String>(sourceLessonId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CommandBookmarksCompanion toCompanion(bool nullToAbsent) {
    return CommandBookmarksCompanion(
      id: Value(id),
      command: Value(command),
      description: Value(description),
      sourceLessonId: sourceLessonId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceLessonId),
      createdAt: Value(createdAt),
    );
  }

  factory CommandBookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommandBookmark(
      id: serializer.fromJson<String>(json['id']),
      command: serializer.fromJson<String>(json['command']),
      description: serializer.fromJson<String>(json['description']),
      sourceLessonId: serializer.fromJson<String?>(json['sourceLessonId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'command': serializer.toJson<String>(command),
      'description': serializer.toJson<String>(description),
      'sourceLessonId': serializer.toJson<String?>(sourceLessonId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CommandBookmark copyWith({
    String? id,
    String? command,
    String? description,
    Value<String?> sourceLessonId = const Value.absent(),
    DateTime? createdAt,
  }) => CommandBookmark(
    id: id ?? this.id,
    command: command ?? this.command,
    description: description ?? this.description,
    sourceLessonId: sourceLessonId.present
        ? sourceLessonId.value
        : this.sourceLessonId,
    createdAt: createdAt ?? this.createdAt,
  );
  CommandBookmark copyWithCompanion(CommandBookmarksCompanion data) {
    return CommandBookmark(
      id: data.id.present ? data.id.value : this.id,
      command: data.command.present ? data.command.value : this.command,
      description: data.description.present
          ? data.description.value
          : this.description,
      sourceLessonId: data.sourceLessonId.present
          ? data.sourceLessonId.value
          : this.sourceLessonId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommandBookmark(')
          ..write('id: $id, ')
          ..write('command: $command, ')
          ..write('description: $description, ')
          ..write('sourceLessonId: $sourceLessonId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, command, description, sourceLessonId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommandBookmark &&
          other.id == this.id &&
          other.command == this.command &&
          other.description == this.description &&
          other.sourceLessonId == this.sourceLessonId &&
          other.createdAt == this.createdAt);
}

class CommandBookmarksCompanion extends UpdateCompanion<CommandBookmark> {
  final Value<String> id;
  final Value<String> command;
  final Value<String> description;
  final Value<String?> sourceLessonId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CommandBookmarksCompanion({
    this.id = const Value.absent(),
    this.command = const Value.absent(),
    this.description = const Value.absent(),
    this.sourceLessonId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommandBookmarksCompanion.insert({
    required String id,
    required String command,
    required String description,
    this.sourceLessonId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       command = Value(command),
       description = Value(description),
       createdAt = Value(createdAt);
  static Insertable<CommandBookmark> custom({
    Expression<String>? id,
    Expression<String>? command,
    Expression<String>? description,
    Expression<String>? sourceLessonId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (command != null) 'command': command,
      if (description != null) 'description': description,
      if (sourceLessonId != null) 'source_lesson_id': sourceLessonId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommandBookmarksCompanion copyWith({
    Value<String>? id,
    Value<String>? command,
    Value<String>? description,
    Value<String?>? sourceLessonId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CommandBookmarksCompanion(
      id: id ?? this.id,
      command: command ?? this.command,
      description: description ?? this.description,
      sourceLessonId: sourceLessonId ?? this.sourceLessonId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (command.present) {
      map['command'] = Variable<String>(command.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (sourceLessonId.present) {
      map['source_lesson_id'] = Variable<String>(sourceLessonId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommandBookmarksCompanion(')
          ..write('id: $id, ')
          ..write('command: $command, ')
          ..write('description: $description, ')
          ..write('sourceLessonId: $sourceLessonId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ServerProfilesTable serverProfiles = $ServerProfilesTable(this);
  late final $SshKeysTable sshKeys = $SshKeysTable(this);
  late final $KnownHostsTable knownHosts = $KnownHostsTable(this);
  late final $LessonProgressesTable lessonProgresses = $LessonProgressesTable(
    this,
  );
  late final $StepAttemptsTable stepAttempts = $StepAttemptsTable(this);
  late final $CommandBookmarksTable commandBookmarks = $CommandBookmarksTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    serverProfiles,
    sshKeys,
    knownHosts,
    lessonProgresses,
    stepAttempts,
    commandBookmarks,
  ];
}

typedef $$ServerProfilesTableCreateCompanionBuilder =
    ServerProfilesCompanion Function({
      required String id,
      required String name,
      required String host,
      Value<int> port,
      required String username,
      required String authType,
      Value<String?> sshKeyId,
      Value<String?> passwordSecretRef,
      Value<String?> detectedOs,
      Value<String?> detectedShell,
      Value<DateTime?> lastConnectedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ServerProfilesTableUpdateCompanionBuilder =
    ServerProfilesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> host,
      Value<int> port,
      Value<String> username,
      Value<String> authType,
      Value<String?> sshKeyId,
      Value<String?> passwordSecretRef,
      Value<String?> detectedOs,
      Value<String?> detectedShell,
      Value<DateTime?> lastConnectedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ServerProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ServerProfilesTable> {
  $$ServerProfilesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authType => $composableBuilder(
    column: $table.authType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sshKeyId => $composableBuilder(
    column: $table.sshKeyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordSecretRef => $composableBuilder(
    column: $table.passwordSecretRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detectedOs => $composableBuilder(
    column: $table.detectedOs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detectedShell => $composableBuilder(
    column: $table.detectedShell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastConnectedAt => $composableBuilder(
    column: $table.lastConnectedAt,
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
}

class $$ServerProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ServerProfilesTable> {
  $$ServerProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get port => $composableBuilder(
    column: $table.port,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authType => $composableBuilder(
    column: $table.authType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sshKeyId => $composableBuilder(
    column: $table.sshKeyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordSecretRef => $composableBuilder(
    column: $table.passwordSecretRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detectedOs => $composableBuilder(
    column: $table.detectedOs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detectedShell => $composableBuilder(
    column: $table.detectedShell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastConnectedAt => $composableBuilder(
    column: $table.lastConnectedAt,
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
}

class $$ServerProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ServerProfilesTable> {
  $$ServerProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get host =>
      $composableBuilder(column: $table.host, builder: (column) => column);

  GeneratedColumn<int> get port =>
      $composableBuilder(column: $table.port, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get authType =>
      $composableBuilder(column: $table.authType, builder: (column) => column);

  GeneratedColumn<String> get sshKeyId =>
      $composableBuilder(column: $table.sshKeyId, builder: (column) => column);

  GeneratedColumn<String> get passwordSecretRef => $composableBuilder(
    column: $table.passwordSecretRef,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detectedOs => $composableBuilder(
    column: $table.detectedOs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detectedShell => $composableBuilder(
    column: $table.detectedShell,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastConnectedAt => $composableBuilder(
    column: $table.lastConnectedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ServerProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ServerProfilesTable,
          ServerProfile,
          $$ServerProfilesTableFilterComposer,
          $$ServerProfilesTableOrderingComposer,
          $$ServerProfilesTableAnnotationComposer,
          $$ServerProfilesTableCreateCompanionBuilder,
          $$ServerProfilesTableUpdateCompanionBuilder,
          (
            ServerProfile,
            BaseReferences<_$AppDatabase, $ServerProfilesTable, ServerProfile>,
          ),
          ServerProfile,
          PrefetchHooks Function()
        > {
  $$ServerProfilesTableTableManager(
    _$AppDatabase db,
    $ServerProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServerProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServerProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServerProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> host = const Value.absent(),
                Value<int> port = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> authType = const Value.absent(),
                Value<String?> sshKeyId = const Value.absent(),
                Value<String?> passwordSecretRef = const Value.absent(),
                Value<String?> detectedOs = const Value.absent(),
                Value<String?> detectedShell = const Value.absent(),
                Value<DateTime?> lastConnectedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServerProfilesCompanion(
                id: id,
                name: name,
                host: host,
                port: port,
                username: username,
                authType: authType,
                sshKeyId: sshKeyId,
                passwordSecretRef: passwordSecretRef,
                detectedOs: detectedOs,
                detectedShell: detectedShell,
                lastConnectedAt: lastConnectedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String host,
                Value<int> port = const Value.absent(),
                required String username,
                required String authType,
                Value<String?> sshKeyId = const Value.absent(),
                Value<String?> passwordSecretRef = const Value.absent(),
                Value<String?> detectedOs = const Value.absent(),
                Value<String?> detectedShell = const Value.absent(),
                Value<DateTime?> lastConnectedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ServerProfilesCompanion.insert(
                id: id,
                name: name,
                host: host,
                port: port,
                username: username,
                authType: authType,
                sshKeyId: sshKeyId,
                passwordSecretRef: passwordSecretRef,
                detectedOs: detectedOs,
                detectedShell: detectedShell,
                lastConnectedAt: lastConnectedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServerProfilesTable, ServerProfile>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ServerProfilesTable,
                    ServerProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ServerProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ServerProfilesTable,
      ServerProfile,
      $$ServerProfilesTableFilterComposer,
      $$ServerProfilesTableOrderingComposer,
      $$ServerProfilesTableAnnotationComposer,
      $$ServerProfilesTableCreateCompanionBuilder,
      $$ServerProfilesTableUpdateCompanionBuilder,
      (
        ServerProfile,
        BaseReferences<_$AppDatabase, $ServerProfilesTable, ServerProfile>,
      ),
      ServerProfile,
      PrefetchHooks Function()
    >;
typedef $$SshKeysTableCreateCompanionBuilder = SshKeysCompanion Function({
  required String id,
  required String name,
  required String keyType,
  required String publicKey,
  required String fingerprint,
  required String privateKeySecretRef,
  Value<bool> hasPassphrase,
  Value<String?> passphraseSecretRef,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$SshKeysTableUpdateCompanionBuilder = SshKeysCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> keyType,
  Value<String> publicKey,
  Value<String> fingerprint,
  Value<String> privateKeySecretRef,
  Value<bool> hasPassphrase,
  Value<String?> passphraseSecretRef,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$SshKeysTableFilterComposer
    extends Composer<_$AppDatabase, $SshKeysTable> {
  $$SshKeysTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyType => $composableBuilder(
    column: $table.keyType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get privateKeySecretRef => $composableBuilder(
    column: $table.privateKeySecretRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasPassphrase => $composableBuilder(
    column: $table.hasPassphrase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passphraseSecretRef => $composableBuilder(
    column: $table.passphraseSecretRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SshKeysTableOrderingComposer
    extends Composer<_$AppDatabase, $SshKeysTable> {
  $$SshKeysTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyType => $composableBuilder(
    column: $table.keyType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicKey => $composableBuilder(
    column: $table.publicKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get privateKeySecretRef => $composableBuilder(
    column: $table.privateKeySecretRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasPassphrase => $composableBuilder(
    column: $table.hasPassphrase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passphraseSecretRef => $composableBuilder(
    column: $table.passphraseSecretRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SshKeysTableAnnotationComposer
    extends Composer<_$AppDatabase, $SshKeysTable> {
  $$SshKeysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get keyType =>
      $composableBuilder(column: $table.keyType, builder: (column) => column);

  GeneratedColumn<String> get publicKey =>
      $composableBuilder(column: $table.publicKey, builder: (column) => column);

  GeneratedColumn<String> get fingerprint => $composableBuilder(
    column: $table.fingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get privateKeySecretRef => $composableBuilder(
    column: $table.privateKeySecretRef,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasPassphrase => $composableBuilder(
    column: $table.hasPassphrase,
    builder: (column) => column,
  );

  GeneratedColumn<String> get passphraseSecretRef => $composableBuilder(
    column: $table.passphraseSecretRef,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SshKeysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SshKeysTable,
          SshKey,
          $$SshKeysTableFilterComposer,
          $$SshKeysTableOrderingComposer,
          $$SshKeysTableAnnotationComposer,
          $$SshKeysTableCreateCompanionBuilder,
          $$SshKeysTableUpdateCompanionBuilder,
          (SshKey, BaseReferences<_$AppDatabase, $SshKeysTable, SshKey>),
          SshKey,
          PrefetchHooks Function()
        > {
  $$SshKeysTableTableManager(_$AppDatabase db, $SshKeysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SshKeysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SshKeysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SshKeysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> keyType = const Value.absent(),
                Value<String> publicKey = const Value.absent(),
                Value<String> fingerprint = const Value.absent(),
                Value<String> privateKeySecretRef = const Value.absent(),
                Value<bool> hasPassphrase = const Value.absent(),
                Value<String?> passphraseSecretRef = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SshKeysCompanion(
                id: id,
                name: name,
                keyType: keyType,
                publicKey: publicKey,
                fingerprint: fingerprint,
                privateKeySecretRef: privateKeySecretRef,
                hasPassphrase: hasPassphrase,
                passphraseSecretRef: passphraseSecretRef,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String keyType,
                required String publicKey,
                required String fingerprint,
                required String privateKeySecretRef,
                Value<bool> hasPassphrase = const Value.absent(),
                Value<String?> passphraseSecretRef = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SshKeysCompanion.insert(
                id: id,
                name: name,
                keyType: keyType,
                publicKey: publicKey,
                fingerprint: fingerprint,
                privateKeySecretRef: privateKeySecretRef,
                hasPassphrase: hasPassphrase,
                passphraseSecretRef: passphraseSecretRef,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SshKeysTable, SshKey>(table),
                  BaseReferences<_$AppDatabase, $SshKeysTable, SshKey>(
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

typedef $$SshKeysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SshKeysTable,
      SshKey,
      $$SshKeysTableFilterComposer,
      $$SshKeysTableOrderingComposer,
      $$SshKeysTableAnnotationComposer,
      $$SshKeysTableCreateCompanionBuilder,
      $$SshKeysTableUpdateCompanionBuilder,
      (SshKey, BaseReferences<_$AppDatabase, $SshKeysTable, SshKey>),
      SshKey,
      PrefetchHooks Function()
    >;
typedef $$KnownHostsTableCreateCompanionBuilder = KnownHostsCompanion Function({
  required String hostPort,
  required String keyType,
  required String fingerprintSha256,
  required DateTime trustedAt,
  Value<int> rowid,
});
typedef $$KnownHostsTableUpdateCompanionBuilder = KnownHostsCompanion Function({
  Value<String> hostPort,
  Value<String> keyType,
  Value<String> fingerprintSha256,
  Value<DateTime> trustedAt,
  Value<int> rowid,
});

class $$KnownHostsTableFilterComposer
    extends Composer<_$AppDatabase, $KnownHostsTable> {
  $$KnownHostsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get hostPort => $composableBuilder(
    column: $table.hostPort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keyType => $composableBuilder(
    column: $table.keyType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fingerprintSha256 => $composableBuilder(
    column: $table.fingerprintSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get trustedAt => $composableBuilder(
    column: $table.trustedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KnownHostsTableOrderingComposer
    extends Composer<_$AppDatabase, $KnownHostsTable> {
  $$KnownHostsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get hostPort => $composableBuilder(
    column: $table.hostPort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keyType => $composableBuilder(
    column: $table.keyType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fingerprintSha256 => $composableBuilder(
    column: $table.fingerprintSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get trustedAt => $composableBuilder(
    column: $table.trustedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KnownHostsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KnownHostsTable> {
  $$KnownHostsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get hostPort =>
      $composableBuilder(column: $table.hostPort, builder: (column) => column);

  GeneratedColumn<String> get keyType =>
      $composableBuilder(column: $table.keyType, builder: (column) => column);

  GeneratedColumn<String> get fingerprintSha256 => $composableBuilder(
    column: $table.fingerprintSha256,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get trustedAt =>
      $composableBuilder(column: $table.trustedAt, builder: (column) => column);
}

class $$KnownHostsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KnownHostsTable,
          KnownHost,
          $$KnownHostsTableFilterComposer,
          $$KnownHostsTableOrderingComposer,
          $$KnownHostsTableAnnotationComposer,
          $$KnownHostsTableCreateCompanionBuilder,
          $$KnownHostsTableUpdateCompanionBuilder,
          (
            KnownHost,
            BaseReferences<_$AppDatabase, $KnownHostsTable, KnownHost>,
          ),
          KnownHost,
          PrefetchHooks Function()
        > {
  $$KnownHostsTableTableManager(_$AppDatabase db, $KnownHostsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KnownHostsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KnownHostsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KnownHostsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hostPort = const Value.absent(),
                Value<String> keyType = const Value.absent(),
                Value<String> fingerprintSha256 = const Value.absent(),
                Value<DateTime> trustedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KnownHostsCompanion(
                hostPort: hostPort,
                keyType: keyType,
                fingerprintSha256: fingerprintSha256,
                trustedAt: trustedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String hostPort,
                required String keyType,
                required String fingerprintSha256,
                required DateTime trustedAt,
                Value<int> rowid = const Value.absent(),
              }) => KnownHostsCompanion.insert(
                hostPort: hostPort,
                keyType: keyType,
                fingerprintSha256: fingerprintSha256,
                trustedAt: trustedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KnownHostsTable, KnownHost>(table),
                  BaseReferences<_$AppDatabase, $KnownHostsTable, KnownHost>(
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

typedef $$KnownHostsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KnownHostsTable,
      KnownHost,
      $$KnownHostsTableFilterComposer,
      $$KnownHostsTableOrderingComposer,
      $$KnownHostsTableAnnotationComposer,
      $$KnownHostsTableCreateCompanionBuilder,
      $$KnownHostsTableUpdateCompanionBuilder,
      (KnownHost, BaseReferences<_$AppDatabase, $KnownHostsTable, KnownHost>),
      KnownHost,
      PrefetchHooks Function()
    >;
typedef $$LessonProgressesTableCreateCompanionBuilder =
    LessonProgressesCompanion Function({
      required String id,
      required String lessonId,
      Value<String?> lastServerId,
      Value<String> status,
      Value<int> currentStepIndex,
      Value<int> completedStepsCount,
      required int totalStepsCount,
      Value<int> totalTimeSeconds,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LessonProgressesTableUpdateCompanionBuilder =
    LessonProgressesCompanion Function({
      Value<String> id,
      Value<String> lessonId,
      Value<String?> lastServerId,
      Value<String> status,
      Value<int> currentStepIndex,
      Value<int> completedStepsCount,
      Value<int> totalStepsCount,
      Value<int> totalTimeSeconds,
      Value<DateTime?> startedAt,
      Value<DateTime?> completedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LessonProgressesTableFilterComposer
    extends Composer<_$AppDatabase, $LessonProgressesTable> {
  $$LessonProgressesTableFilterComposer({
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

  ColumnFilters<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastServerId => $composableBuilder(
    column: $table.lastServerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStepIndex => $composableBuilder(
    column: $table.currentStepIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedStepsCount => $composableBuilder(
    column: $table.completedStepsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalStepsCount => $composableBuilder(
    column: $table.totalStepsCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTimeSeconds => $composableBuilder(
    column: $table.totalTimeSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LessonProgressesTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonProgressesTable> {
  $$LessonProgressesTableOrderingComposer({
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

  ColumnOrderings<String> get lessonId => $composableBuilder(
    column: $table.lessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastServerId => $composableBuilder(
    column: $table.lastServerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStepIndex => $composableBuilder(
    column: $table.currentStepIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedStepsCount => $composableBuilder(
    column: $table.completedStepsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalStepsCount => $composableBuilder(
    column: $table.totalStepsCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTimeSeconds => $composableBuilder(
    column: $table.totalTimeSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonProgressesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonProgressesTable> {
  $$LessonProgressesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lessonId =>
      $composableBuilder(column: $table.lessonId, builder: (column) => column);

  GeneratedColumn<String> get lastServerId => $composableBuilder(
    column: $table.lastServerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get currentStepIndex => $composableBuilder(
    column: $table.currentStepIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completedStepsCount => $composableBuilder(
    column: $table.completedStepsCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalStepsCount => $composableBuilder(
    column: $table.totalStepsCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalTimeSeconds => $composableBuilder(
    column: $table.totalTimeSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LessonProgressesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonProgressesTable,
          LessonProgress,
          $$LessonProgressesTableFilterComposer,
          $$LessonProgressesTableOrderingComposer,
          $$LessonProgressesTableAnnotationComposer,
          $$LessonProgressesTableCreateCompanionBuilder,
          $$LessonProgressesTableUpdateCompanionBuilder,
          (
            LessonProgress,
            BaseReferences<
              _$AppDatabase,
              $LessonProgressesTable,
              LessonProgress
            >,
          ),
          LessonProgress,
          PrefetchHooks Function()
        > {
  $$LessonProgressesTableTableManager(
    _$AppDatabase db,
    $LessonProgressesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonProgressesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonProgressesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonProgressesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> lessonId = const Value.absent(),
                Value<String?> lastServerId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> currentStepIndex = const Value.absent(),
                Value<int> completedStepsCount = const Value.absent(),
                Value<int> totalStepsCount = const Value.absent(),
                Value<int> totalTimeSeconds = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressesCompanion(
                id: id,
                lessonId: lessonId,
                lastServerId: lastServerId,
                status: status,
                currentStepIndex: currentStepIndex,
                completedStepsCount: completedStepsCount,
                totalStepsCount: totalStepsCount,
                totalTimeSeconds: totalTimeSeconds,
                startedAt: startedAt,
                completedAt: completedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String lessonId,
                Value<String?> lastServerId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> currentStepIndex = const Value.absent(),
                Value<int> completedStepsCount = const Value.absent(),
                required int totalStepsCount,
                Value<int> totalTimeSeconds = const Value.absent(),
                Value<DateTime?> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LessonProgressesCompanion.insert(
                id: id,
                lessonId: lessonId,
                lastServerId: lastServerId,
                status: status,
                currentStepIndex: currentStepIndex,
                completedStepsCount: completedStepsCount,
                totalStepsCount: totalStepsCount,
                totalTimeSeconds: totalTimeSeconds,
                startedAt: startedAt,
                completedAt: completedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonProgressesTable, LessonProgress>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LessonProgressesTable,
                    LessonProgress
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LessonProgressesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonProgressesTable,
      LessonProgress,
      $$LessonProgressesTableFilterComposer,
      $$LessonProgressesTableOrderingComposer,
      $$LessonProgressesTableAnnotationComposer,
      $$LessonProgressesTableCreateCompanionBuilder,
      $$LessonProgressesTableUpdateCompanionBuilder,
      (
        LessonProgress,
        BaseReferences<_$AppDatabase, $LessonProgressesTable, LessonProgress>,
      ),
      LessonProgress,
      PrefetchHooks Function()
    >;
typedef $$StepAttemptsTableCreateCompanionBuilder =
    StepAttemptsCompanion Function({
      Value<int> id,
      required String lessonProgressId,
      required String stepId,
      required String executedCommand,
      required bool passed,
      Value<int> hintsUsed,
      required DateTime createdAt,
    });
typedef $$StepAttemptsTableUpdateCompanionBuilder =
    StepAttemptsCompanion Function({
      Value<int> id,
      Value<String> lessonProgressId,
      Value<String> stepId,
      Value<String> executedCommand,
      Value<bool> passed,
      Value<int> hintsUsed,
      Value<DateTime> createdAt,
    });

class $$StepAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $StepAttemptsTable> {
  $$StepAttemptsTableFilterComposer({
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

  ColumnFilters<String> get lessonProgressId => $composableBuilder(
    column: $table.lessonProgressId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stepId => $composableBuilder(
    column: $table.stepId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get executedCommand => $composableBuilder(
    column: $table.executedCommand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StepAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $StepAttemptsTable> {
  $$StepAttemptsTableOrderingComposer({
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

  ColumnOrderings<String> get lessonProgressId => $composableBuilder(
    column: $table.lessonProgressId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stepId => $composableBuilder(
    column: $table.stepId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get executedCommand => $composableBuilder(
    column: $table.executedCommand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StepAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StepAttemptsTable> {
  $$StepAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get lessonProgressId => $composableBuilder(
    column: $table.lessonProgressId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stepId =>
      $composableBuilder(column: $table.stepId, builder: (column) => column);

  GeneratedColumn<String> get executedCommand => $composableBuilder(
    column: $table.executedCommand,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get passed =>
      $composableBuilder(column: $table.passed, builder: (column) => column);

  GeneratedColumn<int> get hintsUsed =>
      $composableBuilder(column: $table.hintsUsed, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$StepAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StepAttemptsTable,
          StepAttempt,
          $$StepAttemptsTableFilterComposer,
          $$StepAttemptsTableOrderingComposer,
          $$StepAttemptsTableAnnotationComposer,
          $$StepAttemptsTableCreateCompanionBuilder,
          $$StepAttemptsTableUpdateCompanionBuilder,
          (
            StepAttempt,
            BaseReferences<_$AppDatabase, $StepAttemptsTable, StepAttempt>,
          ),
          StepAttempt,
          PrefetchHooks Function()
        > {
  $$StepAttemptsTableTableManager(_$AppDatabase db, $StepAttemptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StepAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StepAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StepAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> lessonProgressId = const Value.absent(),
                Value<String> stepId = const Value.absent(),
                Value<String> executedCommand = const Value.absent(),
                Value<bool> passed = const Value.absent(),
                Value<int> hintsUsed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StepAttemptsCompanion(
                id: id,
                lessonProgressId: lessonProgressId,
                stepId: stepId,
                executedCommand: executedCommand,
                passed: passed,
                hintsUsed: hintsUsed,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String lessonProgressId,
                required String stepId,
                required String executedCommand,
                required bool passed,
                Value<int> hintsUsed = const Value.absent(),
                required DateTime createdAt,
              }) => StepAttemptsCompanion.insert(
                id: id,
                lessonProgressId: lessonProgressId,
                stepId: stepId,
                executedCommand: executedCommand,
                passed: passed,
                hintsUsed: hintsUsed,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StepAttemptsTable, StepAttempt>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $StepAttemptsTable,
                    StepAttempt
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StepAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StepAttemptsTable,
      StepAttempt,
      $$StepAttemptsTableFilterComposer,
      $$StepAttemptsTableOrderingComposer,
      $$StepAttemptsTableAnnotationComposer,
      $$StepAttemptsTableCreateCompanionBuilder,
      $$StepAttemptsTableUpdateCompanionBuilder,
      (
        StepAttempt,
        BaseReferences<_$AppDatabase, $StepAttemptsTable, StepAttempt>,
      ),
      StepAttempt,
      PrefetchHooks Function()
    >;
typedef $$CommandBookmarksTableCreateCompanionBuilder =
    CommandBookmarksCompanion Function({
      required String id,
      required String command,
      required String description,
      Value<String?> sourceLessonId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$CommandBookmarksTableUpdateCompanionBuilder =
    CommandBookmarksCompanion Function({
      Value<String> id,
      Value<String> command,
      Value<String> description,
      Value<String?> sourceLessonId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$CommandBookmarksTableFilterComposer
    extends Composer<_$AppDatabase, $CommandBookmarksTable> {
  $$CommandBookmarksTableFilterComposer({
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

  ColumnFilters<String> get command => $composableBuilder(
    column: $table.command,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceLessonId => $composableBuilder(
    column: $table.sourceLessonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommandBookmarksTableOrderingComposer
    extends Composer<_$AppDatabase, $CommandBookmarksTable> {
  $$CommandBookmarksTableOrderingComposer({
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

  ColumnOrderings<String> get command => $composableBuilder(
    column: $table.command,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceLessonId => $composableBuilder(
    column: $table.sourceLessonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommandBookmarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommandBookmarksTable> {
  $$CommandBookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get command =>
      $composableBuilder(column: $table.command, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceLessonId => $composableBuilder(
    column: $table.sourceLessonId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CommandBookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommandBookmarksTable,
          CommandBookmark,
          $$CommandBookmarksTableFilterComposer,
          $$CommandBookmarksTableOrderingComposer,
          $$CommandBookmarksTableAnnotationComposer,
          $$CommandBookmarksTableCreateCompanionBuilder,
          $$CommandBookmarksTableUpdateCompanionBuilder,
          (
            CommandBookmark,
            BaseReferences<
              _$AppDatabase,
              $CommandBookmarksTable,
              CommandBookmark
            >,
          ),
          CommandBookmark,
          PrefetchHooks Function()
        > {
  $$CommandBookmarksTableTableManager(
    _$AppDatabase db,
    $CommandBookmarksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommandBookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommandBookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommandBookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> command = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> sourceLessonId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommandBookmarksCompanion(
                id: id,
                command: command,
                description: description,
                sourceLessonId: sourceLessonId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String command,
                required String description,
                Value<String?> sourceLessonId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CommandBookmarksCompanion.insert(
                id: id,
                command: command,
                description: description,
                sourceLessonId: sourceLessonId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommandBookmarksTable, CommandBookmark>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CommandBookmarksTable,
                    CommandBookmark
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommandBookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommandBookmarksTable,
      CommandBookmark,
      $$CommandBookmarksTableFilterComposer,
      $$CommandBookmarksTableOrderingComposer,
      $$CommandBookmarksTableAnnotationComposer,
      $$CommandBookmarksTableCreateCompanionBuilder,
      $$CommandBookmarksTableUpdateCompanionBuilder,
      (
        CommandBookmark,
        BaseReferences<_$AppDatabase, $CommandBookmarksTable, CommandBookmark>,
      ),
      CommandBookmark,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ServerProfilesTableTableManager get serverProfiles =>
      $$ServerProfilesTableTableManager(_db, _db.serverProfiles);
  $$SshKeysTableTableManager get sshKeys =>
      $$SshKeysTableTableManager(_db, _db.sshKeys);
  $$KnownHostsTableTableManager get knownHosts =>
      $$KnownHostsTableTableManager(_db, _db.knownHosts);
  $$LessonProgressesTableTableManager get lessonProgresses =>
      $$LessonProgressesTableTableManager(_db, _db.lessonProgresses);
  $$StepAttemptsTableTableManager get stepAttempts =>
      $$StepAttemptsTableTableManager(_db, _db.stepAttempts);
  $$CommandBookmarksTableTableManager get commandBookmarks =>
      $$CommandBookmarksTableTableManager(_db, _db.commandBookmarks);
}
