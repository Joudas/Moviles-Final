import 'package:go_router/go_router.dart';
import 'package:inventory_app/config/router/router_admin.dart';
import 'package:inventory_app/presentation/admin/layout/layout.dart';
import 'package:inventory_app/presentation/public/auth/login_screen.dart';
import 'package:inventory_app/presentation/public/auth/register_screen.dart';
import 'package:inventory_app/services/auth_service.dart';

const _publicPaths = ['/', '/register'];

final appRouter = GoRouter(
  // Unknown addresses go to the start; the redirect decides where that is.
  onException: (context, state, router) => router.go('/'),
  redirect: (context, state) async {
    final loggedIn = await AuthService.currentUser() != null;
    final isPublic = _publicPaths.contains(state.matchedLocation);

    if (!loggedIn) return isPublic ? null : '/';
    return isPublic ? '/products' : null;
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) {
        final current = routerConfigAdmin.firstWhere(
          (route) => route.path == state.matchedLocation,
          orElse: () => routerConfigAdmin.first,
        );
        return Layout(title: current.label, child: child);
      },
      routes: [
        for (final route in routerConfigAdmin)
          GoRoute(
            path: route.path,
            name: route.name,
            builder: (context, state) => route.screen(context),
          ),
      ],
    ),
  ],
);
