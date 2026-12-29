import 'package:drift/drift.dart' as drift;
import 'package:flutter_test/flutter_test.dart';
import 'package:termlab/core/database/app_database.dart';
import 'package:termlab/core/security/secure_credential_store.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:termlab/features/servers/data/server_repository.dart';

void main() {
  late AppDatabase db;
  late InMemoryCredentialStore credStore;
  late ServerRepository serverRepo;

  setUp(() {
    db = AppDatabase.forTesting();
    credStore = InMemoryCredentialStore();
    serverRepo = ServerRepository(db: db, credentials: credStore);
  });

  tearDown(() async {
    await db.close();
  });

  test('saves server with encrypted password and removes credentials on delete', () async {
    final id = await serverRepo.saveServer(
      name: 'My Test VPS',
      host: '10.0.0.5',
      port: 2222,
      username: 'termlab',
      authMode: SshAuthMode.password,
      password: 'super_secret_password',
    );

    final server = await serverRepo.getServer(id);
    expect(server, isNotNull);
    expect(server!.host, '10.0.0.5');
    expect(server.passwordSecretRef, CredentialStore.serverPasswordKey(id));

    // Secret resides only in CredentialStore
    final config = await serverRepo.buildConnectionConfig(server);
    expect(config.password, 'super_secret_password');

    // Deleting server cascades credential deletion
    await serverRepo.deleteServer(server);
    expect(await serverRepo.getServer(id), isNull);
    expect(await credStore.read(CredentialStore.serverPasswordKey(id)), isNull);
  });

  test('stores and retrieves TOFU known host fingerprints', () async {
    final knownHosts = DriftKnownHostStore(db);
    expect(await knownHosts.find('10.0.0.5:22'), isNull);

    await knownHosts.trust(
      hostPort: '10.0.0.5:22',
      keyType: 'ssh-ed25519',
      fingerprintSha256: 'SHA256:abcdef123456',
    );

    final found = await knownHosts.find('10.0.0.5:22');
    expect(found, isNotNull);
    expect(found!.keyType, 'ssh-ed25519');
    expect(found.fingerprintSha256, 'SHA256:abcdef123456');
  });

  test('persists and updates lesson progress', () async {
    final now = DateTime.now();
    await db.upsertLessonProgress(
      LessonProgressesCompanion(
        id: const drift.Value('prog-1'),
        lessonId: const drift.Value('m01_l01_pwd_ls_cd'),
        status: const drift.Value('completed'),
        currentStepIndex: const drift.Value(3),
        completedStepsCount: const drift.Value(4),
        totalStepsCount: const drift.Value(4),
        updatedAt: drift.Value(now),
      ),
    );

    final row = await db.getLessonProgress('m01_l01_pwd_ls_cd');
    expect(row, isNotNull);
    expect(row!.status, 'completed');
    expect(row.completedStepsCount, 4);
  });
}
