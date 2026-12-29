import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:termlab/core/ssh/dartssh2_transport.dart';

part 'app_database.g.dart';

class ServerProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get host => text()();
  IntColumn get port => integer().withDefault(const Constant(22))();
  TextColumn get username => text()();
  TextColumn get authType => text()(); // password | private_key | password_prompt
  TextColumn get sshKeyId => text().nullable()();
  TextColumn get passwordSecretRef => text().nullable()();
  TextColumn get detectedOs => text().nullable()();
  TextColumn get detectedShell => text().nullable()();
  DateTimeColumn get lastConnectedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SshKeys extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get keyType => text()(); // ed25519 | rsa | ecdsa
  TextColumn get publicKey => text()();
  TextColumn get fingerprint => text()();
  TextColumn get privateKeySecretRef => text()();
  BoolColumn get hasPassphrase => boolean().withDefault(const Constant(false))();
  TextColumn get passphraseSecretRef => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class KnownHosts extends Table {
  TextColumn get hostPort => text()();
  TextColumn get keyType => text()();
  TextColumn get fingerprintSha256 => text()();
  DateTimeColumn get trustedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {hostPort};
}

@DataClassName('LessonProgress')
class LessonProgresses extends Table {
  TextColumn get id => text()();
  TextColumn get lessonId => text().unique()();
  TextColumn get lastServerId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('not_started'))();
  IntColumn get currentStepIndex => integer().withDefault(const Constant(0))();
  IntColumn get completedStepsCount => integer().withDefault(const Constant(0))();
  IntColumn get totalStepsCount => integer()();
  IntColumn get totalTimeSeconds => integer().withDefault(const Constant(0))();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class StepAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get lessonProgressId => text()();
  TextColumn get stepId => text()();
  TextColumn get executedCommand => text()();
  BoolColumn get passed => boolean()();
  IntColumn get hintsUsed => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

class CommandBookmarks extends Table {
  TextColumn get id => text()();
  TextColumn get command => text()();
  TextColumn get description => text()();
  TextColumn get sourceLessonId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    ServerProfiles,
    SshKeys,
    KnownHosts,
    LessonProgresses,
    StepAttempts,
    CommandBookmarks,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Creates an isolated in-memory database for unit & widget tests.
  factory AppDatabase.forTesting() => AppDatabase(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  // --- Server Profiles ---

  Stream<List<ServerProfile>> watchAllServers() {
    return (select(serverProfiles)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<List<ServerProfile>> getAllServers() {
    return (select(serverProfiles)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get();
  }

  Future<ServerProfile?> getServerById(String id) {
    return (select(serverProfiles)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertServer(ServerProfilesCompanion entry) {
    return into(serverProfiles).insertOnConflictUpdate(entry);
  }

  Future<int> deleteServerById(String id) {
    return (delete(serverProfiles)..where((t) => t.id.equals(id))).go();
  }

  Future<void> updateServerDetectedInfo({
    required String id,
    String? detectedOs,
    String? detectedShell,
    DateTime? lastConnectedAt,
  }) {
    return (update(serverProfiles)..where((t) => t.id.equals(id))).write(
      ServerProfilesCompanion(
        detectedOs: detectedOs != null ? Value(detectedOs) : const Value.absent(),
        detectedShell:
            detectedShell != null ? Value(detectedShell) : const Value.absent(),
        lastConnectedAt: lastConnectedAt != null
            ? Value(lastConnectedAt)
            : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  // --- SSH Keys ---

  Stream<List<SshKey>> watchAllSshKeys() {
    return (select(sshKeys)..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<SshKey?> getSshKeyById(String id) {
    return (select(sshKeys)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<void> upsertSshKey(SshKeysCompanion entry) {
    return into(sshKeys).insertOnConflictUpdate(entry);
  }

  Future<int> deleteSshKeyById(String id) {
    return (delete(sshKeys)..where((t) => t.id.equals(id))).go();
  }

  // --- Known Hosts ---

  Future<KnownHost?> findKnownHost(String hostPort) {
    return (select(knownHosts)..where((t) => t.hostPort.equals(hostPort)))
        .getSingleOrNull();
  }

  Future<void> saveKnownHost({
    required String hostPort,
    required String keyType,
    required String fingerprintSha256,
  }) {
    return into(knownHosts).insertOnConflictUpdate(
      KnownHostsCompanion.insert(
        hostPort: hostPort,
        keyType: keyType,
        fingerprintSha256: fingerprintSha256,
        trustedAt: DateTime.now(),
      ),
    );
  }

  // --- Lesson Progress ---

  Stream<List<LessonProgress>> watchAllLessonProgress() {
    return select(lessonProgresses).watch();
  }

  Future<LessonProgress?> getLessonProgress(String lessonId) {
    return (select(lessonProgresses)
          ..where((t) => t.lessonId.equals(lessonId)))
        .getSingleOrNull();
  }

  Future<void> upsertLessonProgress(LessonProgressesCompanion entry) {
    return into(lessonProgresses).insertOnConflictUpdate(entry);
  }

  Future<void> recordStepAttempt({
    required String lessonProgressId,
    required String stepId,
    required String executedCommand,
    required bool passed,
    int hintsUsed = 0,
  }) {
    return into(stepAttempts).insert(
      StepAttemptsCompanion.insert(
        lessonProgressId: lessonProgressId,
        stepId: stepId,
        executedCommand: executedCommand,
        passed: passed,
        hintsUsed: Value(hintsUsed),
        createdAt: DateTime.now(),
      ),
    );
  }

  // --- Command Bookmarks ---

  Stream<List<CommandBookmark>> watchBookmarks() {
    return (select(commandBookmarks)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Future<void> upsertBookmark(CommandBookmarksCompanion entry) {
    return into(commandBookmarks).insertOnConflictUpdate(entry);
  }

  Future<int> deleteBookmark(String id) {
    return (delete(commandBookmarks)..where((t) => t.id.equals(id))).go();
  }
}

/// Bridges [AppDatabase] to [KnownHostStore] for TOFU host key verification.
class DriftKnownHostStore implements KnownHostStore {
  DriftKnownHostStore(this._db);

  final AppDatabase _db;

  @override
  Future<({String keyType, String fingerprintSha256})?> find(
    String hostPort,
  ) async {
    final row = await _db.findKnownHost(hostPort);
    if (row == null) return null;
    return (keyType: row.keyType, fingerprintSha256: row.fingerprintSha256);
  }

  @override
  Future<void> trust({
    required String hostPort,
    required String keyType,
    required String fingerprintSha256,
  }) {
    return _db.saveKnownHost(
      hostPort: hostPort,
      keyType: keyType,
      fingerprintSha256: fingerprintSha256,
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'termlab.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
