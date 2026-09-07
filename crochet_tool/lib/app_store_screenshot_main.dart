import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:crochet_tool/domain/entities/pattern.dart';
import 'package:crochet_tool/domain/entities/project.dart';
import 'package:crochet_tool/domain/entities/yarn_stash.dart';
import 'package:crochet_tool/presentation/providers/counter_provider.dart';
import 'package:crochet_tool/presentation/providers/pattern_provider.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:crochet_tool/presentation/providers/user_context_provider.dart';
import 'package:crochet_tool/presentation/providers/yarn_stash_provider.dart';
import 'package:crochet_tool/presentation/screens/beta_feedback_screen.dart';
import 'package:crochet_tool/presentation/screens/beta_welcome_screen.dart';
import 'package:crochet_tool/presentation/screens/pattern_detail_screen.dart';
import 'package:crochet_tool/presentation/screens/project_dashboard_screen.dart';
import 'package:crochet_tool/presentation/screens/project_detail_screen.dart';
import 'package:crochet_tool/presentation/screens/stash_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

const _userId = betaDemoUserId;
const _projectId = 'demo-project-market-tote';
const _patternId = 'demo-pattern-market-tote';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;

  runApp(
    ProviderScope(
      overrides: [
        appUserContextProvider.overrideWithValue(const AppUserContext.demo()),
        projectListProvider(_userId)
            .overrideWith((ref) => Stream.value(_projects)),
        projectProvider(_projectId)
            .overrideWith((ref) => Stream.value(_projects.first)),
        countersProvider(_projectId)
            .overrideWith((ref) => Stream.value(_counters)),
        patternListProvider(_userId)
            .overrideWith((ref) => Stream.value(_patterns)),
        patternProvider(_patternId)
            .overrideWith((ref) => Stream.value(_patterns.first)),
        yarnStashListProvider(_userId)
            .overrideWith((ref) => Stream.value(_yarnStash)),
      ],
      child: const _ScreenshotApp(),
    ),
  );
}

class _ScreenshotApp extends StatelessWidget {
  const _ScreenshotApp();

  @override
  Widget build(BuildContext context) {
    final scene = Uri.base.queryParameters['scene'] ?? 'beta-welcome';
    final target = _ScreenshotTarget.fromName(
      Uri.base.queryParameters['target'] ?? 'ios',
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Stitch Addiction',
      theme: AppTheme.lightTheme,
      home: _ScaledScreenshotSurface(
        target: target,
        child: _screenForScene(scene),
      ),
    );
  }

  Widget _screenForScene(String scene) {
    return switch (scene) {
      'projects-home' => const ProjectDashboardScreen(),
      'project-detail' => const ProjectDetailScreen(projectId: _projectId),
      'pattern-detail-making' =>
        const PatternDetailScreen(patternId: _patternId),
      'stash-list' => const StashListScreen(),
      'beta-feedback' => const BetaFeedbackScreen(),
      _ => const BetaWelcomeScreen(),
    };
  }
}

class _ScaledScreenshotSurface extends StatelessWidget {
  const _ScaledScreenshotSurface({
    required this.target,
    required this.child,
  });

  final _ScreenshotTarget target;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppTheme.background,
      child: Align(
        alignment: Alignment.topLeft,
        child: Transform.scale(
          scale: target.scale,
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: target.logicalWidth,
            height: target.logicalHeight,
            child: MediaQuery(
              data: MediaQueryData(
                size: Size(target.logicalWidth, target.logicalHeight),
                devicePixelRatio: target.scale,
                padding: EdgeInsets.zero,
                viewPadding: EdgeInsets.zero,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

enum _ScreenshotTarget {
  ios(logicalWidth: 430, logicalHeight: 932, scale: 3),
  googlePlay(logicalWidth: 360, logicalHeight: 640, scale: 3);

  const _ScreenshotTarget({
    required this.logicalWidth,
    required this.logicalHeight,
    required this.scale,
  });

  final double logicalWidth;
  final double logicalHeight;
  final double scale;

  static _ScreenshotTarget fromName(String name) {
    return switch (name) {
      'google_play' => _ScreenshotTarget.googlePlay,
      _ => _ScreenshotTarget.ios,
    };
  }
}

final _projects = [
  Project(
    id: _projectId,
    userId: _userId,
    title: 'Sea Glass Market Tote',
    status: 'wip',
    startedAt: DateTime(2026, 5, 18),
    notes:
        'Body is done through round 18. Next step: switch to handle setup and keep tension loose.',
    patternName: 'Saturday Market Tote',
    patternDesigner: 'My Stitch Addiction Demo',
    difficulty: 'beginner',
  ),
  Project(
    id: 'demo-project-saturday-market-tote',
    userId: _userId,
    title: 'Saturday Market Tote',
    status: 'wip',
    startedAt: DateTime(2026, 6, 1),
    notes: 'Handle rows started. Use Coastal Cotton DK from bin A17.',
    patternName: 'Saturday Market Tote',
    patternDesigner: 'My Stitch Addiction Demo',
    difficulty: 'beginner',
  ),
];

final _patterns = [
  Pattern(
    id: _patternId,
    userId: _userId,
    title: 'Saturday Market Tote',
    designer: 'My Stitch Addiction Demo',
    difficulty: 'beginner',
    category: 'bag',
    notes:
        'Fast cotton tote with a simple repeat. Good first demo pattern because it turns stash yarn into a practical finished object.',
    createdAt: DateTime(2026, 6),
    updatedAt: DateTime(2026, 6),
  ),
  Pattern(
    id: 'demo-pattern-campfire-cardigan',
    userId: _userId,
    title: 'Campfire Cardigan',
    designer: 'My Stitch Addiction Demo',
    difficulty: 'intermediate',
    category: 'garment',
    notes:
        'Chunky wearable project with sleeve and body counters. Shows why project notes matter.',
    createdAt: DateTime(2026, 6),
    updatedAt: DateTime(2026, 6),
  ),
  Pattern(
    id: 'demo-pattern-mini-whale',
    userId: _userId,
    title: 'Pocket Whale',
    designer: 'My Stitch Addiction Demo',
    difficulty: 'beginner',
    category: 'amigurumi',
    notes: 'Small project for leftover yarn matching.',
    createdAt: DateTime(2026, 6),
    updatedAt: DateTime(2026, 6),
  ),
];

const _counters = [
  Counter(
    id: 'demo-counter-tote-round',
    projectId: _projectId,
    label: 'Body rounds',
    currentCount: 18,
    maxCount: 34,
  ),
  Counter(
    id: 'demo-counter-tote-handle',
    projectId: _projectId,
    label: 'Handle rows',
    currentCount: 0,
    maxCount: 12,
  ),
];

const _yarnStash = [
  YarnStash(
    id: 'demo-yarn-coastal-cotton',
    userId: _userId,
    brand: 'Coastal Cotton DK',
    colorway: 'Sea Glass',
    dyeLot: 'A17',
    quantity: 3,
    weight: 'DK',
    notes:
        'Reserved for the Saturday Market Tote. Soft enough for handles, sturdy enough for daily use.',
    purchaseLocation: 'Local yarn shop',
    purchasePrice: 28.50,
    purchaseDate: '2026-05-11',
    yardage: 690,
    fiberContent: '100% cotton',
  ),
  YarnStash(
    id: 'demo-yarn-hearth-wool',
    userId: _userId,
    brand: 'Hearth Wool Bulky',
    colorway: 'Rust Ember',
    dyeLot: 'B42',
    quantity: 5,
    weight: 'Bulky',
    notes: 'Candidate yarn for the Campfire Cardigan.',
    purchaseLocation: 'Stash',
    yardage: 545,
    fiberContent: '80% wool, 20% alpaca',
  ),
  YarnStash(
    id: 'demo-yarn-sock-mini',
    userId: _userId,
    brand: 'Sock Mini',
    colorway: 'Blueberry',
    quantity: 1,
    weight: 'Fingering',
    notes: 'Leftover mini skein for small amigurumi accents.',
    purchaseLocation: 'Fiber festival',
    purchasePrice: 6,
    purchaseDate: '2026-04-20',
    yardage: 92,
    fiberContent: '75% wool, 25% nylon',
  ),
];
