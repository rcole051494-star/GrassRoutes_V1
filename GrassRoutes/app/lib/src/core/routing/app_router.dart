import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'scaffold_with_nav_bar.dart';
import '../../features/community_feed/presentation/feed_screen.dart';
import '../../features/e2ee_chat/presentation/chat_list_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';

import '../../features/authentication/data/auth_provider.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';

import '../../features/map/presentation/map_screen.dart';

import '../../features/e2ee_chat/presentation/chat_detail_screen.dart';

import '../../features/directory/presentation/directory_screen.dart';
import '../../features/mutual_aid/presentation/mutual_aid_screen.dart';

// Provide the router via Riverpod so we can inject auth state
final goRouterProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/feed',
    redirect: (context, state) {
      final isOnboarding = state.matchedLocation == '/onboarding';
      
      // If the user is NOT authenticated, force them to the onboarding screen
      if (!isAuthenticated && !isOnboarding) {
        return '/onboarding';
      }
      
      // If the user IS authenticated but tries to view the onboarding screen, route them to feed
      if (isAuthenticated && isOnboarding) {
        return '/feed';
      }
      
      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return ScaffoldWithNavBar(child: child);
        },
        routes: [
          GoRoute(
            path: '/feed',
            builder: (context, state) => const FeedScreen(),
          ),
          GoRoute(
            path: '/directory',
            builder: (context, state) => const DirectoryScreen(),
          ),
          GoRoute(
            path: '/mutual-aid',
            builder: (context, state) => const MutualAidScreen(),
          ),
          GoRoute(
            path: '/chat',
            builder: (context, state) => const ChatListScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final name = state.uri.queryParameters['name'] ?? 'Unknown';
          return ChatDetailScreen(
            otherUserId: id,
            otherUserName: name,
          );
        },
      ),
    ],
  );
});

// Temporary Placeholder Screen
class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
    );
  }
}
