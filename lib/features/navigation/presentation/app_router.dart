import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:focus/features/history/presentation/screens/history_screen.dart';
import 'package:focus/features/history/presentation/screens/session_detail_screen.dart';
import 'package:focus/features/history/presentation/screens/session_edit_screen.dart';
import 'package:focus/features/home/presentation/screens/home_screen.dart';
import 'package:focus/features/navigation/presentation/main_shell.dart';
import 'package:focus/features/notes/presentation/screens/note_editor_screen.dart';
import 'package:focus/features/notes/presentation/screens/notes_screen.dart';
import 'package:focus/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:focus/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:focus/features/presets/presentation/screens/preset_editor_screen.dart';
import 'package:focus/features/presets/presentation/screens/presets_screen.dart';
import 'package:focus/features/settings/presentation/screens/about_screen.dart';
import 'package:focus/features/settings/presentation/screens/appearance_settings_screen.dart';
import 'package:focus/features/settings/presentation/screens/data_management_screen.dart';
import 'package:focus/features/settings/presentation/screens/notifications_settings_screen.dart';
import 'package:focus/features/settings/presentation/screens/settings_screen.dart';
import 'package:focus/features/settings/presentation/screens/timer_settings_screen.dart';
import 'package:focus/features/timer/presentation/screens/completion_screen.dart';
import 'package:focus/features/timer/presentation/screens/timer_screen.dart';

CustomTransitionPage<void> _page(
  GoRouterState state,
  Widget child, {
  bool fadeScale = false,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final fade = FadeTransition(opacity: curved, child: child);
      if (fadeScale) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.965, end: 1.0).animate(curved),
          child: fade,
        );
      }
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curved),
        child: fade,
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        pageBuilder: (_, state) =>
            _page(state, const SplashScreen(), fadeScale: true),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, state) =>
            _page(state, const OnboardingScreen(), fadeScale: true),
      ),
      GoRoute(
        path: '/timer',
        parentNavigatorKey: rootKey,
        pageBuilder: (_, state) =>
            _page(state, const TimerScreen(), fadeScale: true),
      ),
      GoRoute(
        path: '/timer/completed/:sessionId',
        parentNavigatorKey: rootKey,
        pageBuilder: (_, state) => _page(
          state,
          CompletionScreen(sessionId: state.pathParameters['sessionId'] ?? ''),
          fadeScale: true,
        ),
      ),
      GoRoute(
        path: '/presets',
        parentNavigatorKey: rootKey,
        pageBuilder: (_, state) => _page(state, const PresetsScreen()),
        routes: <RouteBase>[
          GoRoute(
            path: 'new',
            pageBuilder: (_, state) => _page(state, const PresetEditorScreen()),
          ),
          GoRoute(
            path: ':presetId/edit',
            pageBuilder: (_, state) => _page(
              state,
              PresetEditorScreen(presetId: state.pathParameters['presetId']),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/analytics',
        parentNavigatorKey: rootKey,
        pageBuilder: (_, state) => _page(state, const AnalyticsScreen()),
      ),
      GoRoute(
        path: '/history/:sessionId',
        parentNavigatorKey: rootKey,
        pageBuilder: (_, state) => _page(
          state,
          SessionDetailScreen(
            sessionId: state.pathParameters['sessionId'] ?? '',
          ),
        ),
        routes: <RouteBase>[
          GoRoute(
            path: 'edit',
            parentNavigatorKey: rootKey,
            pageBuilder: (_, state) => _page(
              state,
              SessionEditScreen(
                sessionId: state.pathParameters['sessionId'] ?? '',
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/notes/new',
        parentNavigatorKey: rootKey,
        pageBuilder: (_, state) => _page(
          state,
          NoteEditorScreen(sessionId: state.uri.queryParameters['sessionId']),
        ),
      ),
      GoRoute(
        path: '/notes/:noteId/edit',
        parentNavigatorKey: rootKey,
        pageBuilder: (_, state) => _page(
          state,
          NoteEditorScreen(noteId: state.pathParameters['noteId']),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home',
                pageBuilder: (_, state) =>
                    const NoTransitionPage<void>(child: HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/history',
                pageBuilder: (_, state) =>
                    const NoTransitionPage<void>(child: HistoryScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/notes',
                pageBuilder: (_, state) =>
                    const NoTransitionPage<void>(child: NotesScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/settings',
                pageBuilder: (_, state) =>
                    const NoTransitionPage<void>(child: SettingsScreen()),
                routes: <RouteBase>[
                  GoRoute(
                    path: 'appearance',
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) =>
                        _page(state, const AppearanceSettingsScreen()),
                  ),
                  GoRoute(
                    path: 'timer',
                    parentNavigatorKey: rootKey,
                    pageBuilder: (_, state) =>
                        _page(state, const TimerSettingsScreen()),
                  ),
                  GoRoute(
                    path: 'notifications',
                    pageBuilder: (_, state) =>
                        _page(state, const NotificationsSettingsScreen()),
                  ),
                  GoRoute(
                    path: 'data',
                    pageBuilder: (_, state) =>
                        _page(state, const DataManagementScreen()),
                  ),
                  GoRoute(
                    path: 'about',
                    pageBuilder: (_, state) =>
                        _page(state, const AboutScreen()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
