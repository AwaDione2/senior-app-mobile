import 'package:go_router/go_router.dart';

import '../features/activities/activities_provider.dart';
import '../features/activities/activities_screen.dart';
import '../features/activities/activity_thread_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/content/content_detail_screen.dart';
import '../features/content/pdf_viewer_screen.dart';
import '../features/content/video_viewer_screen.dart';
import '../features/forum/forum_screen.dart';
import '../features/help/help_screen.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/interests_screen.dart';
import '../features/onboarding/profile_screen.dart';
import '../features/profile/profile_view_screen.dart';
import '../features/reminders/reminders_screen.dart';

/// Routes mirror the "Application mobile (Flutter)" table in the
/// technical proposal doc, in the same order — add the real screen
/// there and switch its entry here, one row at a time.
final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
    GoRoute(path: '/onboarding/profile', builder: (_, _) => const ProfileScreen()),
    GoRoute(path: '/onboarding/interests', builder: (_, _) => const InterestsScreen()),
    GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
    GoRoute(
      path: '/content/:id',
      builder: (_, state) => ContentDetailScreen(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/pdf',
      builder: (_, state) {
        final args = state.extra! as Map<String, String>;
        return PdfViewerScreen(url: args['url']!, title: args['title']!);
      },
    ),
    GoRoute(
      path: '/video',
      builder: (_, state) {
        final args = state.extra! as Map<String, String>;
        return VideoViewerScreen(url: args['url']!, title: args['title']!);
      },
    ),
    GoRoute(path: '/activities', builder: (_, _) => const ActivitiesScreen()),
    GoRoute(
      path: '/activities/:id/thread',
      builder: (_, state) => ActivityThreadScreen(activity: state.extra as GroupActivity),
    ),
    GoRoute(path: '/forum', builder: (_, _) => const ForumScreen()),
    GoRoute(path: '/profile', builder: (_, _) => const ProfileViewScreen()),
    GoRoute(path: '/aide', builder: (_, _) => const HelpScreen()),
    GoRoute(path: '/reminders', builder: (_, _) => const RemindersScreen()),
  ],
);
