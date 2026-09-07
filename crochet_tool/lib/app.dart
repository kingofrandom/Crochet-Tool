import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/user_context_provider.dart';
import 'package:crochet_tool/presentation/widgets/main_tab_navigator.dart';
import 'package:crochet_tool/presentation/screens/beta_welcome_screen.dart';
import 'package:crochet_tool/presentation/screens/beta_feedback_screen.dart';
import 'package:crochet_tool/presentation/screens/beta_qa_screen.dart';
import 'package:crochet_tool/presentation/screens/login_screen.dart';
import 'package:crochet_tool/presentation/screens/add_yarn_sheet.dart';
import 'package:crochet_tool/presentation/screens/project_dashboard_screen.dart';
import 'package:crochet_tool/presentation/screens/project_detail_screen.dart';
import 'package:crochet_tool/presentation/screens/add_project_sheet.dart';
import 'package:crochet_tool/presentation/screens/project_edit_screen.dart';
import 'package:crochet_tool/presentation/screens/pdf_studio_screen.dart';
import 'package:crochet_tool/presentation/screens/yarn_detail_screen.dart';
import 'package:crochet_tool/presentation/screens/yarn_edit_screen.dart';
import 'package:crochet_tool/presentation/screens/queue_screen.dart';
import 'package:crochet_tool/presentation/screens/shopping_list_screen.dart';
import 'package:crochet_tool/presentation/screens/pattern_detail_screen.dart';
import 'package:crochet_tool/presentation/screens/pattern_edit_screen.dart';
import 'package:crochet_tool/presentation/screens/pattern_add_screen.dart';
import 'package:crochet_tool/presentation/screens/subscription_readiness_screen.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userContext = ref.watch(appUserContextProvider);

    return MaterialApp.router(
      routerConfig: _buildRouter(userContext),
      title: 'My Stitch Addiction',
      theme: AppTheme.lightTheme,
    );
  }
}

GoRouter _buildRouter(AppUserContext userContext) {
  return GoRouter(
    initialLocation: userContext.hasAccess ? '/beta' : '/login',
    redirect: (context, state) {
      final path = state.uri.path;
      final isAuthRoute = path == '/login' || path == '/signup';

      if (path == '/') {
        return userContext.hasAccess ? '/beta' : '/login';
      }

      if (!userContext.hasAccess && !isAuthRoute) {
        return '/login';
      }

      if (userContext.hasAccess && isAuthRoute) {
        return '/beta';
      }

      return null;
    },
    routes: [
      // Authentication routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        redirect: (context, state) => '/login',
      ),
      GoRoute(
        path: '/beta',
        builder: (context, state) => const BetaWelcomeScreen(),
      ),
      GoRoute(
        path: '/beta-guide',
        builder: (context, state) => const BetaQaScreen(),
      ),
      GoRoute(
        path: '/beta-feedback',
        builder: (context, state) => const BetaFeedbackScreen(),
      ),
      GoRoute(
        path: '/subscription-readiness',
        builder: (context, state) => const SubscriptionReadinessScreen(),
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
        redirect: (context, state) => '/login',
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
        builder: (context, state) => AddProjectSheet(
          initialTitle: state.uri.queryParameters['title'],
          initialPatternName: state.uri.queryParameters['patternName'],
          initialPatternDesigner: state.uri.queryParameters['patternDesigner'],
        ),
      ),
      GoRoute(
        path: '/projects/:id',
        builder: (context, state) {
          final projectId = state.pathParameters['id']!;
          return ProjectDetailScreen(projectId: projectId);
        },
      ),
      GoRoute(
        path: '/projects/:id/edit',
        builder: (context, state) {
          final projectId = state.pathParameters['id']!;
          return ProjectEditScreen(projectId: projectId);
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
      GoRoute(
        path: '/shopping-list',
        builder: (context, state) => const ShoppingListScreen(),
      ),
      // Pattern Detail
      GoRoute(
        path: '/patterns/add',
        builder: (context, state) => const PatternAddScreen(),
      ),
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
}
