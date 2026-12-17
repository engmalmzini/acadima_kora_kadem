import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/admin/rating_test_detail_screen.dart';
import '../../features/admin/rating_tests_admin_screen.dart';
import '../../features/auth/set_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/community/create_post_screen.dart';
import '../../features/community/post_detail_screen.dart';
import '../../features/onboarding/training_level_selection_screen.dart';
import '../../features/onboarding/position_quiz_screen.dart';
import '../../features/onboarding/position_selection_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/training_circle_screen.dart';
import '../../features/profile/user_profile_screen.dart';
import '../../features/rating/rating_card_result_screen.dart';
import '../../features/rating/rating_test_screen.dart';
import '../../features/info/about_screen.dart';
import '../../features/info/privacy_policy_screen.dart';
import '../../features/info/terms_and_conditions_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/shared/bottom_nav.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/training/exercise_detail_screen.dart';
import '../../features/training/training_day_screen.dart';
import '../../providers/admin_session_provider.dart';
import '../../providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  String? adminRedirect(BuildContext context, GoRouterState state) {
    final session = ref.read(adminSessionProvider);
    final isFirestoreAdmin = ref.read(isAdminProvider);
    if (session.isLoading) return null;
    if (session.value == true || isFirestoreAdmin) return null;
    return '/login';
  }

  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding/level',
        builder: (context, state) => TrainingLevelSelectionScreen(
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => PositionSelectionScreen(
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      GoRoute(
        path: '/position-quiz',
        builder: (context, state) => PositionQuizScreen(
          fromSettings: state.uri.queryParameters['from'] == 'settings',
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/set-password',
        builder: (_, __) => const SetPasswordScreen(),
      ),
      GoRoute(
        path: '/admin',
        redirect: adminRedirect,
        builder: (_, __) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/rating-tests',
        redirect: adminRedirect,
        builder: (_, __) => const RatingTestsAdminScreen(),
      ),
      GoRoute(
        path: '/admin/rating-tests/:id',
        redirect: adminRedirect,
        builder: (_, state) => RatingTestDetailScreen(
          assessmentId: state.pathParameters['id']!,
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => const BottomNavShell(),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/community',
            builder: (_, __) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (_, __) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/training/:day',
        builder: (context, state) {
          final day = int.parse(state.pathParameters['day']!);
          return TrainingDayScreen(dayNumber: day);
        },
      ),
      GoRoute(
        path: '/exercise/:day/:exerciseId',
        builder: (context, state) {
          final day = int.parse(state.pathParameters['day']!);
          final exerciseId = state.pathParameters['exerciseId']!;
          return ExerciseDetailScreen(
            dayNumber: day,
            exerciseId: exerciseId,
          );
        },
      ),
      GoRoute(
        path: '/post/:id',
        builder: (context, state) {
          return PostDetailScreen(postId: state.pathParameters['id']!);
        },
      ),
      GoRoute(
        path: '/create-post',
        builder: (_, __) => const CreatePostScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => EditProfileScreen(
          setupPhoto: state.uri.queryParameters['setup'] == '1',
        ),
      ),
      GoRoute(
        path: '/user/:uid',
        builder: (context, state) => UserProfileScreen(
          uid: state.pathParameters['uid']!,
        ),
      ),
      GoRoute(
        path: '/user/:uid/circle',
        builder: (context, state) => TrainingCircleScreen(
          uid: state.pathParameters['uid']!,
          initialTab: state.uri.queryParameters['tab'] ?? 'followers',
        ),
      ),
      GoRoute(
        path: '/rating-test',
        redirect: (context, state) {
          if (ref.read(authServiceProvider).currentUser == null) {
            return '/login?return=/rating-test';
          }
          return null;
        },
        builder: (_, __) => const RatingTestScreen(),
      ),
      GoRoute(
        path: '/rating-card',
        redirect: (context, state) {
          if (ref.read(authServiceProvider).currentUser == null) {
            return '/login?return=/rating-card';
          }
          return null;
        },
        builder: (_, __) => const RatingCardResultScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (_, __) => const AboutScreen(),
      ),
      GoRoute(
        path: '/privacy-policy',
        builder: (_, __) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/terms',
        builder: (_, __) => const TermsAndConditionsScreen(),
      ),
    ],
  );
});
