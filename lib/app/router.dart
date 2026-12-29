import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:termlab/features/courses/presentation/courses_page.dart';
import 'package:termlab/features/servers/presentation/servers_page.dart';
import 'package:termlab/features/settings/presentation/settings_page.dart';
import 'package:termlab/features/workspace/presentation/workspace_page.dart';

GoRouter buildAppRouter() {
  return GoRouter(
    initialLocation: '/courses',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _HomeShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/courses',
                builder: (context, state) => const CoursesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/servers',
                builder: (context, state) => const ServersPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/workspace/:lessonId',
        builder: (context, state) {
          final lessonId = state.pathParameters['lessonId']!;
          final serverId = state.uri.queryParameters['serverId'];
          return WorkspacePage(
            lessonId: lessonId,
            serverId: serverId,
          );
        },
      ),
    ],
  );
}

class _HomeShellScaffold extends StatelessWidget {
  const _HomeShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: '课程中心',
          ),
          NavigationDestination(
            icon: Icon(Icons.dns_outlined),
            selectedIcon: Icon(Icons.dns),
            label: '服务器',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            selectedIcon: Icon(Icons.tune),
            label: '设置',
          ),
        ],
      ),
    );
  }
}
