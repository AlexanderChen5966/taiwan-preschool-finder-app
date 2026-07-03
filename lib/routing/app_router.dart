import 'package:go_router/go_router.dart';
import '../presentation/shell/app_shell.dart';
import '../presentation/home/home_page.dart';
import '../presentation/search/search_page.dart';
import '../presentation/map/map_page.dart';
import '../presentation/penalties/penalty_list_page.dart';
import '../presentation/detail/detail_page.dart';
import '../presentation/detail/childcare_detail_page.dart';
import '../presentation/onboarding/onboarding_page.dart';

GoRouter buildRouter({required bool onboardingDone}) {
  return GoRouter(
    initialLocation: onboardingDone ? '/' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const HomePage(),
            ),
            GoRoute(
              path: '/search',
              builder: (_, _) => const SearchPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/map',
              builder: (_, _) => const MapPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/penalties',
              builder: (_, _) => const PenaltyListPage(),
            ),
          ]),
        ],
      ),
      GoRoute(
        path: '/preschool/:id',
        builder: (context, state) => DetailPage(
          preschoolId: state.pathParameters['id']!,
          preschoolName: (state.extra as Map<String, dynamic>?)?['name'] as String?,
        ),
      ),
      GoRoute(
        path: '/childcare/:id',
        builder: (context, state) => ChildcareDetailPage(
          childcareId: state.pathParameters['id']!,
          childcareName: (state.extra as Map<String, dynamic>?)?['name'] as String?,
        ),
      ),
    ],
  );
}
