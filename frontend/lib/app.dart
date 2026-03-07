import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/auth/screens/waitlist_screen.dart';
import 'features/groups/screens/group_detail_screen.dart';
import 'features/groups/screens/groups_list_screen.dart';
import 'features/groups/screens/join_group_screen.dart';
import 'features/leaderboard/screens/leaderboard_screen.dart';
import 'features/leaderboard/screens/final_results_screen.dart';
import 'features/match/screens/match_detail_screen.dart';
import 'features/match/screens/matches_list_screen.dart';
import 'home_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/waitlist' ||
          state.matchedLocation == '/';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/waitlist',
        builder: (context, state) => const WaitlistScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => HomeScreen(child: child),
        routes: [
          GoRoute(
            path: '/home',
            redirect: (context, state) => '/matches',
          ),
          GoRoute(
            path: '/matches',
            builder: (context, state) => const MatchesListScreen(),
            routes: [
              GoRoute(
                path: ':matchId',
                builder: (context, state) => MatchDetailScreen(
                  matchId: state.pathParameters['matchId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/groups',
            builder: (context, state) => const GroupsListScreen(),
            routes: [
              GoRoute(
                path: 'join',
                builder: (context, state) => JoinGroupScreen(
                  inviteCode: state.uri.queryParameters['code'],
                ),
              ),
              GoRoute(
                path: ':groupId',
                builder: (context, state) => GroupDetailScreen(
                  groupId: state.pathParameters['groupId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/leaderboard/:groupId',
            builder: (context, state) => LeaderboardScreen(
              groupId: state.pathParameters['groupId']!,
            ),
          ),
          GoRoute(
            path: '/results/:groupId',
            builder: (context, state) => FinalResultsScreen(
              groupId: state.pathParameters['groupId']!,
            ),
          ),
        ],
      ),
    ],
  );
});
