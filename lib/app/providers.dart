import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:termlab/core/database/app_database.dart';
import 'package:termlab/core/security/command_safety_analyzer.dart';
import 'package:termlab/core/security/secure_credential_store.dart';
import 'package:termlab/core/ssh/dartssh2_transport.dart';
import 'package:termlab/core/ssh/ssh_transport.dart';
import 'package:termlab/features/courses/data/course_repository.dart';
import 'package:termlab/features/servers/data/server_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final credentialStoreProvider = Provider<CredentialStore>((ref) {
  return SecureCredentialStore();
});

final serverRepositoryProvider = Provider<ServerRepository>((ref) {
  return ServerRepository(
    db: ref.watch(appDatabaseProvider),
    credentials: ref.watch(credentialStoreProvider),
  );
});

final courseRepositoryProvider = Provider<CourseRepository>((ref) {
  return CourseRepository();
});

final commandSafetyAnalyzerProvider = Provider<CommandSafetyAnalyzer>((ref) {
  return CommandSafetyAnalyzer();
});

typedef SshTransportFactory = SshTransport Function();

final sshTransportFactoryProvider = Provider<SshTransportFactory>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final knownHostStore = DriftKnownHostStore(db);
  return () => DartSsh2Transport(knownHostStore: knownHostStore);
});

final serversStreamProvider = StreamProvider<List<ServerProfile>>((ref) {
  return ref.watch(serverRepositoryProvider).watchServers();
});

final courseCatalogProvider = FutureProvider<CourseCatalog>((ref) {
  return ref.watch(courseRepositoryProvider).loadCatalog();
});

final lessonProgressMapProvider =
    StreamProvider<Map<String, LessonProgress>>((ref) {
  return ref.watch(appDatabaseProvider).watchAllLessonProgress().map(
        (list) => {for (final item in list) item.lessonId: item},
      );
});

class ActiveServerIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? serverId) => state = serverId;
}

final activeServerIdProvider =
    NotifierProvider<ActiveServerIdNotifier, String?>(
  ActiveServerIdNotifier.new,
);

class TerminalFontSizeNotifier extends Notifier<double> {
  @override
  double build() => 14.0;

  void setFontSize(double size) => state = size.clamp(10.0, 22.0);
}

final terminalFontSizeProvider =
    NotifierProvider<TerminalFontSizeNotifier, double>(
  TerminalFontSizeNotifier.new,
);

class SafetyGuardEnabledNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle(bool enabled) => state = enabled;
}

final safetyGuardEnabledProvider =
    NotifierProvider<SafetyGuardEnabledNotifier, bool>(
  SafetyGuardEnabledNotifier.new,
);
