import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:termlab/app/app.dart';
import 'package:termlab/app/providers.dart';
import 'package:termlab/core/database/app_database.dart';
import 'package:termlab/features/courses/data/course_repository.dart';
import 'package:termlab/features/workspace/domain/effect_diff_engine.dart';
import 'package:termlab/features/workspace/domain/models/lesson_models.dart';
import 'package:termlab/features/workspace/presentation/widgets/effect_visualizer_card.dart';
import 'package:termlab/features/workspace/presentation/widgets/linux_accessory_keyboard.dart';

void main() {
  testWidgets('TermLabApp renders Courses, Servers, and Settings navigation tabs', (tester) async {
    const sampleLesson = Lesson(
      schemaVersion: 1,
      id: 'm01_l01_pwd_ls_cd',
      moduleId: 'module_01_navigation',
      title: '初识终端：定位与浏览目录',
      subtitle: '掌握 pwd、ls -la 与 cd',
      estimatedMinutes: 4,
      difficulty: 'beginner',
      commandsCovered: ['pwd', 'ls', 'cd'],
      labConfig: LabConfig(workspaceName: 'm01_l01', setupCommands: []),
      steps: [
        LessonStep(
          id: 'step_1',
          title: '查看当前路径',
          instruction: '运行 pwd',
          hints: ['输入 pwd'],
          exampleCommand: 'pwd',
          verification: CommandMatchRule(pattern: '^pwd'),
          successMessage: '完成',
        ),
      ],
    );

    const sampleCatalog = CourseCatalog(
      modules: [
        CourseModuleMeta(
          id: 'module_01_navigation',
          title: '目录与导航基础',
          description: '学会定位当前位置',
          icon: 'compass',
          lessonAssets: [],
        ),
      ],
      lessonsById: {'m01_l01_pwd_ls_cd': sampleLesson},
      lessonsByModule: {
        'module_01_navigation': [sampleLesson],
      },
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          courseCatalogProvider.overrideWith((ref) async => sampleCatalog),
          serversStreamProvider.overrideWith(
            (ref) => Stream.value(const <ServerProfile>[]),
          ),
          lessonProgressMapProvider.overrideWith(
            (ref) => Stream.value(const <String, LessonProgress>{}),
          ),
        ],
        child: const TermLabApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('TermLab · Linux 实操课堂'), findsOneWidget);
    expect(find.text('目录与导航基础'), findsOneWidget);
    expect(find.text('初识终端：定位与浏览目录'), findsOneWidget);

    // Switch to Servers tab
    await tester.tap(find.text('服务器'));
    await tester.pumpAndSettle();
    expect(find.text('我的 Linux 服务器'), findsOneWidget);
    expect(find.text('还没有配置 Linux 服务器'), findsOneWidget);

    // Switch to Settings tab
    await tester.tap(find.text('设置'));
    await tester.pumpAndSettle();
    expect(find.text('设置与安全'), findsOneWidget);
    expect(find.text('高危命令安全拦截'), findsOneWidget);
  });

  testWidgets('LinuxAccessoryKeyboard emits Tab and toggles sticky Ctrl', (tester) async {
    var ctrl = false;
    final sent = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => LinuxAccessoryKeyboard(
              ctrlActive: ctrl,
              onToggleCtrl: () => setState(() => ctrl = !ctrl),
              onSendSequence: sent.add,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Tab'));
    await tester.tap(find.text('Ctrl'));
    await tester.tap(find.text('Ctrl+C'));
    await tester.pump();

    expect(sent, ['\t', '\x03']);
    expect(ctrl, isTrue);
  });

  testWidgets('EffectVisualizerCard renders FsTreeDiff and PermissionMatrix', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EffectVisualizerCard(
            effect: const FsTreeDiffEffect(
              rootLabel: 'm01_l02',
              items: [
                FsTreeItem(
                  relativePath: 'readme.txt',
                  isDirectory: false,
                  change: FsChangeKind.unchanged,
                ),
                FsTreeItem(
                  relativePath: 'notes',
                  isDirectory: true,
                  change: FsChangeKind.added,
                ),
              ],
              caption: '目录树中新增了 notes/ 文件夹！',
            ),
          ),
        ),
      ),
    );

    expect(find.text('命令效果：目录结构变化'), findsOneWidget);
    expect(find.text('notes/'), findsOneWidget);
    expect(find.text('+ 新增'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EffectVisualizerCard(
            effect: PermissionMatrixEffect(
              targetFile: 'hello.sh',
              before: PermissionBits.parse('-rw-r--r--'),
              after: PermissionBits.parse('-rwxr-xr-x'),
              caption: '权限已变为 755',
            ),
          ),
        ),
      ),
    );

    expect(find.text('命令效果：文件权限矩阵'), findsOneWidget);
    expect(find.text('755 (-rwxr-xr-x)'), findsOneWidget);
  });
}
