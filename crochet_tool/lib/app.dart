import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/widgets/main_tab_navigator.dart';
import 'package:crochet_tool/presentation/screens/login_screen.dart';
import 'package:crochet_tool/presentation/screens/signup_screen.dart';
import 'package:crochet_tool/presentation/screens/add_yarn_sheet.dart';
import 'package:crochet_tool/presentation/screens/project_dashboard_screen.dart';
import 'package:crochet_tool/presentation/screens/project_detail_screen.dart';
import 'package:crochet_tool/presentation/screens/add_project_sheet.dart';
import 'package:crochet_tool/presentation/screens/pdf_studio_screen.dart';
import 'package:crochet_tool/presentation/screens/yarn_detail_screen.dart';
import 'package:crochet_tool/presentation/screens/yarn_edit_screen.dart';
import 'package:crochet_tool/presentation/screens/queue_screen.dart';
import 'package:crochet_tool/presentation/screens/pattern_detail_screen.dart';
import 'package:crochet_tool/presentation/screens/pattern_edit_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      title: 'Crochet Studio',
      theme: AppTheme.lightTheme,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/tabs',
  routes: [
    // Authentication routes
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    // Main tab navigation
    GoRoute(
      path: '/tabs',
      builder: (context, state) {
        // Get tab index from query parameter
        final tabIndex =
            int.tryParse(state.uri.queryParameters['tab'] ?? '0') ?? 0;
        return MainTabNavigator(initialIndex: tabIndex);
      },
    ),
    // Root redirects to tabs
    GoRoute(
      path: '/',
      redirect: (context, state) => '/tabs',
    ),
    // Stash routes
    GoRoute(
      path: '/stash/add',
      builder: (context, state) => const AddYarnSheet(),
    ),
    GoRoute(
      path: '/stash/:id',
      builder: (context, state) {
        final yarnId = state.pathParameters['id']!;
        return YarnDetailScreen(yarnId: yarnId);
      },
    ),
    GoRoute(
      path: '/stash/:id/edit',
      builder: (context, state) {
        final yarnId = state.pathParameters['id']!;
        return YarnEditScreen(yarnId: yarnId);
      },
    ),
    // Project routes
    GoRoute(
      path: '/projects',
      builder: (context, state) => const ProjectDashboardScreen(),
    ),
    GoRoute(
      path: '/projects/add',
      builder: (context, state) => const AddProjectSheet(),
    ),
    GoRoute(
      path: '/projects/:id',
      builder: (context, state) {
        final projectId = state.pathParameters['id']!;
        return ProjectDetailScreen(projectId: projectId);
      },
    ),
    // PDF Studio
    GoRoute(
      path: '/pdf/:projectId',
      builder: (context, state) {
        final projectId = state.pathParameters['projectId']!;
        return PdfStudioScreen(projectId: projectId);
      },
    ),
    // Queue
    GoRoute(
      path: '/queue',
      builder: (context, state) => const QueueScreen(),
    ),
    // Pattern Detail
    GoRoute(
      path: '/patterns/:id',
      builder: (context, state) {
        final patternId = state.pathParameters['id']!;
        return PatternDetailScreen(patternId: patternId);
      },
    ),
    // Pattern Edit
    GoRoute(
      path: '/patterns/:id/edit',
      builder: (context, state) {
        final patternId = state.pathParameters['id']!;
        return PatternEditScreen(patternId: patternId);
      },
    ),
  ],
);
